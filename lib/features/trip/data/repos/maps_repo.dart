import 'package:latlong2/latlong.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';
import '../models/trip_models.dart';

/// Map endpoints — geocode, reverse-geocode and route+fare, all via the
/// Za2zo2a backend (/api/map/*). The backend returns the authoritative fare.
class MapsRepo with RepositoryBase {
  final DioClient _client;

  MapsRepo(this._client);

  /// address → coordinates
  Future<GeocodeResult> geocode(String address) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.geocode,
        data: {'address': address},
      );
      return GeocodeResult.fromJson(_asMap(res.data));
    });
  }

  /// coordinates → address
  Future<GeocodeResult> reverseGeocode(LatLng point) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.reverseGeocode,
        data: {'lat': point.latitude, 'lng': point.longitude},
      );
      return GeocodeResult.fromJson(_asMap(res.data));
    });
  }

  /// origin + destination → route geometry, distance and fare estimate.
  Future<RouteEstimate> route({
    required LatLng origin,
    required LatLng destination,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.route,
        data: {
          'origin': {'lat': origin.latitude, 'lng': origin.longitude},
          'destination': {
            'lat': destination.latitude,
            'lng': destination.longitude,
          },
        },
      );
      return RouteEstimate.fromJson(_asMap(res.data));
    });
  }

  /// The rider's saved locations (Home, Work, and any custom labels). Returns
  /// the full list; the backend keys entries by unique [SavedLocation.label].
  ///
  /// All three methods return the authoritative, up-to-date list so callers can
  /// update state without a second round-trip.
  Future<List<SavedLocation>> getSavedLocations() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.savedLocations);
      return _parseSavedLocations(res.data);
    });
  }

  /// Create-or-update a saved location by label. Backend route:
  /// PUT /api/users/me/saved-locations/:label.
  Future<List<SavedLocation>> upsertSavedLocation({
    required String label,
    required String address,
    required LatLng coordinates,
  }) {
    return guard(() async {
      final res = await _client.dio.put(
        ApiEndpoints.savedLocation(label),
        data: {
          'address': address,
          'coordinates': {
            'lat': coordinates.latitude,
            'lng': coordinates.longitude,
          },
        },
      );
      return _parseSavedLocations(res.data);
    });
  }

  /// Delete a saved location by label. Backend route:
  /// DELETE /api/users/me/saved-locations/:label.
  Future<List<SavedLocation>> deleteSavedLocation(String label) {
    return guard(() async {
      final res = await _client.dio.delete(ApiEndpoints.savedLocation(label));
      return _parseSavedLocations(res.data);
    });
  }

  /// Backend wraps every response as {success, message, data:{savedLocations}}.
  /// Read the nested list (tolerant to an un-wrapped shape too).
  List<SavedLocation> _parseSavedLocations(dynamic data) {
    final list = _asMap(data).pick(['data.savedLocations', 'savedLocations']);
    final result = <SavedLocation>[];
    if (list is List) {
      for (final item in list) {
        if (item is Map) {
          final loc = SavedLocation.fromJson(Map<String, dynamic>.from(item));
          if (loc != null) result.add(loc);
        }
      }
    }
    return result;
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
}

/// A rider's saved Home/Work address with coordinates, as returned by
/// GET /api/users/me/saved-locations.
class SavedLocation {
  final String label;
  final String address;
  final LatLng coordinates;

  const SavedLocation({
    required this.label,
    required this.address,
    required this.coordinates,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'address': address,
        'coordinates': {
          'lat': coordinates.latitude,
          'lng': coordinates.longitude,
        },
      };

  static SavedLocation? fromJson(Map<String, dynamic> json) {
    final label = json['label'];
    final address = json['address'];
    final coords = json['coordinates'];
    if (label is! String || address is! String || coords is! Map) return null;
    final lat = coords['lat'];
    final lng = coords['lng'];
    if (lat is! num || lng is! num) return null;
    return SavedLocation(
      label: label,
      address: address,
      coordinates: LatLng(lat.toDouble(), lng.toDouble()),
    );
  }
}

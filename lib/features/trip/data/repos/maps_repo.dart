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

  /// Saved Home/Work addresses (rider). label is "home" | "work".
  Future<Map<String, SavedLocation>> getSavedLocations() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.savedLocations);
      final data = _asMap(res.data);
      final list = data['savedLocations'];
      final result = <String, SavedLocation>{};
      if (list is List) {
        for (final item in list) {
          if (item is Map) {
            final loc = SavedLocation.fromJson(Map<String, dynamic>.from(item));
            if (loc != null) result[loc.label] = loc;
          }
        }
      }
      return result;
    });
  }

  Future<void> upsertSavedLocation({
    required String label,
    required String address,
    required LatLng coordinates,
  }) {
    return guard(() async {
      await _client.dio.put(
        ApiEndpoints.savedLocation(label),
        data: {
          'address': address,
          'coordinates': {
            'lat': coordinates.latitude,
            'lng': coordinates.longitude,
          },
        },
      );
    });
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

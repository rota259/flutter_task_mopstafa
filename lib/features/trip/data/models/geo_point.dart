import 'package:latlong2/latlong.dart';

import '../../../../core/network/repository_base.dart';

/// A geo point with an optional human address (matches the backend
/// origin/destination {lat,lng,address} shape).
class GeoPoint {
  final double lat;
  final double lng;
  final String? address;

  const GeoPoint({required this.lat, required this.lng, this.address});

  LatLng get latLng => LatLng(lat, lng);

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    if (address != null) 'address': address,
  };

  static GeoPoint? fromJson(dynamic json) {
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    final address = map.str(['address', 'name', 'label']);

    // Backend shape: coordinates is an OBJECT { lat, lng }.
    final coords = map.pick(['coordinates', 'location.coordinates']);
    if (coords is Map) {
      final c = Map<String, dynamic>.from(coords);
      final lat = c.dbl(['lat', 'latitude']);
      final lng = c.dbl(['lng', 'lon', 'longitude']);
      if (lat != null && lng != null) {
        return GeoPoint(lat: lat, lng: lng, address: address);
      }
    }

    // Flat shape: { lat, lng }.
    final lat = map.dbl(['lat', 'latitude', 'y']);
    final lng = map.dbl(['lng', 'lon', 'longitude', 'x']);
    if (lat != null && lng != null) {
      return GeoPoint(lat: lat, lng: lng, address: address);
    }

    // GeoJSON array [lng, lat].
    if (coords is List && coords.length >= 2) {
      return GeoPoint(
        lat: (coords[1] as num).toDouble(),
        lng: (coords[0] as num).toDouble(),
        address: address,
      );
    }
    return null;
  }
}

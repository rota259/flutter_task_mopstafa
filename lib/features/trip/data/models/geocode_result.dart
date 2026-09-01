import 'package:latlong2/latlong.dart';

import '../../../../core/network/repository_base.dart';
import 'geo_point.dart';

/// Result of POST /api/map/geocode and /reverse-geocode.
class GeocodeResult {
  final double lat;
  final double lng;
  final String? address;

  const GeocodeResult({required this.lat, required this.lng, this.address});

  LatLng get latLng => LatLng(lat, lng);

  factory GeocodeResult.fromJson(Map<String, dynamic> json) {
    // Response may be wrapped (data/result) or be a list of candidates.
    final map = json.mapField(['data', 'result', 'location']) ?? json;
    final point = GeoPoint.fromJson(map);
    return GeocodeResult(
      lat: point?.lat ?? map.dbl(['lat', 'latitude']) ?? 0,
      lng: point?.lng ?? map.dbl(['lng', 'lon', 'longitude']) ?? 0,
      address: map.str(['address', 'formattedAddress', 'displayName', 'name']),
    );
  }
}

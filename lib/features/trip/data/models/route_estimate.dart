import 'package:latlong2/latlong.dart';

import '../../../../core/network/repository_base.dart';

/// Result of POST /api/map/route — geometry + fare estimate + distance.
class RouteEstimate {
  final List<LatLng> points;
  final double? distanceMeters;
  // Backend sends distance already in km (`distance_km`/`distanceKm`), not
  // meters — a separate field so existing `distanceMeters` consumers (which
  // assume real meters, e.g. driver_available_trips.dart's `/ 1000`) are
  // untouched.
  final double? distanceKm;
  final double? durationSeconds;
  final double? fare;

  const RouteEstimate({
    required this.points,
    this.distanceMeters,
    this.distanceKm,
    this.durationSeconds,
    this.fare,
  });

  factory RouteEstimate.fromJson(Map<String, dynamic> json) {
    final root = json.mapField(['data', 'result', 'route']) ?? json;

    // Geometry: GeoJSON LineString coordinates [lng,lat], or polyline list,
    // or nested under geometry.coordinates / routes[0].geometry.
    final coords = root.pick([
      'geometry.coordinates',
      'coordinates',
      'points',
      'polyline',
      'routes.0.geometry.coordinates',
    ]);
    final points = <LatLng>[];
    if (coords is List) {
      for (final c in coords) {
        if (c is List && c.length >= 2) {
          points.add(LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()));
        } else if (c is Map) {
          final m = Map<String, dynamic>.from(c);
          final lat = m.dbl(['lat', 'latitude']);
          final lng = m.dbl(['lng', 'lon', 'longitude']);
          if (lat != null && lng != null) points.add(LatLng(lat, lng));
        }
      }
    }

    return RouteEstimate(
      points: points,
      distanceMeters: root.dbl([
        'distance',
        'distanceMeters',
        'distance_m',
        'routes.0.distance',
      ]),
      distanceKm: root.dbl(['distance_km', 'distanceKm']),
      durationSeconds: root.dbl([
        'duration',
        'durationSeconds',
        'duration_s',
        'eta',
        'routes.0.duration',
      ]),
      // `/api/map/route` returns `fare` as a full breakdown OBJECT
      // ({ total, baseFare, ... }); older/other shapes send a plain number.
      // Read the nested total FIRST so the estimate isn't null (which would
      // leave the "Confirm & Request Ride" button permanently disabled).
      fare: root.dbl([
        'fare.total',
        'fare.amount',
        'fare',
        'fareEstimate',
        'estimatedFare',
        'price',
        'cost',
      ]),
    );
  }
}

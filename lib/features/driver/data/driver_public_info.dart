import 'package:latlong2/latlong.dart';

import '../../../core/network/repository_base.dart';

/// Public driver info shown to a rider, parsed from
/// GET /api/driver/profile/:id → data: { user: {...}, driver: {...} }.
class DriverPublicInfo {
  final String name;
  final double? rating;
  final String? make;
  final String? model;
  final String? plate;
  final String? color;

  /// Driver's last known location (from driver.currentLocation, GeoJSON [lng,lat]).
  final LatLng? location;

  const DriverPublicInfo({
    required this.name,
    this.rating,
    this.make,
    this.model,
    this.plate,
    this.color,
    this.location,
  });

  /// [data] is the unwrapped `data` object: { user, driver }.
  factory DriverPublicInfo.fromResponse(Map<String, dynamic> data) {
    final user = data.mapField(['user']) ?? const {};
    final driver = data.mapField(['driver']) ?? const {};
    final vehicle = driver.mapField(['vehicle', 'vehicleInfo', 'car']) ?? const {};

    LatLng? loc;
    final cl = driver.mapField(['currentLocation', 'location']);
    if (cl != null) {
      final coords = cl['coordinates'];
      if (coords is List && coords.length >= 2) {
        final lng = (coords[0] as num).toDouble();
        final lat = (coords[1] as num).toDouble();
        if (!(lat == 0 && lng == 0)) loc = LatLng(lat, lng);
      }
    }

    return DriverPublicInfo(
      name: user.str(['fullName', 'name']) ??
          driver.str(['fullName', 'name']) ??
          'Your driver',
      rating: user.dbl(['rating']) ?? driver.dbl(['rating']),
      make: vehicle.str(['make', 'brand']),
      model: vehicle.str(['model']),
      plate: vehicle.str(['plateNumber', 'plate', 'licensePlate']),
      color: vehicle.str(['color', 'colour']),
      location: loc,
    );
  }

  String get vehicleLabel =>
      [color, make, model].where((s) => s != null && s.isNotEmpty).join(' ');
}

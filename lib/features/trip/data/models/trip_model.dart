import 'package:latlong2/latlong.dart';

import '../../../../core/network/repository_base.dart';
import 'trip_status.dart';
import 'geo_point.dart';
import 'route_estimate.dart';

/// A trip as returned by /api/trips/* . Tolerant to id/_id, status variants,
/// driver id under driverId/driver._id, fare/price, pin, rating.
class TripModel {
  final String id;
  final TripStatus status;
  final String rawStatus;
  final GeoPoint? origin;
  final GeoPoint? destination;
  final String? driverId;
  final String? riderId;
  final String? riderName;
  final String? riderPhone;
  final String? driverPhone;
  final String? pin;
  final double? fare;
  final double? basePrice;
  final double? pickupSurcharge;
  final double? distanceMeters;
  // Backend sends this in km (`distanceKm`), not meters — see the identical
  // note on RouteEstimate.distanceKm.
  final double? distanceKm;
  final String? cancelReason;
  final double? riderRating;
  final double? driverRating;
  final List<LatLng> routePoints;

  /// Set once the driver confirms arrival at pickup (POST /:id/arrived).
  /// Drives the 3-minute no-show wait timer — the backend, not this client
  /// timestamp, is the source of truth for whether 3 minutes have elapsed.
  final DateTime? arrivedAt;

  const TripModel({
    required this.id,
    required this.status,
    required this.rawStatus,
    this.origin,
    this.destination,
    this.driverId,
    this.riderId,
    this.riderName,
    this.riderPhone,
    this.driverPhone,
    this.pin,
    this.fare,
    this.basePrice,
    this.pickupSurcharge,
    this.distanceMeters,
    this.distanceKm,
    this.cancelReason,
    this.riderRating,
    this.driverRating,
    this.routePoints = const [],
    this.arrivedAt,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    // unwrap { data: {...} } / { trip: {...} }
    // Backend wraps as { success, message, data: { trip: {...} } }.
    final map = json.mapField(['data.trip', 'trip', 'data', 'result']) ?? json;

    final rawStatus = map.str(['status', 'state', 'tripStatus']) ?? '';

    // driver id can be a plain id or a nested populated object.
    String? driverId = map.str(['driverId', 'driver_id', 'driver']);
    String? driverPhone = map.str(['driverPhone']);
    final driverObj = map.mapField(['driver']);
    if (driverObj != null) {
      driverId = driverObj.str(['id', '_id', 'userId']) ?? driverId;
      driverPhone ??= driverObj.str(['phone']);
    }

    String? riderId = map.str(['riderId', 'rider_id', 'rider', 'userId']);
    String? riderPhone = map.str(['riderPhone']);
    final riderObj = map.mapField(['rider', 'user']);
    String? riderName = map.str(['riderName']);
    if (riderObj != null) {
      riderId = riderObj.str(['id', '_id']) ?? riderId;
      riderName ??= riderObj.str(['name', 'fullName']);
      riderPhone ??= riderObj.str(['phone']);
    }

    final geo = RouteEstimate.fromJson(map);

    // fare may be a flat number or an object { total, basePrice,
    // pickupSurcharge, ... }.
    double? fare =
        map.dbl(['fare', 'price', 'cost', 'fareEstimate', 'estimatedFare']);
    final fareObj = map.mapField(['fare']);
    if (fareObj != null) {
      fare = fareObj.dbl(['total', 'amount', 'totalFare']) ?? fare;
    }
    final basePrice = fareObj?.dbl(['basePrice']);
    final pickupSurcharge = fareObj?.dbl(['pickupSurcharge']);

    // routePoints: backend returns [{ lat, lng, _id }, ...].
    var points = geo.points;
    if (points.isEmpty) {
      final rp = map.pick(['routePoints', 'route_points']);
      if (rp is List) {
        points = rp
            .whereType<Map>()
            .map((e) {
              final m = Map<String, dynamic>.from(e);
              final la = m.dbl(['lat', 'latitude']);
              final ln = m.dbl(['lng', 'lon', 'longitude']);
              return (la != null && ln != null) ? LatLng(la, ln) : null;
            })
            .whereType<LatLng>()
            .toList();
      }
    }

    return TripModel(
      id: map.str(['id', '_id', 'tripId']) ?? '',
      status: tripStatusFromString(rawStatus),
      rawStatus: rawStatus,
      origin: GeoPoint.fromJson(map.pick(['origin', 'pickup', 'from'])),
      destination:
          GeoPoint.fromJson(map.pick(['destination', 'dropoff', 'to'])),
      driverId: driverId,
      riderId: riderId,
      riderName: riderName,
      riderPhone: riderPhone,
      driverPhone: driverPhone,
      // PIN: 4-digit code the driver needs to start the trip.
      pin: map.str(['pin', 'startPin', 'otp', 'code']),
      fare: fare,
      basePrice: basePrice,
      pickupSurcharge: pickupSurcharge,
      distanceMeters: map.dbl(['distance', 'distanceMeters']),
      distanceKm: map.dbl(['distanceKm', 'distance_km']),
      cancelReason: map.str(['cancelReason', 'reason', 'cancellationReason']),
      riderRating: map.dbl(['riderRating', 'ratingByDriver']),
      driverRating: map.dbl(['driverRating', 'ratingByRider']),
      routePoints: points,
      arrivedAt: DateTime.tryParse(map.str(['arrivedAt']) ?? ''),
    );
  }
}

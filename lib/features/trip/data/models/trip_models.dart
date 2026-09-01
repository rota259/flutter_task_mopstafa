import 'package:latlong2/latlong.dart';

import '../../../../core/network/repository_base.dart';

/// Trip lifecycle. Server statuses are UNCONFIRMED — the contract assumes:
///   requested → accepted → in_progress → completed | cancelled
/// [tripStatusFromString] accepts common variants and flags unknown ones.
enum TripStatus {
  requested,
  accepted,
  inProgress,
  completed,
  cancelled,
  unknown,
}

TripStatus tripStatusFromString(String? value) {
  switch (value?.toLowerCase().trim().replaceAll('-', '_')) {
    case 'requested':
    case 'pending':
    case 'searching':
    case 'matching':
    case 'created':
      return TripStatus.requested;
    case 'accepted':
    case 'matched':
    case 'assigned':
    case 'driver_assigned':
    case 'driver_en_route':
    case 'arrived':
      return TripStatus.accepted;
    case 'in_progress':
    case 'inprogress':
    case 'started':
    case 'ongoing':
    case 'on_trip':
      return TripStatus.inProgress;
    case 'completed':
    case 'complete':
    case 'finished':
    case 'done':
      return TripStatus.completed;
    case 'cancelled':
    case 'canceled':
    case 'declined':
    case 'rejected':
      return TripStatus.cancelled;
    default:
      return TripStatus.unknown;
  }
}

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

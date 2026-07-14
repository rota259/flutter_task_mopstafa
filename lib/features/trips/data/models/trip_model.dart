import 'package:equatable/equatable.dart';

import '../../../../core/network/repository_base.dart';

/// Flat trip row for the history list + details screen. Built tolerantly from
/// the backend trip shape returned by GET /api/trips/history and
/// GET /api/trips/:id (both populate rider + driver).
class TripModel extends Equatable {
  final String id;
  final String date;
  final String time;
  final String pickup;
  final String dropoff;
  final double price;
  final String status;

  /// Trip distance in km, when the backend provides it.
  final double? distanceKm;

  // Populated participant info (used by the details screen).
  final String? driverName;
  final double? driverRating;
  final String? riderName;
  final double? riderRating;

  const TripModel({
    required this.id,
    required this.date,
    required this.time,
    required this.pickup,
    required this.dropoff,
    required this.price,
    required this.status,
    this.distanceKm,
    this.driverName,
    this.driverRating,
    this.riderName,
    this.riderRating,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    // A single-trip response wraps as { data: { trip: {...} } }; history list
    // items are already bare trip objects (none of these keys present).
    final map = json.mapField(['data.trip', 'trip', 'data']) ?? json;

    // origin/destination may be nested objects with an address.
    String addr(List<String> keys, String fallback) {
      final v = map.pick(keys);
      if (v is Map) {
        final m = Map<String, dynamic>.from(v);
        return m.str(['address', 'name', 'label']) ?? fallback;
      }
      return v?.toString() ?? fallback;
    }

    // fare may be a flat number or an object { total, ... }.
    double price = map.dbl(['fare', 'price', 'cost', 'amount']) ?? 0;
    final fareObj = map.mapField(['fare']);
    if (fareObj != null) {
      price = fareObj.dbl(['total', 'amount', 'totalFare']) ?? price;
    }

    // Populated participant objects: { fullName, rating, ... }.
    String? driverName;
    double? driverRating;
    final driverObj = map.mapField(['driver']);
    if (driverObj != null) {
      driverName = driverObj.str(['fullName', 'name']);
      driverRating = driverObj.dbl(['rating']);
    }
    String? riderName;
    double? riderRating;
    final riderObj = map.mapField(['rider', 'user']);
    if (riderObj != null) {
      riderName = riderObj.str(['fullName', 'name']);
      riderRating = riderObj.dbl(['rating']);
    }

    // Parse a timestamp into date + time, if present.
    String date = '';
    String time = '';
    final ts = map.str(
        ['completedAt', 'createdAt', 'created_at', 'date', 'requestedAt']);
    if (ts != null) {
      final parsed = DateTime.tryParse(ts);
      if (parsed != null) {
        final l = parsed.toLocal();
        date = '${l.year}-${_pad(l.month)}-${_pad(l.day)}';
        time = '${_pad(l.hour)}:${_pad(l.minute)}';
      } else {
        date = ts;
      }
    }

    return TripModel(
      id: map.str(['id', '_id', 'tripId']) ?? '',
      date: date,
      time: time,
      pickup: addr(['origin', 'pickup', 'from'], 'Pickup'),
      dropoff: addr(['destination', 'dropoff', 'to'], 'Destination'),
      price: price,
      status: map.str(['status', 'state']) ?? '',
      distanceKm: map.dbl(['distanceKm', 'distance_km', 'distance']),
      driverName: driverName,
      driverRating: driverRating,
      riderName: riderName,
      riderRating: riderRating,
    );
  }

  /// Flat serialization for the local cache (round-trips 1:1 with [fromCache],
  /// unlike [fromJson] which parses the richer/nested backend shape).
  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'time': time,
        'pickup': pickup,
        'dropoff': dropoff,
        'price': price,
        'status': status,
        'distanceKm': distanceKm,
        'driverName': driverName,
        'driverRating': driverRating,
        'riderName': riderName,
        'riderRating': riderRating,
      };

  factory TripModel.fromCache(Map<String, dynamic> j) => TripModel(
        id: (j['id'] ?? '').toString(),
        date: (j['date'] ?? '').toString(),
        time: (j['time'] ?? '').toString(),
        pickup: (j['pickup'] ?? 'Pickup').toString(),
        dropoff: (j['dropoff'] ?? 'Destination').toString(),
        price: (j['price'] is num) ? (j['price'] as num).toDouble() : 0,
        status: (j['status'] ?? '').toString(),
        distanceKm:
            (j['distanceKm'] is num) ? (j['distanceKm'] as num).toDouble() : null,
        driverName: j['driverName'] as String?,
        driverRating: (j['driverRating'] is num)
            ? (j['driverRating'] as num).toDouble()
            : null,
        riderName: j['riderName'] as String?,
        riderRating: (j['riderRating'] is num)
            ? (j['riderRating'] as num).toDouble()
            : null,
      );

  static String _pad(int n) => n.toString().padLeft(2, '0');

  bool get isCancelled => status.toLowerCase().contains('cancel');

  @override
  List<Object?> get props => [
        id,
        date,
        time,
        pickup,
        dropoff,
        price,
        status,
        distanceKm,
        driverName,
        driverRating,
        riderName,
        riderRating,
      ];
}

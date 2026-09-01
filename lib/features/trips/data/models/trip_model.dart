import 'package:equatable/equatable.dart';

import '../../../../core/network/repository_base.dart';

part 'trip_model_json.dart';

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

  factory TripModel.fromJson(Map<String, dynamic> json) =>
      _tripModelFromJson(json);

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

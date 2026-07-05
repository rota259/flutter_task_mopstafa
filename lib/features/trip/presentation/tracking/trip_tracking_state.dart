import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../../driver/data/driver_public_info.dart';
import '../../data/models/trip_models.dart';

class TripTrackingState extends Equatable {
  /// Latest trip snapshot from polling (null until first fetch).
  final TripModel? trip;

  /// Assigned driver info (loaded once the trip is accepted).
  final DriverPublicInfo? driver;

  /// Driver's last known location (refreshed each poll while assigned).
  final LatLng? driverLocation;

  /// Estimated minutes to pickup (computed client-side from distance).
  final int? etaMinutes;

  final bool loadingInitial;
  final bool searchTimedOut;
  final bool actionInFlight;
  final String? error;
  final bool rated;

  const TripTrackingState({
    this.trip,
    this.driver,
    this.driverLocation,
    this.etaMinutes,
    this.loadingInitial = true,
    this.searchTimedOut = false,
    this.actionInFlight = false,
    this.error,
    this.rated = false,
  });

  TripStatus get status => trip?.status ?? TripStatus.requested;

  TripTrackingState copyWith({
    TripModel? trip,
    DriverPublicInfo? driver,
    LatLng? driverLocation,
    int? etaMinutes,
    bool? loadingInitial,
    bool? searchTimedOut,
    bool? actionInFlight,
    String? error,
    bool clearError = false,
    bool? rated,
  }) {
    return TripTrackingState(
      trip: trip ?? this.trip,
      driver: driver ?? this.driver,
      driverLocation: driverLocation ?? this.driverLocation,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      loadingInitial: loadingInitial ?? this.loadingInitial,
      searchTimedOut: searchTimedOut ?? this.searchTimedOut,
      actionInFlight: actionInFlight ?? this.actionInFlight,
      error: clearError ? null : (error ?? this.error),
      rated: rated ?? this.rated,
    );
  }

  @override
  List<Object?> get props => [
    trip?.id,
    trip?.status,
    trip?.driverId,
    trip?.fare,
    trip?.pin,
    driver?.name,
    driver?.plate,
    driverLocation,
    etaMinutes,
    loadingInitial,
    searchTimedOut,
    actionInFlight,
    error,
    rated,
  ];
}

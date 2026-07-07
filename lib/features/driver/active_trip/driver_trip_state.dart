import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../trip/data/models/trip_models.dart';

/// Geofence radius: the "Arrived" button only appears once the driver's live
/// GPS is within this distance of the pickup point (anti-cheat).
const double kArrivalGeofenceMeters = 500;

/// How long the driver must wait, after confirming arrival, before a
/// no-penalty "rider no-show" cancellation is allowed. Mirrors the backend's
/// own enforcement (NO_SHOW_WAIT_MS in tripController.ts) — this local copy
/// only drives the UI countdown; the server independently re-checks it.
const Duration kNoShowWait = Duration(minutes: 3);

const double kNoShowCompensationEgp = 15;

class DriverTripState extends Equatable {
  final TripModel? trip;
  final LatLng? driverLocation;

  /// Route polyline driver → pickup (from /api/map/route).
  final List<LatLng> headingRoute;

  final bool loading;

  /// Driver tapped "Arrived" — reveals the PIN entry. Derived from the
  /// backend trip status too (rawStatus == "arrived"), so restoring the
  /// screen (app restart, cubit recreated) shows the right panel without
  /// requiring the driver to tap Arrived again.
  final bool arrived;

  final bool actionInFlight;

  /// Error specific to PIN entry (wrong pin) — keeps the field, allows retry.
  final String? pinError;

  /// PIN attempts remaining before the backend auto-cancels (null = unknown).
  final int? attemptsLeft;

  /// True once the driver has submitted their rating of the rider.
  final bool rated;

  /// Error from a rejected cancel attempt (e.g. "wait N more seconds for a
  /// no-show"), shown on the cancel-reasons screen.
  final String? cancelError;

  /// EGP paid out for a verified no-show cancel — shown once, then cleared.
  final double? compensationPaid;

  final String? error;

  const DriverTripState({
    this.trip,
    this.driverLocation,
    this.headingRoute = const [],
    this.loading = true,
    this.arrived = false,
    this.actionInFlight = false,
    this.pinError,
    this.attemptsLeft,
    this.rated = false,
    this.cancelError,
    this.compensationPaid,
    this.error,
  });

  TripStatus get status => trip?.status ?? TripStatus.accepted;

  /// True once the driver's live location is within [kArrivalGeofenceMeters]
  /// of the pickup point — gates the "Arrived" button.
  bool get isNearPickup {
    final pickup = trip?.origin?.latLng;
    final here = driverLocation;
    if (pickup == null || here == null) return false;
    return const Distance()(here, pickup) <= kArrivalGeofenceMeters;
  }

  /// Elapsed time since arrival, or null if not yet arrived.
  Duration? get waitElapsed {
    final at = trip?.arrivedAt;
    if (at == null) return null;
    final elapsed = DateTime.now().difference(at);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// True once the driver has waited long enough to cancel a no-show for
  /// free (matches the backend's server-enforced threshold).
  bool get canCancelNoShowFree {
    final elapsed = waitElapsed;
    return elapsed != null && elapsed >= kNoShowWait;
  }

  DriverTripState copyWith({
    TripModel? trip,
    LatLng? driverLocation,
    List<LatLng>? headingRoute,
    bool? loading,
    bool? arrived,
    bool? actionInFlight,
    String? pinError,
    bool clearPinError = false,
    int? attemptsLeft,
    bool? rated,
    String? cancelError,
    bool clearCancelError = false,
    double? compensationPaid,
    bool clearCompensationPaid = false,
    String? error,
    bool clearError = false,
  }) {
    return DriverTripState(
      trip: trip ?? this.trip,
      driverLocation: driverLocation ?? this.driverLocation,
      headingRoute: headingRoute ?? this.headingRoute,
      loading: loading ?? this.loading,
      arrived: arrived ?? this.arrived,
      actionInFlight: actionInFlight ?? this.actionInFlight,
      pinError: clearPinError ? null : (pinError ?? this.pinError),
      attemptsLeft: attemptsLeft ?? this.attemptsLeft,
      rated: rated ?? this.rated,
      cancelError: clearCancelError ? null : (cancelError ?? this.cancelError),
      compensationPaid: clearCompensationPaid
          ? null
          : (compensationPaid ?? this.compensationPaid),
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    trip?.id,
    trip?.status,
    trip?.arrivedAt,
    driverLocation,
    headingRoute.length,
    loading,
    arrived,
    actionInFlight,
    pinError,
    attemptsLeft,
    rated,
    cancelError,
    compensationPaid,
    error,
  ];
}

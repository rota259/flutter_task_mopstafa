import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/network/api_error.dart';
import '../../../core/services/location_service.dart';
import '../../trip/data/models/trip_models.dart';
import '../../trip/data/repos/maps_repo.dart';
import '../../trip/data/repos/trip_repo.dart';
import '../data/driver_repo.dart';
import 'driver_trip_state.dart';

/// Driver's view of an accepted trip:
///   accepted → (Arrived → enter PIN → start) → in_progress → (complete)
///
/// Polls the trip to detect a rider cancellation, and periodically pushes the
/// driver's GPS. Timers pause while backgrounded and are cancelled on close.
class DriverTripCubit extends Cubit<DriverTripState> {
  final TripRepo _tripRepo;
  final DriverRepo _driverRepo;
  final MapsRepo _mapsRepo;
  final String tripId;

  static const Duration pollInterval = Duration(seconds: 5);
  static const Duration locationInterval = Duration(seconds: 10);

  Timer? _pollTimer;
  Timer? _locationTimer;
  bool _fetching = false;
  bool _routeLoaded = false;

  DriverTripCubit(
    this._tripRepo,
    this._driverRepo,
    this._mapsRepo,
    this.tripId,
  ) : super(const DriverTripState());

  Future<void> start() async {
    await _refreshLocation();
    await _poll();
    resume();
  }

  void resume() {
    _pollTimer?.cancel();
    _locationTimer?.cancel();
    _pollTimer = Timer.periodic(pollInterval, (_) => _poll());
    _locationTimer =
        Timer.periodic(locationInterval, (_) => _refreshLocation());
  }

  void pause() {
    _pollTimer?.cancel();
    _locationTimer?.cancel();
    _pollTimer = null;
    _locationTimer = null;
  }

  Future<void> _poll() async {
    if (_fetching || isClosed) return;
    _fetching = true;
    try {
      final trip = await _tripRepo.getTrip(tripId);
      if (isClosed) return;
      emit(state.copyWith(
        trip: trip,
        loading: false,
        clearError: true,
        // Derive from backend truth too (not just the local button tap) so
        // restoring the screen (app restart, cubit recreated mid-trip) shows
        // the PIN/wait-timer panel without the driver re-tapping Arrived.
        arrived: state.arrived || trip.rawStatus == 'arrived',
      ));
      if (trip.status == TripStatus.completed ||
          trip.status == TripStatus.cancelled) {
        pause();
      }
      _maybeLoadHeadingRoute(trip);
    } on ApiError catch (e) {
      if (!isClosed) emit(state.copyWith(loading: false, error: e.message));
    } finally {
      _fetching = false;
    }
  }

  Future<void> _refreshLocation() async {
    try {
      final Position pos = await LocationService.getCurrentLocation();
      final here = LatLng(pos.latitude, pos.longitude);
      if (!isClosed) emit(state.copyWith(driverLocation: here));
      try {
        await _driverRepo.updateLocation(here);
      } on ApiError {
        // best-effort
      }
      _maybeLoadHeadingRoute(state.trip);
    } catch (_) {
      // location unavailable
    }
  }

  /// Draw driver → pickup route once, while heading to pickup.
  Future<void> _maybeLoadHeadingRoute(TripModel? trip) async {
    if (_routeLoaded || trip == null) return;
    final pickup = trip.origin?.latLng;
    final here = state.driverLocation;
    if (pickup == null || here == null) return;
    if (trip.status != TripStatus.accepted) return;
    _routeLoaded = true;
    try {
      final route = await _mapsRepo.route(origin: here, destination: pickup);
      if (!isClosed) emit(state.copyWith(headingRoute: route.points));
    } on ApiError {
      _routeLoaded = false; // allow a later retry
    }
  }

  /// POST /api/trips/:id/arrived — the backend stamps `arrivedAt` (source of
  /// truth for the no-show wait timer) and notifies the rider.
  Future<void> markArrived() async {
    if (state.actionInFlight) return;
    emit(state.copyWith(actionInFlight: true, clearError: true));
    try {
      final trip = await _driverRepo.markArrived(tripId);
      if (isClosed) return;
      emit(state.copyWith(trip: trip, arrived: true, actionInFlight: false));
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionInFlight: false, error: e.message));
      }
    }
  }

  /// POST /api/trips/:id/cancel { reason, reasonCode }. For "rider_no_show"
  /// the backend independently re-verifies the 3-minute wait and pays out
  /// compensation — a rejection (too early) surfaces via [cancelError] rather
  /// than the generic [error] so the reasons screen can show it inline.
  Future<void> cancel({required String reasonCode, required String reasonText}) async {
    if (state.actionInFlight) return;
    emit(state.copyWith(actionInFlight: true, clearCancelError: true));
    try {
      final compensation = await _tripRepo.cancelTrip(
        tripId,
        reason: reasonText,
        reasonCode: reasonCode,
      );
      pause();
      if (!isClosed) {
        emit(state.copyWith(
          actionInFlight: false,
          compensationPaid: compensation,
        ));
      }
      await _poll(); // refresh to the cancelled snapshot
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionInFlight: false, cancelError: e.message));
      }
    }
  }

  /// Verify the rider's PIN and start the trip. The backend returns 200 even
  /// for a wrong PIN (with attemptsLeft) and auto-cancels after 3 failures.
  Future<void> startTrip(String pin) async {
    if (state.actionInFlight) return;
    emit(state.copyWith(actionInFlight: true, clearPinError: true));
    try {
      final result = await _driverRepo.startTrip(tripId, pin: pin);
      if (isClosed) return;

      if (result.pinValid && result.trip != null) {
        // Started → in_progress.
        emit(state.copyWith(trip: result.trip, actionInFlight: false));
      } else if (result.cancelled) {
        // 3rd wrong attempt → backend cancelled the trip.
        pause();
        emit(state.copyWith(
          trip: result.trip, // cancelled snapshot (status: cancelled)
          actionInFlight: false,
          pinError: result.message ?? 'Trip cancelled — PIN failed',
          attemptsLeft: 0,
        ));
      } else {
        // Wrong PIN, attempts remaining.
        emit(state.copyWith(
          actionInFlight: false,
          attemptsLeft: result.attemptsLeft,
          pinError: result.message ??
              (result.attemptsLeft != null
                  ? 'Incorrect PIN. ${result.attemptsLeft} attempt(s) left.'
                  : 'Incorrect PIN. Please try again.'),
        ));
      }
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionInFlight: false, pinError: e.message));
      }
    }
  }

  Future<void> complete() async {
    if (state.actionInFlight) return;
    emit(state.copyWith(actionInFlight: true, clearError: true));
    try {
      final updated = await _driverRepo.completeTrip(tripId);
      pause();
      if (!isClosed) emit(state.copyWith(trip: updated, actionInFlight: false));
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionInFlight: false, error: e.message));
      }
    }
  }

  /// Driver rates the rider after completion → POST /api/trips/:id/rate.
  Future<void> rate({required int rating, String? comment}) async {
    if (state.actionInFlight) return;
    emit(state.copyWith(actionInFlight: true, clearError: true));
    try {
      await _tripRepo.rateTrip(tripId, rating: rating, comment: comment);
      if (!isClosed) emit(state.copyWith(actionInFlight: false, rated: true));
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionInFlight: false, error: e.message));
      }
    }
  }

  @override
  Future<void> close() {
    pause();
    return super.close();
  }
}

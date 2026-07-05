import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/network/api_error.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/session_manager.dart';
import '../../trip/data/models/trip_models.dart';
import '../data/driver_repo.dart';
import 'driver_dispatch_state.dart';

/// Driver matching screen logic:
///  - go online → PATCH /availability { isAvailable: true }
///  - while online, poll GET /trips/available and sort nearest-first
///  - accept → POST /:id/accept (race-safe: conflict ⇒ remove + toast)
///  - periodically PATCH /driver/location with GPS
///
/// All timers are paused while backgrounded and cancelled on close.
class DriverDispatchCubit extends Cubit<DriverDispatchState> {
  final DriverRepo _repo;
  final SessionManager _session;

  static const Duration pollInterval = Duration(seconds: 4);
  static const Duration locationInterval = Duration(seconds: 10);
  static const Duration persistInterval = Duration(seconds: 15);
  static final Distance _distance = const Distance();

  Timer? _pollTimer;
  Timer? _locationTimer;
  Timer? _persistTimer;
  bool _fetching = false;

  DriverDispatchCubit(this._repo, this._session)
      : super(const DriverDispatchState());

  /// Restore the persisted online state after app restart. If the driver was
  /// online when the app was killed, automatically go online again.
  Future<void> restoreOnlineState() async {
    final wasOnline = await _session.readOnlineState();
    if (wasOnline) {
      await goOnline();
    }
  }

  /// Load today's already-accumulated online time (resetting on a new day) so
  /// the home counter shows the running daily total even before going online.
  /// (Online-session restore is handled by [restoreOnlineState].)
  Future<void> hydrateOnlineTime() async {
    final todaySecs = await _session.onlineSecondsToday();
    if (isClosed) return;
    emit(state.copyWith(accumulatedOnlineToday: Duration(seconds: todaySecs)));
  }

  Future<void> goOnline({bool notifyBackend = true}) async {
    if (state.toggling) return;
    emit(state.copyWith(toggling: true, clearMessage: true, blocked: false));
    try {
      if (notifyBackend) await _repo.setAvailability(true);
      await _session.saveOnlineState(true);
      // Pick up any time already accumulated earlier today, then start a fresh
      // segment. Daily reset is handled inside the session store.
      final todaySecs = await _session.onlineSecondsToday();
      emit(state.copyWith(
        isOnline: true,
        toggling: false,
        loadingTrips: true,
        onlineSince: DateTime.now(),
        accumulatedOnlineToday: Duration(seconds: todaySecs),
      ));
      await _refreshLocation();
      await _poll();
      _startTimers();
    } on ApiError catch (e) {
      // toggleOnlineStatus only returns 403 for one reason: the platform
      // balance is at/below the block threshold. Flag it distinctly so the
      // UI shows the recharge dialog instead of a generic snackbar.
      emit(state.copyWith(
        toggling: false,
        message: e.message,
        blocked: e.statusCode == 403,
      ));
    }
  }

  Future<void> goOffline() async {
    if (state.toggling) return;
    emit(state.copyWith(toggling: true, clearMessage: true));
    _stopTimers();
    // Persist the current online segment into today's total before going off.
    final newToday = await _accumulateSegment();
    try {
      await _repo.setAvailability(false);
      await _session.saveOnlineState(false);
    } on ApiError catch (e) {
      emit(state.copyWith(message: e.message));
    }
    emit(state.copyWith(
      isOnline: false,
      toggling: false,
      trips: const [],
      clearOnlineSince: true,
      accumulatedOnlineToday: Duration(seconds: newToday),
    ));
  }

  /// Add the elapsed time of the current online segment to today's persisted
  /// total. Returns the new today total (seconds). No-op when offline.
  Future<int> _accumulateSegment() async {
    final since = state.onlineSince;
    if (since == null) return state.accumulatedOnlineToday.inSeconds;
    final secs = DateTime.now().difference(since).inSeconds;
    return _session.addOnlineSeconds(secs);
  }

  void _startTimers() {
    _pollTimer?.cancel();
    _locationTimer?.cancel();
    _persistTimer?.cancel();
    _pollTimer = Timer.periodic(pollInterval, (_) => _poll());
    _locationTimer =
        Timer.periodic(locationInterval, (_) => _refreshLocation());
    // Flush the elapsed online segment to storage every ~15s. pause()/close()
    // also flush on backgrounding/disposal, but some OEMs (e.g. MIUI) kill a
    // backgrounded app before that async write lands — this bounds the max
    // data loss on an abrupt kill to one interval instead of the whole session.
    _persistTimer = Timer.periodic(persistInterval, (_) => _flushElapsed());
  }

  void _stopTimers() {
    _pollTimer?.cancel();
    _locationTimer?.cancel();
    _persistTimer?.cancel();
    _pollTimer = null;
    _locationTimer = null;
    _persistTimer = null;
  }

  /// Bank the elapsed time of the current segment and reset its checkpoint to
  /// now, so the running counter stays correct without double-counting.
  Future<void> _flushElapsed() async {
    final since = state.onlineSince;
    if (since == null || isClosed) return;
    final secs = DateTime.now().difference(since).inSeconds;
    if (secs <= 0) return;
    final newToday = await _session.addOnlineSeconds(secs);
    if (isClosed) return;
    emit(state.copyWith(
      accumulatedOnlineToday: Duration(seconds: newToday),
      onlineSince: DateTime.now(),
    ));
  }

  /// Lifecycle hooks — pause polling while backgrounded. Persist the online
  /// segment so the daily total survives an app kill, and restart the segment
  /// clock from now (no double counting; background time still counts).
  void pause() {
    _stopTimers();
    if (state.onlineSince != null) {
      _accumulateSegment().then((newToday) {
        if (isClosed) return;
        emit(state.copyWith(
          accumulatedOnlineToday: Duration(seconds: newToday),
          onlineSince: DateTime.now(),
        ));
      });
    }
  }

  void resume() {
    if (state.isOnline && _pollTimer == null) _startTimers();
  }

  Future<void> _refreshLocation() async {
    try {
      final Position pos = await LocationService.getCurrentLocation();
      final here = LatLng(pos.latitude, pos.longitude);
      emit(state.copyWith(driverLocation: here));
      // Best-effort push to backend; ignore failures (will retry next tick).
      try {
        await _repo.updateLocation(here);
      } on ApiError {
        // BACKEND TODO: confirm /driver/location accepts {lat,lng}.
      }
    } catch (_) {
      // Location unavailable (permission/services) — keep last known.
    }
  }

  Future<void> _poll() async {
    if (_fetching || isClosed || !state.isOnline) return;
    _fetching = true;
    try {
      final trips = await _repo.availableTrips();
      if (isClosed) return;
      emit(state.copyWith(
        trips: _sortNearest(trips),
        loadingTrips: false,
        clearMessage: true,
      ));
    } on ApiError catch (e) {
      if (!isClosed) {
        emit(state.copyWith(loadingTrips: false, message: e.message));
      }
    } finally {
      _fetching = false;
    }
  }

  /// Client-side nearest-first sort (approximation — see BACKEND TODO about
  /// server-side 2dsphere $near dispatch).
  List<TripModel> _sortNearest(List<TripModel> trips) {
    final here = state.driverLocation;
    if (here == null) return trips;
    final copy = [...trips];
    copy.sort((a, b) {
      final da = a.origin == null
          ? double.maxFinite
          : _distance(here, a.origin!.latLng);
      final db = b.origin == null
          ? double.maxFinite
          : _distance(here, b.origin!.latLng);
      return da.compareTo(db);
    });
    return copy;
  }

  Future<void> accept(String tripId) async {
    if (state.acceptingIds.contains(tripId)) return; // no double-accept
    emit(state.copyWith(
      acceptingIds: {...state.acceptingIds, tripId},
      clearMessage: true,
    ));
    try {
      final trip = await _repo.acceptTrip(tripId);
      _stopTimers();
      emit(state.copyWith(
        acceptedTrip: trip,
        acceptingIds: state.acceptingIds.difference({tripId}),
      ));
    } on ApiError catch (e) {
      final remaining = state.acceptingIds.difference({tripId});
      if (e.isConflict) {
        // Someone else won — remove it and tell the driver.
        emit(state.copyWith(
          trips: state.trips.where((t) => t.id != tripId).toList(),
          acceptingIds: remaining,
          message: 'Trip already taken',
        ));
      } else {
        emit(state.copyWith(acceptingIds: remaining, message: e.message));
      }
    }
  }

  void consumeAccepted() => emit(state.copyWith(clearAccepted: true));

  void dismiss(String tripId) {
    emit(state.copyWith(
      trips: state.trips.where((t) => t.id != tripId).toList(),
    ));
  }

  @override
  Future<void> close() async {
    _stopTimers();
    // Best-effort: bank the in-flight online segment before disposal.
    final since = state.onlineSince;
    if (since != null && state.isOnline) {
      final secs = DateTime.now().difference(since).inSeconds;
      if (secs > 0) await _session.addOnlineSeconds(secs);
    }
    return super.close();
  }
}

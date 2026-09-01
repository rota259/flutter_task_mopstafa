import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/cloudinary_service.dart';
import '../data/safety_check_repo.dart';
import 'driver_safety_state.dart';

/// Watches for a chat-safety identity demand and drives the mandatory,
/// non-dismissable selfie flow (Stage 3). Polls the backend (so the flag is
/// caught even if the WS dropped) and, once a demand is live, runs a local
/// countdown mirroring the server's 15-minute deadline. Started from the
/// driver home so it only polls while the app is in driver context.
class DriverSafetyCubit extends Cubit<DriverSafetyState> {
  final SafetyCheckRepo _repo;

  Timer? _poll;
  Timer? _countdown;
  bool _started = false;

  static const Duration _pollInterval = Duration(seconds: 20);

  DriverSafetyCubit(this._repo) : super(const DriverSafetyState());

  /// Idempotent — safe to call from every driver screen's initState.
  void start() {
    if (_started) return;
    _started = true;
    _checkNow();
    _poll = Timer.periodic(_pollInterval, (_) => _checkNow());
  }

  void stop() {
    _started = false;
    _poll?.cancel();
    _poll = null;
    _countdown?.cancel();
    _countdown = null;
  }

  Future<void> _checkNow() async {
    // Don't disturb an in-flight submission / confirmation.
    if (state.phase == SafetyPhase.uploading ||
        state.phase == SafetyPhase.submitted) {
      return;
    }
    try {
      final demand = await _repo.checkSafetyDemand();
      if (isClosed) return;
      if (demand == null) {
        if (state.phase == SafetyPhase.demand) {
          _countdown?.cancel();
          emit(const DriverSafetyState()); // resolved elsewhere
        }
        return;
      }
      // New or refreshed demand — (re)sync the countdown to the server value.
      emit(state.copyWith(
        phase: SafetyPhase.demand,
        tripId: demand.tripId,
        secondsRemaining: demand.secondsRemaining,
        clearError: true,
      ));
      _startCountdown();
    } catch (_) {
      // Network hiccup — keep whatever we have; the next tick retries.
    }
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed || state.phase != SafetyPhase.demand) return;
      final next = state.secondsRemaining - 1;
      emit(state.copyWith(secondsRemaining: next < 0 ? 0 : next));
    });
  }

  /// Capture → upload to Cloudinary → submit the URL. Stays on the blocking
  /// screen throughout; failures return to the demand phase for a retry.
  Future<void> submitSelfie(String filePath) async {
    final tripId = state.tripId;
    if (tripId == null) return;
    _countdown?.cancel();
    emit(state.copyWith(
        phase: SafetyPhase.uploading, uploadProgress: 0, clearError: true));
    try {
      final url = await CloudinaryService.uploadImage(
        filePath: filePath,
        onProgress: (sent, total) {
          if (total > 0 && !isClosed) {
            emit(state.copyWith(uploadProgress: sent / total));
          }
        },
      );
      await _repo.submitSafetySelfie(tripId: tripId, photoUrl: url);
      if (isClosed) return;
      emit(state.copyWith(phase: SafetyPhase.submitted, clearProgress: true));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        phase: SafetyPhase.demand,
        clearProgress: true,
        error: 'Could not submit. Please try again.',
      ));
      _startCountdown();
    }
  }

  /// Called after the "submitted" confirmation is acknowledged — releases the
  /// gate. (If the admin later rejects, the account is blocked and the next
  /// request 403s.)
  void acknowledgeSubmitted() {
    if (state.phase == SafetyPhase.submitted) {
      emit(const DriverSafetyState());
    }
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    _countdown?.cancel();
    return super.close();
  }
}

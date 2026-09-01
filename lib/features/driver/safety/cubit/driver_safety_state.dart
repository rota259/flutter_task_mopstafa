import 'package:equatable/equatable.dart';

/// idle      — no active demand; the gate shows nothing.
/// demand    — a flag is active; the driver must capture + submit a selfie.
/// uploading — capturing/uploading/submitting in flight.
/// submitted — selfie submitted; brief confirmation, then the gate releases.
enum SafetyPhase { idle, demand, uploading, submitted }

class DriverSafetyState extends Equatable {
  final SafetyPhase phase;
  final String? tripId;
  final int secondsRemaining;
  final double? uploadProgress; // 0..1 while uploading
  final String? error;

  const DriverSafetyState({
    this.phase = SafetyPhase.idle,
    this.tripId,
    this.secondsRemaining = 0,
    this.uploadProgress,
    this.error,
  });

  /// The gate must block the whole app whenever a demand is live or being
  /// answered (not idle).
  bool get isBlocking => phase != SafetyPhase.idle;

  DriverSafetyState copyWith({
    SafetyPhase? phase,
    String? tripId,
    int? secondsRemaining,
    double? uploadProgress,
    String? error,
    bool clearError = false,
    bool clearProgress = false,
  }) {
    return DriverSafetyState(
      phase: phase ?? this.phase,
      tripId: tripId ?? this.tripId,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      uploadProgress:
          clearProgress ? null : (uploadProgress ?? this.uploadProgress),
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [phase, tripId, secondsRemaining, uploadProgress, error];
}

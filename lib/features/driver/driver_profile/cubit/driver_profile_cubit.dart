import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/network/repository_base.dart';
import '../data/models/verification_model.dart';
import '../data/repos/profile_repository.dart';
import 'driver_profile_state.dart';

class DriverProfileCubit extends Cubit<DriverProfileState> {
  final ProfileRepository _repo;

  DriverProfileCubit(this._repo) : super(DriverProfileInitial());

  Future<void> loadProfile() async {
    emit(DriverProfileLoading());
    try {
      final profile = await _repo.getProfile();
      emit(DriverProfileLoaded(profile));
      // Enrich with real daily/weekly completed-trip counts for goal progress.
      await loadGoals();
    } on ApiError catch (e) {
      emit(DriverProfileError(e.message));
    } catch (e) {
      emit(DriverProfileError('Failed to load profile: $e'));
    }
  }

  Future<void> toggleOnlineStatus() async {
    if (state is DriverProfileLoaded) {
      final current = (state as DriverProfileLoaded).profile;
      final newStatus = !current.isOnline;
      emit(DriverProfileLoaded(current.copyWith(isOnline: newStatus)));
      try {
        await _repo.toggleOnlineStatus(newStatus);
      } catch (e) {
        emit(DriverProfileLoaded(current));
        emit(const DriverProfileError('Failed to update status.'));
      }
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (state is DriverProfileLoaded) {
      final current = (state as DriverProfileLoaded).profile;
      emit(DriverProfileUpdating(current));
      try {
        await _repo.updateProfile(data);
        await loadProfile();
      } catch (e) {
        emit(DriverProfileLoaded(current));
        emit(const DriverProfileError('Failed to update profile.'));
      }
    }
  }

  Future<void> uploadDocument({
    required VerificationDocumentType type,
    required String filePath,
  }) async {
    if (state is! DriverProfileLoaded) return;

    final current = (state as DriverProfileLoaded).profile;
    emit(DriverProfileUpdating(current));
    try {
      await _repo.uploadDocument(type: type, filePath: filePath);
      await loadProfile();
    } on ApiError catch (_) {
      emit(DriverProfileLoaded(current));
      rethrow;
    } catch (_) {
      emit(DriverProfileLoaded(current));
      rethrow;
    }
  }

  Future<void> uploadProfilePhoto(String filePath) async {
    if (state is! DriverProfileLoaded) return;

    final current = (state as DriverProfileLoaded).profile;
    emit(DriverProfileUpdating(current));
    try {
      await _repo.uploadProfilePhoto(filePath: filePath);
      await loadProfile();
    } catch (_) {
      emit(DriverProfileLoaded(current));
      rethrow;
    }
  }

  Future<void> updateVehicle(Map<String, dynamic> vehicleData) async {
    if (state is! DriverProfileLoaded) return;

    final current = (state as DriverProfileLoaded).profile;
    emit(DriverProfileUpdating(current));
    try {
      await _repo.updateVehicle(vehicleData);
      await loadProfile();
    } catch (e) {
      emit(DriverProfileLoaded(current));
      emit(const DriverProfileError('Failed to update vehicle.'));
    }
  }

  Future<void> setGoals(int dailyTripTarget, int weeklyTripTarget) async {
    if (state is! DriverProfileLoaded) return;

    final current = (state as DriverProfileLoaded).profile;
    emit(DriverProfileUpdating(current));
    try {
      await _repo.setGoals(dailyTripTarget, weeklyTripTarget);
      await loadProfile();
    } catch (_) {
      emit(DriverProfileLoaded(current));
      rethrow;
    }
  }

  Future<void> loadGoals() async {
    if (state is! DriverProfileLoaded) return;
    try {
      final goalsJson = await _repo.fetchGoals();
      final profile = (state as DriverProfileLoaded).profile;
      final data = goalsJson.mapField(['data']) ?? goalsJson;
      final dailyCompleted = data.integer(['dailyCompleted']) ?? 0;
      final weeklyCompleted = data.integer(['weeklyCompleted']) ?? 0;
      emit(DriverProfileLoaded(profile.copyWith(
        dailyCompletedTrips: dailyCompleted,
        weeklyCompletedTrips: weeklyCompleted,
      )));
    } catch (_) {}
  }
}

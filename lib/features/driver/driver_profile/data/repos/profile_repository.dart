import '../../../../../core/network/repository_base.dart';
import '../models/driver_model.dart';
import '../models/verification_model.dart';
import '../services/profile_api_service.dart';

class ProfileRepository with RepositoryBase {
  final ProfileApiService _api;

  ProfileRepository(this._api);

  Future<DriverModel> getProfile() {
    return guard(() async {
      final json = await _api.fetchProfile();
      return DriverModel.fromJson(json);
    });
  }

  Future<void> toggleOnlineStatus(bool isOnline) {
    return guard(() => _api.updateAvailability(isOnline));
  }

  Future<void> updateProfile(Map<String, dynamic> data) {
    return guard(() => _api.updateProfile(data));
  }

  Future<VerificationItemModel> uploadDocument({
    required VerificationDocumentType type,
    required String filePath,
    void Function(int, int)? onProgress,
  }) {
    return guard(() async {
      final json = await _api.uploadDocument(
        type: type,
        filePath: filePath,
        onProgress: onProgress,
      );
      final itemJson = json.mapField(['data', 'document']) ?? json;
      return VerificationItemModel.fromJson(type, itemJson);
    });
  }

  Future<void> uploadProfilePhoto({
    required String filePath,
    void Function(int, int)? onProgress,
  }) {
    return guard(() => _api.uploadProfilePhoto(
      filePath: filePath,
      onProgress: onProgress,
    ));
  }

  Future<void> updateVehicle(Map<String, dynamic> vehicleData) {
    return guard(() => _api.updateVehicle(vehicleData));
  }

  Future<Map<String, dynamic>> fetchGoals() {
    return guard(() => _api.fetchGoals());
  }

  Future<void> setGoals(int dailyTripTarget, int weeklyTripTarget) {
    return guard(() => _api.setGoals({
      'dailyTripTarget': dailyTripTarget,
      'weeklyTripTarget': weeklyTripTarget,
    }));
  }

  Future<Map<String, dynamic>> fetchPayoutMethod() {
    return guard(() => _api.fetchPayoutMethod());
  }
}

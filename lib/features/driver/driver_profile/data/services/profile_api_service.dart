import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../models/verification_model.dart';
import 'cloudinary_service.dart';

class ProfileApiService {
  final DioClient _client;

  ProfileApiService(this._client);

  Future<Map<String, dynamic>> fetchProfile() async {
    final res = await _client.dio.get(ApiEndpoints.driverProfile);
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<void> updateAvailability(bool isAvailable) async {
    await _client.dio.patch(
      ApiEndpoints.driverStatus,
      data: {'isOnline': isAvailable},
    );
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _client.dio.patch(ApiEndpoints.driverEditProfile, data: data);
  }

  Future<Map<String, dynamic>> uploadDocument({
    required VerificationDocumentType type,
    required String filePath,
    void Function(int, int)? onProgress,
  }) async {
    final isPdf = filePath.endsWith('.pdf');
    final resourceType = isPdf ? 'auto' : 'image';

    final cloudinaryUrl = await CloudinaryService.uploadFile(
      filePath: filePath,
      resourceType: resourceType,
      onProgress: onProgress,
    );

    // Backend's VALID_DOC_TYPES are camelCase (drivingLicense, carLicense, …).
    final res = await _client.dio.post(
      ApiEndpoints.driverDocumentUpload(type.backendKey),
      data: {'url': cloudinaryUrl, 'type': type.backendKey},
    );
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> uploadProfilePhoto({
    required String filePath,
    void Function(int, int)? onProgress,
  }) async {
    final cloudinaryUrl = await CloudinaryService.uploadImage(
      filePath: filePath,
      onProgress: onProgress,
    );

    final res = await _client.dio.post(
      ApiEndpoints.driverProfilePhoto,
      data: {'url': cloudinaryUrl},
    );
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateVehicle(Map<String, dynamic> vehicleData) async {
    final res = await _client.dio.patch(
      ApiEndpoints.driverVehicle,
      data: vehicleData,
    );
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> fetchGoals() async {
    final res = await _client.dio.get(ApiEndpoints.driverGoals);
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<void> setGoals(Map<String, dynamic> goals) async {
    await _client.dio.patch(ApiEndpoints.driverGoals, data: goals);
  }

  Future<Map<String, dynamic>> fetchPayoutMethod() async {
    final res = await _client.dio.get(ApiEndpoints.driverProfile);
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }
}

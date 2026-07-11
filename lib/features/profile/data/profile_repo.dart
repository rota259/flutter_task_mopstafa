import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/repository_base.dart';
import '../../auth/data/models/auth_model.dart';
import '../../driver/driver_profile/data/services/cloudinary_service.dart';

/// Rider profile updates — a single backend endpoint (`PATCH /api/users/me`)
/// covers name/email/phone/photo, unlike the driver side which splits photo
/// and text-field updates across two endpoints.
class ProfileRepo with RepositoryBase {
  final DioClient _client;

  ProfileRepo(this._client);

  Future<UserModel> updateMe({
    String? name,
    String? email,
    String? phone,
    String? profilePhoto,
  }) {
    return guard(() async {
      final res = await _client.dio.patch(
        ApiEndpoints.usersMe,
        data: {
          if (name != null) 'fullName': name,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (profilePhoto != null) 'profilePhoto': profilePhoto,
        },
      );
      final map = res.data is Map
          ? Map<String, dynamic>.from(res.data as Map)
          : <String, dynamic>{};
      final userMap = map.mapField(['data.user', 'user', 'data']) ?? map;
      return UserModel.fromJson(userMap);
    });
  }

  /// Uploads to Cloudinary (reusing the driver side's unsigned-upload
  /// service), then persists the resulting URL to the rider's profile.
  Future<UserModel> uploadProfilePhoto(String filePath) {
    return guard(() async {
      final url = await CloudinaryService.uploadImage(filePath: filePath);
      return updateMe(profilePhoto: url);
    });
  }
}

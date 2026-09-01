import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';
import '../../../../core/services/session_manager.dart';
import '../models/auth_model.dart';

part 'auth_repo_session.dart';

/// Real auth repository — every method makes an HTTP call via dio and persists
/// the JWT + user through [SessionManager]. No mocks.
class AuthRepo with RepositoryBase {
  final DioClient _client;
  final SessionManager _session;

  AuthRepo(this._client, this._session);

  Future<AuthSession> login({
    required String email,
    required String password,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      final session = AuthSession.fromJson(_asMap(res.data));
      await _persist(session);
      return session;
    });
  }

  /// Registers a rider and returns the new user's id. The backend does NOT log
  /// the user in here — it emails a 6-digit OTP and requires POST /verify-otp
  /// before login is permitted (login 403s while `isVerified` is false). The
  /// caller must proceed to the OTP screen with the returned userId.
  Future<String> registerRider({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.register,
        data: {
          // Backend validator requires `fullName` (not `name`).
          'fullName': name,
          'phone': phone,
          'email': email,
          'password': password,
          'role': 'rider',
        },
      );
      return _extractUserId(res.data);
    });
  }

  Future<String> registerDriver({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String licenseNumber,
    required VehicleInfo vehicleInfo,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.register,
        data: {
          'fullName': name,
          'phone': phone,
          'email': email,
          'password': password,
          'role': 'driver',
          'licenseNumber': licenseNumber,
          'vehicleInfo': vehicleInfo.toJson(),
        },
      );
      return _extractUserId(res.data);
    });
  }

  /// POST /api/auth/verify-otp — confirms the emailed code, which flips
  /// `isVerified` and returns access+refresh tokens plus a minimal user. We
  /// persist the token, then hydrate the full profile via [me] (verify-otp only
  /// echoes {_id, fullName, role}).
}


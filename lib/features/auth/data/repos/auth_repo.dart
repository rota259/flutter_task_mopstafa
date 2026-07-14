import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';
import '../../../../core/services/session_manager.dart';
import '../models/auth_model.dart';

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
  Future<AuthSession> verifyOtp({
    required String userId,
    required String otp,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.verifyOtp,
        data: {'userId': userId, 'otp': otp},
      );
      final session = AuthSession.fromJson(_asMap(res.data));
      await _persist(session);
      try {
        final full = await me();
        return AuthSession(token: session.token, user: full);
      } catch (_) {
        // Profile hydration is best-effort; the minimal user is enough to
        // route by role and never leaves the flow stuck.
        return session;
      }
    });
  }

  /// POST /api/auth/resend-otp — regenerates and re-emails the code.
  Future<void> resendOtp({required String userId}) {
    return guard(() async {
      await _client.dio.post(
        ApiEndpoints.resendOtp,
        data: {'userId': userId},
      );
    });
  }

  /// GET /api/auth/me — used on boot to restore the session.
  Future<UserModel> me() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.me);
      final map = _asMap(res.data);
      // user may be at root, under `user`, or under `data`.
      final userMap = map.mapField(['user', 'data.user', 'data']) ?? map;
      final user = UserModel.fromJson(userMap);
      await _session.saveUser(user.toJson());
      return user;
    });
  }

  Future<void> deleteAccount({required String password}) {
    return guard(() async {
      await _client.dio.delete(
        ApiEndpoints.deleteAccount,
        data: {'password': password},
      );
      await _session.clear();
    });
  }

  Future<void> logout() => _session.clear();

  // ── helpers ───────────────────────────────────────────────────────────────

  /// Pulls the new user's id out of the register response, tolerant to the
  /// wrapping shape ({data: {userId}} | {userId} | {user: {_id}}).
  String _extractUserId(dynamic data) {
    final map = _asMap(data);
    final id = map.str([
      'userId',
      'data.userId',
      'id',
      '_id',
      'data.id',
      'data._id',
      'user._id',
      'data.user._id',
    ]);
    if (id == null || id.isEmpty) {
      throw ApiError('Registration succeeded but no user id was returned.');
    }
    return id;
  }

  Future<void> _persist(AuthSession session) async {
    if (session.token.isNotEmpty) {
      await _session.saveToken(session.token);
    }
    await _session.saveUser(session.user.toJson());
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }
}

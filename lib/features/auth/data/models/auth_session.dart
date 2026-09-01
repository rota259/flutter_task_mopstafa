import '../../../../core/network/repository_base.dart';
import 'user_model.dart';

class AuthSession {
  final String token;
  final UserModel user;

  const AuthSession({required this.token, required this.user});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    // token: token | accessToken | jwt | data.token | data.accessToken
    final token = json.str([
      'token',
      'accessToken',
      'jwt',
      'access_token',
      'data.token',
      'data.accessToken',
    ]);

    // user object can be nested under user|data.user|data, or be the root.
    final userMap = json.mapField(['user', 'data.user', 'data']) ?? json;

    return AuthSession(
      token: token ?? '',
      user: UserModel.fromJson(userMap),
    );
  }
}

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the JWT and the cached current user in the platform secure store
/// (Keychain on iOS, EncryptedSharedPreferences on Android).
///
/// Registered as a singleton in the DI container so the dio interceptor, the
/// auth flow and the boot sequence all share one source of truth.

part 'session_manager_accounts.dart';
part 'session_manager_prefs.dart';
part 'session_manager_tracking.dart';

class SessionManager {
  static const _kToken = 'auth_token';
  static const _kUser = 'auth_user';
  static const _kRiderToken = 'rider_token';
  static const _kRiderUser = 'rider_user';
  static const _kWallet = 'driver_wallet';
  static const _kBank = 'driver_bank';
  static const _kOnlineTracking = 'driver_online_tracking';
  static const _kActiveAccount = 'active_account'; // 'driver' or 'rider'
  static const _kIsOnline = 'driver_is_online';
  static const _kDarkMode = 'dark_mode_enabled';
  static const _kLocale = 'app_locale'; // 'ar' | 'en'

  final FlutterSecureStorage _storage;

  SessionManager([FlutterSecureStorage? storage])
    : _storage = storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  /// In-memory cache so the dio interceptor can attach the token without an
  /// async disk read on every single request. Hydrated by [bootstrap].
  String? _cachedToken;

  /// In-memory id of the currently signed-in user. Used to namespace per-user
  /// local data (caches, emergency contacts) so a different account on the same
  /// device can never read stale data. Hydrated by [bootstrap], kept in sync by
  /// [saveUser]/[clear] and the account swaps.
  String? _cachedUserId;

  String? get cachedToken => _cachedToken;
  bool get isLoggedIn => _cachedToken != null && _cachedToken!.isNotEmpty;

  /// Current user id, or null when logged out. Callers use this to build
  /// per-user storage keys (see [LocalCache], [EmergencyContactsRepo]).
  String? get currentUserId => _cachedUserId;

  /// Call once at app start to warm the in-memory token + user-id caches.
  Future<void> bootstrap() async {
    _cachedToken = await _storage.read(key: _kToken);
    _cachedUserId = _extractUserId(await readUser());
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    await _storage.write(key: _kToken, value: token);
  }

  Future<String?> readToken() async {
    return _cachedToken ??= await _storage.read(key: _kToken);
  }

  Future<void> saveUser(Map<String, dynamic> userJson) async {
    _cachedUserId = _extractUserId(userJson);
    await _storage.write(key: _kUser, value: jsonEncode(userJson));
  }

  /// Pull the user id out of a stored user map, tolerant to id/_id/userId.
  String? _extractUserId(Map<String, dynamic>? user) {
    if (user == null) return null;
    final v = user['id'] ?? user['_id'] ?? user['userId'];
    final s = v?.toString();
    return (s == null || s.isEmpty) ? null : s;
  }

  Future<Map<String, dynamic>?> readUser() async {
    final raw = await _storage.read(key: _kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    _cachedToken = null;
    _cachedUserId = null;
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kUser);
    await _storage.delete(key: _kOnlineTracking);
    await _storage.delete(key: _kIsOnline);
  }
}

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the JWT and the cached current user in the platform secure store
/// (Keychain on iOS, EncryptedSharedPreferences on Android).
///
/// Registered as a singleton in the DI container so the dio interceptor, the
/// auth flow and the boot sequence all share one source of truth.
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

  // ── Dual-account switching ──────────────────────────────────────────

  Future<void> saveRiderSession(String token, Map<String, dynamic> user) async {
    await _storage.write(key: _kRiderToken, value: token);
    await _storage.write(key: _kRiderUser, value: jsonEncode(user));
  }

  Future<String?> readRiderToken() async {
    return _storage.read(key: _kRiderToken);
  }

  Future<Map<String, dynamic>?> readRiderUser() async {
    final raw = await _storage.read(key: _kRiderUser);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasRiderSession() async {
    final token = await _storage.read(key: _kRiderToken);
    return token != null && token.isNotEmpty;
  }

  Future<void> swapToRider() async {
    // Save current driver session
    final currentToken = _cachedToken;
    final currentUser = await readUser();
    if (currentToken != null) {
      await _storage.write(key: _kToken, value: currentToken);
    }
    if (currentUser != null) {
      await _storage.write(key: _kUser, value: jsonEncode(currentUser));
    }
    // Restore rider session
    final riderToken = await _storage.read(key: _kRiderToken);
    final riderUserRaw = await _storage.read(key: _kRiderUser);
    _cachedToken = riderToken;
    if (riderToken != null) {
      await _storage.write(key: _kToken, value: riderToken);
    }
    if (riderUserRaw != null) {
      await _storage.write(key: _kUser, value: riderUserRaw);
    }
    await _storage.write(key: _kActiveAccount, value: 'rider');
    _cachedUserId = _extractUserId(await readUser());
  }

  Future<void> swapToDriver() async {
    // Save current rider session
    final currentToken = _cachedToken;
    final currentUser = await readUser();
    if (currentToken != null) {
      await _storage.write(key: _kRiderToken, value: currentToken);
    }
    if (currentUser != null) {
      await _storage.write(key: _kRiderUser, value: jsonEncode(currentUser));
    }
    // Restore driver session (the primary one)
    final driverToken = await _storage.read(key: _kToken);
    final driverUserRaw = await _storage.read(key: _kUser);
    _cachedToken = driverToken;
    if (driverToken != null) {
      await _storage.write(key: _kToken, value: driverToken);
    }
    if (driverUserRaw != null) {
      await _storage.write(key: _kUser, value: driverUserRaw);
    }
    await _storage.write(key: _kActiveAccount, value: 'driver');
    _cachedUserId = _extractUserId(await readUser());
  }

  String? get activeAccount => _cachedToken; // token presence = logged in

  // ── Online state persistence ────────────────────────────────────────

  Future<void> saveOnlineState(bool isOnline) async {
    await _storage.write(key: _kIsOnline, value: isOnline ? 'true' : 'false');
  }

  Future<bool> readOnlineState() async {
    final raw = await _storage.read(key: _kIsOnline);
    return raw == 'true';
  }

  // ── Dark mode preference (device-local, no backend field exists) ─────
  Future<void> saveDarkMode(bool isDark) async {
    await _storage.write(key: _kDarkMode, value: isDark ? 'true' : 'false');
  }

  Future<bool> readDarkMode() async {
    final raw = await _storage.read(key: _kDarkMode);
    return raw == 'true';
  }

  // ── Language preference (device-local) ──────────────────────────────
  Future<void> saveLocale(String languageCode) async {
    await _storage.write(key: _kLocale, value: languageCode);
  }

  /// Persisted language code ('ar' | 'en'), or null if never set.
  Future<String?> readLocale() async {
    return _storage.read(key: _kLocale);
  }

  // ── Wallet / Bank (persisted locally until backend supports it) ──────
  Future<void> saveWallet(String walletNumber) async {
    await _storage.write(key: _kWallet, value: walletNumber);
  }

  Future<String?> readWallet() async {
    return _storage.read(key: _kWallet);
  }

  Future<void> saveBank(Map<String, String> bank) async {
    await _storage.write(key: _kBank, value: jsonEncode(bank));
  }

  Future<Map<String, String>?> readBank() async {
    final raw = await _storage.read(key: _kBank);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, String>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  // ── Driver online-time tracking (daily accumulation) ──────────────────
  //
  // Stored as: { "date": "yyyy-MM-dd", "todaySeconds": int,
  //              "history": { "yyyy-MM-dd": int, ... } }
  // Today's total accumulates across multiple online sessions on the same day
  // and resets to 0 when the calendar day changes (the finished day is moved
  // into `history` so the History screen can show a weekly total).

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<Map<String, dynamic>> _readOnlineTracking() async {
    final raw = await _storage.read(key: _kOnlineTracking);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> _writeOnlineTracking(Map<String, dynamic> m) async {
    await _storage.write(key: _kOnlineTracking, value: jsonEncode(m));
  }

  int _asInt(dynamic v) => v is num ? v.toInt() : (int.tryParse('$v') ?? 0);

  /// Roll the stored blob to today's date if the day changed, archiving the
  /// finished day into `history`. Returns the (possibly reset) blob; caller
  /// persists it.
  Map<String, dynamic> _rollover(Map<String, dynamic> m) {
    final today = _dayKey(DateTime.now());
    final storedDate = m['date'];
    if (storedDate == today) return m;

    final history = <String, dynamic>{
      if (m['history'] is Map) ...Map<String, dynamic>.from(m['history']),
    };
    final prevSecs = _asInt(m['todaySeconds']);
    if (storedDate is String && prevSecs > 0) {
      history[storedDate] = _asInt(history[storedDate]) + prevSecs;
    }
    // Keep history bounded (last ~60 days).
    if (history.length > 60) {
      final keys = history.keys.toList()..sort();
      for (final k in keys.take(history.length - 60)) {
        history.remove(k);
      }
    }
    return {'date': today, 'todaySeconds': 0, 'history': history};
  }

  /// Ensure the day is current and return today's accumulated online seconds.
  Future<int> onlineSecondsToday() async {
    final m = _rollover(await _readOnlineTracking());
    await _writeOnlineTracking(m);
    return _asInt(m['todaySeconds']);
  }

  /// Add [seconds] to today's accumulated total (rolling over first if needed).
  /// Returns the new today total.
  Future<int> addOnlineSeconds(int seconds) async {
    if (seconds <= 0) return onlineSecondsToday();
    final m = _rollover(await _readOnlineTracking());
    m['todaySeconds'] = _asInt(m['todaySeconds']) + seconds;
    await _writeOnlineTracking(m);
    return _asInt(m['todaySeconds']);
  }

  /// Total online seconds over the last 7 calendar days (history + today).
  Future<int> onlineSecondsThisWeek() async {
    final m = _rollover(await _readOnlineTracking());
    await _writeOnlineTracking(m);
    var total = _asInt(m['todaySeconds']);
    final history = m['history'];
    if (history is Map) {
      final now = DateTime.now();
      for (final entry in history.entries) {
        final day = DateTime.tryParse('${entry.key}');
        if (day == null) continue;
        if (now.difference(day).inDays < 7) {
          total += _asInt(entry.value);
        }
      }
    }
    return total;
  }

  /// Wipe the active session — called on logout, account deletion and 401.
  ///
  /// NOTE: this deletes the session (token + cached user) but deliberately does
  /// NOT delete per-user namespaced data (saved-locations/trip-history caches,
  /// emergency contacts). Those stay keyed by user id so the account keeps its
  /// data if it signs back in later, while a *different* account never reads it
  /// (its keys carry a different user id).
  Future<void> clear() async {
    _cachedToken = null;
    _cachedUserId = null;
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kUser);
    await _storage.delete(key: _kOnlineTracking);
    await _storage.delete(key: _kIsOnline);
  }
}

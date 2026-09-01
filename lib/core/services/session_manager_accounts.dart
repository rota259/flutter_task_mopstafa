part of 'session_manager.dart';

/// Dual-account (rider ⇄ driver) session storage and switching.
extension SessionAccounts on SessionManager {
  Future<void> saveRiderSession(String token, Map<String, dynamic> user) async {
    await _storage.write(key: SessionManager._kRiderToken, value: token);
    await _storage.write(key: SessionManager._kRiderUser, value: jsonEncode(user));
  }

  Future<String?> readRiderToken() async {
    return _storage.read(key: SessionManager._kRiderToken);
  }

  Future<Map<String, dynamic>?> readRiderUser() async {
    final raw = await _storage.read(key: SessionManager._kRiderUser);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasRiderSession() async {
    final token = await _storage.read(key: SessionManager._kRiderToken);
    return token != null && token.isNotEmpty;
  }

  Future<void> swapToRider() async {
    // Save current driver session
    final currentToken = _cachedToken;
    final currentUser = await readUser();
    if (currentToken != null) {
      await _storage.write(key: SessionManager._kToken, value: currentToken);
    }
    if (currentUser != null) {
      await _storage.write(key: SessionManager._kUser, value: jsonEncode(currentUser));
    }
    // Restore rider session
    final riderToken = await _storage.read(key: SessionManager._kRiderToken);
    final riderUserRaw = await _storage.read(key: SessionManager._kRiderUser);
    _cachedToken = riderToken;
    if (riderToken != null) {
      await _storage.write(key: SessionManager._kToken, value: riderToken);
    }
    if (riderUserRaw != null) {
      await _storage.write(key: SessionManager._kUser, value: riderUserRaw);
    }
    await _storage.write(key: SessionManager._kActiveAccount, value: 'rider');
    _cachedUserId = _extractUserId(await readUser());
  }

  Future<void> swapToDriver() async {
    // Save current rider session
    final currentToken = _cachedToken;
    final currentUser = await readUser();
    if (currentToken != null) {
      await _storage.write(key: SessionManager._kRiderToken, value: currentToken);
    }
    if (currentUser != null) {
      await _storage.write(key: SessionManager._kRiderUser, value: jsonEncode(currentUser));
    }
    // Restore driver session (the primary one)
    final driverToken = await _storage.read(key: SessionManager._kToken);
    final driverUserRaw = await _storage.read(key: SessionManager._kUser);
    _cachedToken = driverToken;
    if (driverToken != null) {
      await _storage.write(key: SessionManager._kToken, value: driverToken);
    }
    if (driverUserRaw != null) {
      await _storage.write(key: SessionManager._kUser, value: driverUserRaw);
    }
    await _storage.write(key: SessionManager._kActiveAccount, value: 'driver');
    _cachedUserId = _extractUserId(await readUser());
  }
}

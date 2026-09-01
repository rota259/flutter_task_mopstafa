part of 'session_manager.dart';

/// Local preferences (online state, theme, locale, wallet/bank) and the
/// driver online-time tracking store.
extension SessionPreferences on SessionManager {
  Future<void> saveOnlineState(bool isOnline) async {
    await _storage.write(key: SessionManager._kIsOnline, value: isOnline ? 'true' : 'false');
  }

  Future<bool> readOnlineState() async {
    final raw = await _storage.read(key: SessionManager._kIsOnline);
    return raw == 'true';
  }

  // ── Dark mode preference (device-local, no backend field exists) ─────
  Future<void> saveDarkMode(bool isDark) async {
    await _storage.write(key: SessionManager._kDarkMode, value: isDark ? 'true' : 'false');
  }

  Future<bool> readDarkMode() async {
    final raw = await _storage.read(key: SessionManager._kDarkMode);
    return raw == 'true';
  }

  // ── Language preference (device-local) ──────────────────────────────
  Future<void> saveLocale(String languageCode) async {
    await _storage.write(key: SessionManager._kLocale, value: languageCode);
  }

  /// Persisted language code ('ar' | 'en'), or null if never set.
  Future<String?> readLocale() async {
    return _storage.read(key: SessionManager._kLocale);
  }

  // ── Wallet / Bank (persisted locally until backend supports it) ──────
  Future<void> saveWallet(String walletNumber) async {
    await _storage.write(key: SessionManager._kWallet, value: walletNumber);
  }

  Future<String?> readWallet() async {
    return _storage.read(key: SessionManager._kWallet);
  }

  Future<void> saveBank(Map<String, String> bank) async {
    await _storage.write(key: SessionManager._kBank, value: jsonEncode(bank));
  }

  Future<Map<String, String>?> readBank() async {
    final raw = await _storage.read(key: SessionManager._kBank);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, String>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }
}

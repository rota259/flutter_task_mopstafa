part of 'session_manager.dart';

/// Driver online-time tracking: daily accumulation with a 7-day history.
extension SessionOnlineTracking on SessionManager {
  // ── Driver online-time tracking (daily accumulation) ──────────────────
  //
  // Stored as: { "date": "yyyy-MM-dd", "todaySeconds": int,
  //              "history": { "yyyy-MM-dd": int, ... } }
  // Today's total accumulates across multiple online sessions on the same day
  // and resets to 0 when the calendar day changes (the finished day is moved
  // into `history` so the History screen can show a weekly total).


  Future<Map<String, dynamic>> _readOnlineTracking() async {
    final raw = await _storage.read(key: SessionManager._kOnlineTracking);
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
    await _storage.write(key: SessionManager._kOnlineTracking, value: jsonEncode(m));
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
}

/// Storage key for a given calendar day's online-time bucket (yyyy-MM-dd).
String _dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

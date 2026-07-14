import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'session_manager.dart';

/// Lightweight local cache for stale-while-revalidate on read-mostly screens
/// (profile, saved locations, trip history).
///
/// Backed by [SharedPreferences] — the app's existing on-device KV store — so
/// no extra database dependency is introduced. Each entry is stored as a small
/// JSON envelope `{ "ts": <epochMs>, "data": <payload> }` so callers can read
/// the last-known value instantly, then refresh from the network in the
/// background and overwrite the cache.
///
/// Every key is namespaced by the current user id, so a different account on
/// the same device never reads another account's cached data. When logged out
/// the namespace falls back to "anon" (no per-user data is written then).
class LocalCache {
  static const _prefix = 'cache:';

  final SharedPreferences _prefs;
  final SessionManager _session;
  LocalCache(this._prefs, this._session);

  String _key(String key) => '$_prefix${_session.currentUserId ?? 'anon'}:$key';

  /// Persist [data] (any JSON-encodable value: Map, List, primitives).
  Future<void> write(String key, Object? data) async {
    final envelope = jsonEncode({
      'ts': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    });
    await _prefs.setString(_key(key), envelope);
  }

  /// Read a cached list of maps (e.g. trip history, saved locations). Returns
  /// an empty list when nothing is cached or the payload isn't a list.
  List<Map<String, dynamic>> readList(String key) {
    final payload = _payload(key);
    if (payload is List) {
      return payload
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  /// Read a cached map (e.g. a profile object), or null when absent.
  Map<String, dynamic>? readMap(String key) {
    final payload = _payload(key);
    return payload is Map ? Map<String, dynamic>.from(payload) : null;
  }

  Future<void> remove(String key) => _prefs.remove(_key(key));

  dynamic _payload(String key) {
    final raw = _prefs.getString(_key(key));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded['data'] : null;
    } catch (_) {
      return null;
    }
  }
}

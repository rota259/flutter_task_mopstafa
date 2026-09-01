import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as ws_status;

import '../network/api_endpoints.dart';
import 'session_manager.dart';

/// The app's single client for the backend's `/ws` real-time channel.
///
/// The backend (raw `ws`) authenticates via a `token` query param, pushes
/// per-user events with `sendToUser` (so chat messages arrive without an
/// explicit subscribe), and relays per-trip events (typing, driver location)
/// to sockets that have sent a `join_trip`. This service:
///  - connects lazily and reconnects with backoff,
///  - exposes a broadcast [stream] of decoded JSON maps,
///  - lets callers [joinTrip] and send [typing] pings.
///
/// It holds NO chat state — the [ChatCubit] filters/uses the stream. One
/// shared connection serves every feature that needs live events.
class TripSocketService {
  final SessionManager _session;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  bool _disposed = false;
  bool _connecting = false;
  int _retry = 0;
  Timer? _reconnectTimer;
  // Trips we've joined, so they can be re-joined after a reconnect.
  final Set<String> _joinedTrips = {};

  TripSocketService(this._session);

  /// Decoded server → client messages. Each event is a `{ type, ... }` map.
  Stream<Map<String, dynamic>> get stream => _controller.stream;

  bool get isConnected => _channel != null;

  Uri _wsUri(String token) {
    final base = Uri.parse(ApiEndpoints.baseUrl);
    final scheme = base.scheme == 'https' ? 'wss' : 'ws';
    return Uri(
      scheme: scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/ws',
      queryParameters: {'token': token},
    );
  }

  /// Opens the connection if not already open. Safe to call repeatedly.
  void connect() {
    if (_disposed || _connecting || _channel != null) return;
    final token = _session.cachedToken;
    if (token == null || token.isEmpty) return; // not authed yet
    _connecting = true;

    try {
      final channel = WebSocketChannel.connect(_wsUri(token));
      _channel = channel;
      _sub = channel.stream.listen(
        _onData,
        onError: (Object e, StackTrace _) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
      _retry = 0;
      // Re-announce any trips we were in before a drop.
      for (final tripId in _joinedTrips) {
        _send({'type': 'join_trip', 'tripId': tripId});
      }
    } catch (_) {
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  void _onData(dynamic raw) {
    if (raw is! String) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _controller.add(decoded);
      }
    } catch (_) {
      // Ignore malformed frames — never crash the stream.
    }
  }

  void _scheduleReconnect() {
    _teardownChannel();
    if (_disposed) return;
    _reconnectTimer?.cancel();
    // Exponential backoff capped at 30s.
    final delaySec = (1 << (_retry.clamp(0, 5))).clamp(1, 30);
    _retry++;
    _reconnectTimer = Timer(Duration(seconds: delaySec), connect);
  }

  void _teardownChannel() {
    _sub?.cancel();
    _sub = null;
    try {
      _channel?.sink.close(ws_status.goingAway);
    } catch (_) {}
    _channel = null;
  }

  /// Register interest in a trip so the server relays its per-trip events
  /// (typing, status) to this socket. Idempotent.
  void joinTrip(String tripId) {
    _joinedTrips.add(tripId);
    connect();
    _send({'type': 'join_trip', 'tripId': tripId});
  }

  void leaveTrip(String tripId) => _joinedTrips.remove(tripId);

  /// Presence: tell the other party we're typing (or stopped).
  void sendTyping(String tripId, {required bool isTyping}) {
    _send({'type': 'chat_typing', 'tripId': tripId, 'isTyping': isTyping});
  }

  void _send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null) {
      connect();
      return;
    }
    try {
      channel.sink.add(jsonEncode(payload));
    } catch (e) {
      if (kDebugMode) debugPrint('[TripSocket] send failed: $e');
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _reconnectTimer?.cancel();
    _teardownChannel();
    await _controller.close();
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../services/session_manager.dart';
import 'api_endpoints.dart';

/// Configured dio for the Za2zo2a backend.
///
/// Responsibilities:
///  - inject `Authorization: Bearer <token>` on every backend request
///    (scoped to our host so the JWT is never sent to third parties such as
///    OpenStreetMap/OSRM, which are called with absolute URLs);
///  - on 401, clear the session and hand off to [onUnauthorized] so the app
///    can route to login;
///  - retry transient network/timeout failures with exponential backoff.
///
/// IMPORTANT: retries are performed with a SEPARATE interceptor-free dio
/// ([_retryDio]). Re-entering the main dio from inside its own `onError`
/// handler deadlocks (the request can never complete, hanging the UI forever).
class DioClient {
  /// Wired by `main()` to clear UI state and route to /login on 401.
  static FutureOr<void> Function()? onUnauthorized;

  static const int _maxRetries = 2;

  // All three timeouts MUST be set; otherwise an unreachable host hangs forever.
  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _sendTimeout = Duration(seconds: 15);
  static const Duration _receiveTimeout = Duration(seconds: 20);

  final SessionManager _session;
  late final Dio _dio;

  /// Interceptor-free dio used only to re-issue a request during retry.
  late final Dio _retryDio;

  Dio get dio => _dio;

  DioClient(this._session, {Dio? dio}) {
    final baseOptions = BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: _connectTimeout,
      sendTimeout: _sendTimeout,
      receiveTimeout: _receiveTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = dio ?? Dio(baseOptions);
    _retryDio = Dio(baseOptions);

    if (kDebugMode) {
      debugPrint('[DioClient] Resolved BASE_URL: ${ApiEndpoints.baseUrl}');
    }

    // NOTE: plain InterceptorsWrapper (NOT QueuedInterceptorsWrapper). We do not
    // need request serialization, and queuing makes the retry path deadlock.
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );

    // Diagnostic logging (debug builds only) — errors ONLY, so the 4s driver
    // polling doesn't flood the console. Flip the flags on if you need to
    // inspect a specific request/response again.
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
          logPrint: (o) => debugPrint('[Dio] $o'),
        ),
      );
    }
  }

  bool _isBackendRequest(RequestOptions options) {
    // Absolute external URLs (OSRM, Nominatim) must never receive our token.
    final uri = options.uri;
    final base = Uri.parse(ApiEndpoints.baseUrl);
    return uri.host == base.host || !uri.hasScheme;
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isBackendRequest(options)) {
      final token = await _session.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException e,
    ErrorInterceptorHandler handler,
  ) async {
    // 401 → session is no longer valid: wipe it and bounce to login.
    if (e.response?.statusCode == 401) {
      await _session.clear();
      try {
        await onUnauthorized?.call();
      } catch (err) {
        if (kDebugMode) debugPrint('onUnauthorized handler failed: $err');
      }
      return handler.next(e);
    }

    // Retry transient connectivity/timeout failures with backoff, using the
    // interceptor-free dio so we never re-enter (and deadlock) this handler.
    if (_shouldRetry(e)) {
      final attempt = (e.requestOptions.extra['retry_attempt'] as int?) ?? 0;
      if (attempt < _maxRetries) {
        final delay = Duration(milliseconds: 400 * (1 << attempt)); // 400, 800
        await Future.delayed(delay);
        for (var next = attempt + 1; next <= _maxRetries; next++) {
          e.requestOptions.extra['retry_attempt'] = next;
          try {
            final response = await _retryDio.fetch(e.requestOptions);
            return handler.resolve(response);
          } on DioException catch (retryErr) {
            if (next >= _maxRetries || !_shouldRetry(retryErr)) {
              return handler.next(retryErr);
            }
            await Future.delayed(Duration(milliseconds: 400 * (1 << next)));
          }
        }
      }
    }

    handler.next(e);
  }

  bool _shouldRetry(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.unknown:
        return e.response == null; // socket-level failure, no HTTP response
      default:
        return false;
    }
  }
}

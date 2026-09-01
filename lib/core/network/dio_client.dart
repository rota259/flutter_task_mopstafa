import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../services/session_manager.dart';
import 'api_endpoints.dart';

part 'dio_interceptors.dart';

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
}


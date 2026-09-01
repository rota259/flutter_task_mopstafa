part of 'dio_client.dart';

/// Auth-header injection, 401 handling and transient-failure retry logic
/// for the main Dio interceptor.
extension DioInterceptors on DioClient {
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
        await DioClient.onUnauthorized?.call();
      } catch (err) {
        if (kDebugMode) debugPrint('onUnauthorized handler failed: $err');
      }
      return handler.next(e);
    }

    // Retry transient connectivity/timeout failures with backoff, using the
    // interceptor-free dio so we never re-enter (and deadlock) this handler.
    if (_shouldRetry(e)) {
      final attempt = (e.requestOptions.extra['retry_attempt'] as int?) ?? 0;
      if (attempt < DioClient._maxRetries) {
        final delay = Duration(milliseconds: 400 * (1 << attempt)); // 400, 800
        await Future.delayed(delay);
        for (var next = attempt + 1; next <= DioClient._maxRetries; next++) {
          e.requestOptions.extra['retry_attempt'] = next;
          try {
            final response = await _retryDio.fetch(e.requestOptions);
            return handler.resolve(response);
          } on DioException catch (retryErr) {
            if (next >= DioClient._maxRetries || !_shouldRetry(retryErr)) {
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

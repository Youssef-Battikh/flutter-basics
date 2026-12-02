import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Logs every request, response and error of the API client in the console
/// (the `flutter run` output / Logcat):
///
///   [API] --> GET http://10.0.2.2:8080/dashboard
///   [API] <-- 200 GET http://10.0.2.2:8080/dashboard (38 ms)
///   [API] <-- ERROR GET http://10.0.2.2:8080/dashboard (12 ms): Server unreachable
///
/// It only logs: every call is passed on unchanged with `handler.next`.
class LoggingInterceptor extends Interceptor {
  /// Key of the start time stored in the request, to compute the duration.
  static const String _startKey = 'log_started_at';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    _log('--> ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final request = response.requestOptions;
    _log(
      '<-- ${response.statusCode} ${request.method} ${request.uri} '
      '(${_elapsedMs(request)} ms)',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final request = err.requestOptions;
    // For an HTTP error, the body sent by the server says why.
    final body = err.response?.data;
    _log(
      '<-- ERROR ${request.method} ${request.uri} '
      '(${_elapsedMs(request)} ms): ${describeDioError(err)}'
      '${body == null ? '' : ' $body'}',
    );
    handler.next(err);
  }

  int _elapsedMs(RequestOptions request) {
    final start = request.extra[_startKey];
    if (start is! DateTime) return 0;
    return DateTime.now().difference(start).inMilliseconds;
  }

  void _log(String message) => debugPrint('[API] $message');
}

/// Short, readable reason of a failed request. Also shown in the app.
String describeDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
      return 'Connection timed out';
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return 'The server took too long to answer';
    case DioExceptionType.badResponse:
      return 'Server error (HTTP ${error.response?.statusCode})';
    case DioExceptionType.connectionError:
      return 'Server unreachable';
    case DioExceptionType.cancel:
      return 'Request cancelled';
    case DioExceptionType.badCertificate:
      return 'Bad certificate';
    // `unknown`, and any type a future Dio version adds, so an update of the
    // package cannot break the build again.
    default:
      return 'Network error';
  }
}
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logging_interceptor.dart';

/// Where the mock API runs (`server/mock_server.dart`).
///
/// 10.0.2.2 is the computer as seen from the Android emulator. On a real
/// phone, use the computer's address on the Wi-Fi:
///
///     flutter run --dart-define=API_URL=http://192.168.1.20:8080
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  /// After this long without an answer, the request fails and the app shows
  /// its local data.
  static const Duration timeout = Duration(seconds: 3);
}

/// One Dio client for the whole app, with the logging interceptor.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.timeout,
      receiveTimeout: ApiConfig.timeout,
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.add(LoggingInterceptor());
  ref.onDispose(dio.close);
  return dio;
});

final dashboardApiProvider = Provider<DashboardApi>(
  (ref) => DashboardApi(ref.watch(dioProvider)),
);

/// The REST endpoints used by the app.
class DashboardApi {
  const DashboardApi(this._dio);

  final Dio _dio;

  /// `GET /dashboard`: servers, alerts, fleet samples and per-server history.
  ///
  /// Returns the raw JSON, so the provider can both read it and save it as is
  /// in the local cache. Throws a [DioException] when the request fails.
  Future<Map<String, dynamic>> fetchDashboard() async {
    final response = await _dio.get<Map<String, dynamic>>('/dashboard');
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response from /dashboard');
    }
    return data;
  }
}
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import 'logging_interceptor.dart';

/// Open-Meteo: a public weather API, free for non-commercial use, without key
/// or token. It has its own Dio client because the address and the timeout
/// differ from the dashboard API.
final weatherApiProvider = Provider<WeatherApi>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.open-meteo.com',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
  dio.interceptors.add(LoggingInterceptor());
  ref.onDispose(dio.close);
  return WeatherApi(dio);
});

class WeatherApi {
  const WeatherApi(this._dio);

  final Dio _dio;

  /// `GET /v1/forecast`, current values only.
  Future<Weather> fetchCurrent(City city) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/forecast',
      queryParameters: {
        'latitude': city.latitude,
        'longitude': city.longitude,
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,'
            'weather_code,wind_speed_10m',
      },
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty weather response');
    return Weather.fromJson(data);
  }
}
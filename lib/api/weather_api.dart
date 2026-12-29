import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import 'logging_interceptor.dart';

/// The place the weather is shown for. Change these three values to move it.
class WeatherPlace {
  static const String name = 'Berlin';
  static const double latitude = 52.52;
  static const double longitude = 13.41;
}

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
  Future<Weather> fetchCurrent() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/forecast',
      queryParameters: {
        'latitude': WeatherPlace.latitude,
        'longitude': WeatherPlace.longitude,
        'current': 'temperature_2m,weather_code,wind_speed_10m',
      },
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty weather response');
    return Weather.fromJson(data);
  }
}
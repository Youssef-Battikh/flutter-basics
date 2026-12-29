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

  /// Cities of the world matching [query] (Open-Meteo's geocoding service).
  Future<List<City>> searchCities(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://geocoding-api.open-meteo.com/v1/search',
      queryParameters: {'name': query, 'count': 30, 'language': 'en'},
    );
    return citiesFromSearch(response.data);
  }
}

/// Keeps the populated places (feature codes `PPL...`), not mountains or
/// airports. The answer has no `results` at all when nothing matches.
List<City> citiesFromSearch(Map<String, dynamic>? json) {
  final results = json?['results'] as List<dynamic>? ?? const [];
  return [
    for (final result in results.cast<Map<String, dynamic>>())
      if ((result['feature_code'] as String? ?? '').startsWith('PPL'))
        City.fromJson(result),
  ];
}
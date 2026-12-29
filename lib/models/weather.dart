/// The current weather, as sent by Open-Meteo.
class Weather {
  const Weather({
    required this.temperature,
    required this.code,
    required this.windSpeed,
  });

  /// `{"current": {"temperature_2m": 3.4, "weather_code": 61,
  ///   "wind_speed_10m": 12.0}}`
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
    );
  }

  /// In degrees Celsius.
  final double temperature;

  /// WMO weather code.
  final int code;

  /// In km/h.
  final double windSpeed;

  String get description => switch (code) {
    0 => 'Clear',
    1 || 2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    >= 51 && <= 57 => 'Drizzle',
    >= 61 && <= 67 => 'Rain',
    >= 71 && <= 77 => 'Snow',
    >= 80 && <= 82 => 'Rain showers',
    85 || 86 => 'Snow showers',
    >= 95 && <= 99 => 'Thunderstorm',
    _ => 'Unknown',
  };
}
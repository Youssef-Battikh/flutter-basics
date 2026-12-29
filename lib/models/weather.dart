/// The current weather, as sent by Open-Meteo.
class Weather {
  const Weather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.code,
    required this.windSpeed,
  });

  /// `{"current": {"temperature_2m": 18.4, "apparent_temperature": 17.1,
  ///   "relative_humidity_2m": 63, "weather_code": 61,
  ///   "wind_speed_10m": 12.0}}`
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    double number(String key) => (current[key] as num).toDouble();

    return Weather(
      temperature: number('temperature_2m'),
      feelsLike: number('apparent_temperature'),
      humidity: number('relative_humidity_2m').round(),
      code: number('weather_code').round(),
      windSpeed: number('wind_speed_10m'),
    );
  }

  /// In degrees Celsius.
  final double temperature;
  final double feelsLike;

  /// In percent.
  final int humidity;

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
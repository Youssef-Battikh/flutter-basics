/// A place the weather can be shown for.
class City {
  const City(this.country, this.name, this.latitude, this.longitude);

  final String country;
  final String name;
  final double latitude;
  final double longitude;
}

/// The cities offered in the picker, grouped by country when shown. To add
/// one, add a line with its coordinates.
const List<City> cities = [
  City('Tunisia', 'Ksar Hellal', 35.6477, 10.8905),
  City('Tunisia', 'Kairouan', 35.6781, 10.0963),
  City('Tunisia', 'Tunis', 36.8065, 10.1815),
  City('Tunisia', 'Sousse', 35.8256, 10.6360),
  City('Tunisia', 'Monastir', 35.7780, 10.8262),
  City('Tunisia', 'Sfax', 34.7406, 10.7603),
  City('Tunisia', 'Bizerte', 37.2744, 9.8739),
  City('Tunisia', 'Gabes', 33.8815, 10.0982),
  City('France', 'Paris', 48.8566, 2.3522),
  City('France', 'Lyon', 45.7640, 4.8357),
  City('France', 'Marseille', 43.2965, 5.3698),
  City('Germany', 'Berlin', 52.5200, 13.4050),
  City('Germany', 'Munich', 48.1351, 11.5820),
  City('Germany', 'Hamburg', 53.5511, 9.9937),
  City('Italy', 'Rome', 41.9028, 12.4964),
  City('Italy', 'Milan', 45.4642, 9.1900),
  City('United Kingdom', 'London', 51.5074, -0.1278),
  City('United Kingdom', 'Manchester', 53.4808, -2.2426),
  City('United States', 'New York', 40.7128, -74.0060),
  City('United States', 'Los Angeles', 34.0522, -118.2437),
];
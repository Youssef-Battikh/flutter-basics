/// A place the weather can be shown for.
class City {
  const City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.region = '',
  });

  /// One result of the city search, or the saved choice.
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      country: json['country'] as String? ?? '',
      region: json['admin1'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, Object> toJson() => {
    'name': name,
    'country': country,
    'admin1': region,
    'latitude': latitude,
    'longitude': longitude,
  };

  final String name;
  final String country;

  /// Governorate, state, etc. Tells apart cities that share a name.
  final String region;

  final double latitude;
  final double longitude;

  /// Two entries at the same coordinates are the same place.
  @override
  bool operator ==(Object other) =>
      other is City &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Shown in the picker without searching. The first one is the default.
const List<City> primaryCities = [
  City(
    name: 'Ksar Hellal',
    country: 'Tunisia',
    region: 'Monastir',
    latitude: 35.64773,
    longitude: 10.89046,
  ),
  City(
    name: 'Kairouan',
    country: 'Tunisia',
    region: 'Kairouan',
    latitude: 35.6781,
    longitude: 10.09633,
  ),
];
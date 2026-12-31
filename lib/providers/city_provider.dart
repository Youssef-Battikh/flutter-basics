import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import 'settings_provider.dart';

/// The city chosen for the weather, saved on the device as JSON.
final cityProvider = NotifierProvider<CityNotifier, City>(CityNotifier.new);

class CityNotifier extends Notifier<City> {
  static const String _key = 'city';

  @override
  City build() {
    final saved = ref.read(settingsProvider).getString(_key);
    if (saved == null) return primaryCities.first;
    try {
      return City.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      return primaryCities.first;
    }
  }

  void select(City city) {
    state = city;
    ref.read(settingsProvider).setString(_key, jsonEncode(city.toJson()));
  }
}
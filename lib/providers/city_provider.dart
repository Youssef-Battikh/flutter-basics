import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/city.dart';

/// The city chosen for the weather, saved on the device as JSON. It uses the
/// `settings` box, already opened in `main()` for the theme.
final cityProvider = NotifierProvider<CityNotifier, City>(CityNotifier.new);

class CityNotifier extends Notifier<City> {
  static const String _key = 'city';

  Box<String> get _box => Hive.box<String>('settings');

  @override
  City build() {
    final saved = _box.get(_key);
    if (saved == null) return primaryCities.first;
    try {
      return City.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Saved in an older format.
      return primaryCities.first;
    }
  }

  void select(City city) {
    state = city;
    _box.put(_key, jsonEncode(city.toJson()));
  }
}
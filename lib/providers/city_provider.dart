import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/city.dart';

/// The city chosen for the weather, saved on the device. It uses the
/// `settings` box, already opened in `main()` for the theme.
final cityProvider = NotifierProvider<CityNotifier, City>(CityNotifier.new);

class CityNotifier extends Notifier<City> {
  static const String _key = 'city';

  Box<String> get _box => Hive.box<String>('settings');

  static String _id(City city) => '${city.country}|${city.name}';

  @override
  City build() {
    final saved = _box.get(_key);
    return cities.firstWhere(
      (city) => _id(city) == saved,
      orElse: () => cities.first,
    );
  }

  void select(City city) {
    state = city;
    _box.put(_key, _id(city));
  }
}
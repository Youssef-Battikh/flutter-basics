import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/weather_api.dart';
import '../models/city.dart';
import '../models/weather.dart';

/// The current weather of one city, asked again every 10 minutes. One entry
/// per city, so a city never shows another city's values while loading.
final weatherProvider = FutureProvider.autoDispose.family<Weather, City>(
  (ref, city) {
    final timer = Timer(const Duration(minutes: 10), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
    return ref.watch(weatherApiProvider).fetchCurrent(city);
  },
  // No automatic retry: the card offers a button to try again.
  retry: (retryCount, error) => null,
);
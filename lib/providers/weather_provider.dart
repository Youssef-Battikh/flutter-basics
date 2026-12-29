import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/weather_api.dart';
import '../models/weather.dart';

/// The current weather, asked again every 10 minutes. After a failed refresh
/// the last value stays available.
final weatherProvider = FutureProvider.autoDispose<Weather>(
  (ref) {
    final timer = Timer(const Duration(minutes: 10), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
    return ref.watch(weatherApiProvider).fetchCurrent();
  },
  // No automatic retry: the bar offers a tap to try again.
  retry: (retryCount, error) => null,
);
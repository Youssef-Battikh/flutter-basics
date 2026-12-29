import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/weather_api.dart';
import '../models/city.dart';

/// The cities matching a search text.
final citySearchProvider = FutureProvider.autoDispose
    .family<List<City>, String>(
      (ref, query) => ref.watch(weatherApiProvider).searchCities(query),
      retry: (retryCount, error) => null,
    );
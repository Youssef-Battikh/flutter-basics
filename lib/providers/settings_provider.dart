import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small user choices (theme, city), kept with shared_preferences. Nothing
/// secret goes here: keys belong in flutter_secure_storage.
///
/// The value is provided in `main()`, once the preferences are loaded.
final settingsProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError('Provided in main()'),
);

Future<SharedPreferencesWithCache> openSettings() {
  return SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {'themeMode', 'city'},
    ),
  );
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Light or dark, saved on the device with Hive. Dark until the user changes it.
final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<ThemeMode> {
  static const String _boxName = 'settings';
  static const String _key = 'themeMode';

  /// Call once in `main()`, after Hive was initialised.
  static Future<void> open() => Hive.openBox<String>(_boxName);

  Box<String> get _box => Hive.box<String>(_boxName);

  @override
  ThemeMode build() =>
      _box.get(_key) == ThemeMode.light.name ? ThemeMode.light : ThemeMode.dark;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _box.put(_key, state.name);
  }
}
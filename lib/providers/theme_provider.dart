import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_provider.dart';

/// Light or dark, saved on the device. Dark until the user changes it.
final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<ThemeMode> {
  static const String _key = 'themeMode';

  @override
  ThemeMode build() {
    final saved = ref.read(settingsProvider).getString(_key);
    return saved == ThemeMode.light.name ? ThemeMode.light : ThemeMode.dark;
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    ref.read(settingsProvider).setString(_key, state.name);
  }
}
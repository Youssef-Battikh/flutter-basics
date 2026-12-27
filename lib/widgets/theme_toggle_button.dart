import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/theme_provider.dart';
import 'header_icon_button.dart';

/// Switches between light and dark. The icon shows the mode you switch to.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    return HeaderIconButton(
      icon: isDark ? Icons.light_mode : Icons.dark_mode,
      tooltip: isDark ? 'Light mode' : 'Dark mode',
      onPressed: () => ref.read(themeProvider.notifier).toggle(),
    );
  }
}
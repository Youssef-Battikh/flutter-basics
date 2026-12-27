import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'cache/dashboard_cache.dart';
import 'providers/theme_provider.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  // Opens the local cache (Hive) before the first screen needs it.
  await DashboardCache.open();
  await ThemeNotifier.open();
  runApp(const ProviderScope(child: DashboardApp()));
}

class DashboardApp extends ConsumerWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Server Dashboard',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: ref.watch(themeProvider),
      // Switch at once: every color changes in the same frame.
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        // Keeps the Android status and navigation bar icons readable.
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final style = isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: style.copyWith(
            systemNavigationBarColor: context.colors.background,
            systemNavigationBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxTextScale,
            child: child!,
          ),
        );
      },
      routerConfig: router,
    );
  }
}
import 'package:material_ui/material_ui.dart';

/// All colors used by the app live here, once for dark and once for light.
/// The palette travels with the Flutter theme: widgets read `context.colors`
/// and are rebuilt when the theme changes.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.ok,
    required this.warning,
    required this.critical,
    required this.cpu,
    required this.gpu,
    required this.grid,
    required this.accent,
    required this.onAccent,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color ok;
  final Color warning;
  final Color critical;

  // Chart colors. Kept apart from ok / warning / critical so a line is never
  // mistaken for a status.
  final Color cpu;
  final Color gpu;
  final Color grid;

  // Primary button, focus, card bar of the sign-in screens.
  final Color accent;
  final Color onAccent;

  // A QR code must stay dark on white to be scanned, in both themes.
  static const Color qrBackground = Color(0xFFFFFFFF);

  static const AppColors dark = AppColors(
    background: Color(0xFF0F1419),
    surface: Color(0xFF1A212B),
    border: Color(0xFF2A3340),
    textPrimary: Color(0xFFE6EAF0),
    textSecondary: Color(0xFF8B95A5),
    ok: Color(0xFF3FB950),
    warning: Color(0xFFD29922),
    critical: Color(0xFFF85149),
    cpu: Color(0xFF58A6FF),
    gpu: Color(0xFFD2A8FF),
    grid: Color(0xFF242D3A),
    accent: Color(0xFF58A6FF),
    onAccent: Color(0xFF0F1419),
  );

  static const AppColors light = AppColors(
    background: Color(0xFFF3F5F8),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFD0D7E2),
    textPrimary: Color(0xFF1A212B),
    textSecondary: Color(0xFF586273),
    ok: Color(0xFF1A7F37),
    warning: Color(0xFF9A6700),
    critical: Color(0xFFCF222E),
    cpu: Color(0xFF0969DA),
    gpu: Color(0xFF8250DF),
    grid: Color(0xFFE4E9F0),
    accent: Color(0xFF0969DA),
    onAccent: Color(0xFFFFFFFF),
  );

  // Required by ThemeExtension. The two palettes are fixed, so there is
  // nothing to copy and nothing to blend.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

ThemeData appTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: colors.background,
    extensions: [colors],
  );
}

/// Spacing scale. Use these everywhere so the layout stays consistent.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

/// Width (in logical pixels) from which the tablet layout is used.
class AppBreakpoints {
  static const double tablet = 600;
}

/// Largest system font scale the dashboard follows. Beyond it the fixed-height
/// rows would no longer fit their text.
const double maxTextScale = 1.3;

/// Rounds a size in logical pixels to a whole number of physical pixels
/// (at least one), so thin lines and bars are sharp on every screen density.
double snapToPixels(BuildContext context, double logical) {
  final ratio = MediaQuery.devicePixelRatioOf(context);
  final pixels = (logical * ratio).round();
  return (pixels < 1 ? 1 : pixels) / ratio;
}
import 'package:material_ui/material_ui.dart';

/// All colors used by the app live here, once for dark and once for light.
/// The palette travels with the Flutter theme: widgets read `context.colors`
/// and are rebuilt when the theme changes.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.divider,
    required this.inactive,
    required this.onInactive,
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
    required this.highlight,
  });

  final Color background;
  final Color surface;
  final Color border;

  /// Separator lines and the empty part of the usage bars.
  final Color divider;

  /// Background and label of a disabled button.
  final Color inactive;
  final Color onInactive;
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

  // Primary button and card bar of the sign-in screens.
  final Color accent;
  final Color onAccent;

  /// Gold for text links, focus outlines and spinners. Darker than [accent]
  /// in light mode, where the bright gold is too faint on cream.
  final Color highlight;

  // A QR code must stay dark on white to be scanned, in both themes.
  static const Color qrBackground = Color(0xFFFFFFFF);

  static const AppColors dark = AppColors(
    background: Color(0xFF1F2024),
    surface: Color(0xFF41424C),
    border: Color(0xFF4C4D50),
    divider: Color(0xFF5C5E68),
    textPrimary: Color(0xFFFFFDD0),
    textSecondary: Color(0xFFFFFFF0),
    inactive: Color(0xFFFFFFF0),
    onInactive: Color(0xFF1F2024),
    ok: Color(0xFF7FBF6A),
    warning: Color(0xFFE5A93C),
    critical: Color(0xFFE5553C),
    cpu: Color(0xFFE5A93C),
    gpu: Color(0xFF5FC9C0),
    grid: Color(0xFF53555F),
    accent: Color(0xFFE5A93C),
    onAccent: Color(0xFF1F2024),
    highlight: Color(0xFFE5A93C),
  );

  static const AppColors light = AppColors(
    background: Color(0xFFFFFDD0),
    surface: Color(0xFFFFFFF0),
    border: Color(0xFFD6D19C),
    divider: Color(0xFFDDD8A8),
    textPrimary: Color(0xFF4C4D50),
    textSecondary: Color(0xFF41424C),
    inactive: Color(0xFF41424C),
    onInactive: Color(0xFFFFFEE3),
    ok: Color(0xFF3F7D3A),
    // Darker than the accent, so warning text stays readable on cream.
    warning: Color(0xFF946200),
    critical: Color(0xFFE5553C),
    cpu: Color(0xFFB57A0A),
    gpu: Color(0xFF0F766E),
    grid: Color(0xFFE6E2B8),
    accent: Color(0xFFE5A93C),
    onAccent: Color(0xFF1F2024),
    highlight: Color(0xFF8A5F00),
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
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.highlight,
          onPrimary: colors.background,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          error: colors.critical,
        ),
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
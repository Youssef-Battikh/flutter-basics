import 'package:material_ui/material_ui.dart';

/// All colors used by the dashboard live here.
class AppColors {
  static const Color background = Color(0xFF0F1419);
  static const Color surface = Color(0xFF1A212B);
  static const Color border = Color(0xFF2A3340);
  static const Color textPrimary = Color(0xFFE6EAF0);
  static const Color textSecondary = Color(0xFF8B95A5);
  static const Color ok = Color(0xFF3FB950);
  static const Color warning = Color(0xFFD29922);
  static const Color critical = Color(0xFFF85149);

  // Chart colors. Kept apart from ok / warning / critical so a line is never
  // mistaken for a status.
  static const Color cpu = Color(0xFF58A6FF);
  static const Color gpu = Color(0xFFD2A8FF);
  static const Color grid = Color(0xFF242D3A);

  // Accent of the login / PIN screens: primary button, focus, card bar.
  static const Color accent = Color(0xFF58A6FF);
  static const Color onAccent = Color(0xFF0F1419);

  // A QR code must stay dark on white to be scanned.
  static const Color qrBackground = Color(0xFFFFFFFF);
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
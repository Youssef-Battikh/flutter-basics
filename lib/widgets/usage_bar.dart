import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'status_indicator.dart';

/// Color level for a usage value between 0.0 and 1.0.
StatusLevel levelForUsage(double value) {
  if (value >= 0.9) return StatusLevel.critical;
  if (value >= 0.7) return StatusLevel.warning;
  return StatusLevel.ok;
}

/// Horizontal usage bar, drawn by hand with a CustomPainter:
/// a rounded track with a rounded fill whose color follows [levelForUsage].
class UsageBar extends StatelessWidget {
  const UsageBar({
    super.key,
    required this.value,
    this.width = 80,
    this.height = 8,
  });

  final double value;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _UsageBarPainter(
        value.clamp(0.0, 1.0).toDouble(),
        levelForUsage(value).colorOf(context.colors),
        context.colors.border,
      ),
    );
  }
}

class _UsageBarPainter extends CustomPainter {
  _UsageBarPainter(this.value, this.color, this.trackColor);

  final double value;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);

    final track = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(track, Paint()..color = trackColor);

    final fill = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width * value, size.height),
      radius,
    );
    canvas.drawRRect(fill, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_UsageBarPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
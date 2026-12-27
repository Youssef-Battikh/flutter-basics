import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum StatusLevel { ok, warning, critical }

extension StatusLevelColor on StatusLevel {
  Color colorOf(AppColors colors) {
    switch (this) {
      case StatusLevel.ok:
        return colors.ok;
      case StatusLevel.warning:
        return colors.warning;
      case StatusLevel.critical:
        return colors.critical;
    }
  }
}

/// The worst level in [levels] (critical > warning > ok).
StatusLevel worstOf(Iterable<StatusLevel> levels) {
  var worst = StatusLevel.ok;
  for (final level in levels) {
    if (level.index > worst.index) {
      worst = level;
    }
  }
  return worst;
}

/// Small round status light, drawn by hand with a CustomPainter:
/// a soft halo with a solid dot in the middle.
class StatusIndicator extends StatelessWidget {
  const StatusIndicator({super.key, required this.level, this.size = 14});

  final StatusLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StatusPainter(level.colorOf(context.colors)),
    );
  }
}

class _StatusPainter extends CustomPainter {
  _StatusPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(center, radius, Paint()..color = color.withAlpha(60));
    canvas.drawCircle(center, radius * 0.55, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StatusPainter oldDelegate) => oldDelegate.color != color;
}
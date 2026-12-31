import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// One line of the chart: a name, a color and values from 0.0 to 1.0.
/// All series given to one [LineChart] must have the same number of values.
class ChartSeries {
  const ChartSeries({
    required this.label,
    required this.color,
    required this.values,
  });

  final String label;
  final Color color;
  final List<double> values;
}

/// Line chart drawn by hand with a CustomPainter: a grid with a percent scale
/// on the left, [xLabels] along the bottom and one line per [ChartSeries].
/// It fills all the space it is given.
///
/// The labels are spread evenly from the left edge to the right edge of the
/// plot. There is a vertical grid line on each label and one between two
/// labels. There are [gridRows] horizontal bands (4 gives 0, 25, 50, 75, 100%).
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.series,
    required this.xLabels,
    this.gridRows = 4,
    this.yLabel,
  });

  /// Space around the plot area, reserved for the labels.
  static const double plotLeft = 40;
  static const double plotTop = 8;
  static const double plotRight = 8;
  static const double plotBottom = 24;

  final List<ChartSeries> series;
  final List<String> xLabels;
  final int gridRows;

  /// Text of the scale for a height from 0.0 to 1.0. Percent when null.
  final String Function(double fraction)? yLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _LineChartPainter(
          series: series,
          xLabels: xLabels,
          gridRows: gridRows,
          yLabel: yLabel,
          pixelRatio: MediaQuery.devicePixelRatioOf(context),
          colors: context.colors,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.series,
    required this.xLabels,
    required this.gridRows,
    required this.yLabel,
    required this.pixelRatio,
    required this.colors,
  });

  final List<ChartSeries> series;
  final List<String> xLabels;
  final int gridRows;
  final String Function(double fraction)? yLabel;
  final double pixelRatio;
  final AppColors colors;

  static const double _labelGap = 6;
  static const double _lineWidth = 2;
  static const double _dotRadius = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      LineChart.plotLeft,
      LineChart.plotTop,
      size.width - LineChart.plotRight,
      size.height - LineChart.plotBottom,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    _drawGrid(canvas, plot);
    _drawYLabels(canvas, plot);
    _drawXLabels(canvas, plot, size);
    for (final line in series) {
      _drawLine(canvas, plot, line);
    }
  }

  /// Puts a coordinate on the middle of a physical pixel so that one-pixel
  /// lines are sharp on every screen density.
  double _snap(double value) =>
      ((value * pixelRatio).floorToDouble() + 0.5) / pixelRatio;

  void _drawGrid(Canvas canvas, Rect plot) {
    final paint = Paint()
      ..color = colors.grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / pixelRatio;

    for (var i = 0; i <= gridRows; i++) {
      final y = _snap(plot.bottom - plot.height * i / gridRows);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), paint);
    }

    final columns = (xLabels.length - 1) * 2;
    for (var i = 0; i <= columns && columns > 0; i++) {
      final x = _snap(plot.left + plot.width * i / columns);
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), paint);
    }
  }

  void _drawYLabels(Canvas canvas, Rect plot) {
    for (var i = 0; i <= gridRows; i++) {
      final fraction = i / gridRows;
      final label = _layoutText(
        yLabel?.call(fraction) ?? '${(fraction * 100).round()}%',
      );
      final y = plot.bottom - plot.height * fraction;
      label.paint(
        canvas,
        Offset(plot.left - _labelGap - label.width, y - label.height / 2),
      );
    }
  }

  void _drawXLabels(Canvas canvas, Rect plot, Size size) {
    final count = xLabels.length;
    for (var i = 0; i < count; i++) {
      final label = _layoutText(xLabels[i]);
      final x = count == 1
          ? plot.left
          : plot.left + plot.width * i / (count - 1);
      final dx = (x - label.width / 2)
          .clamp(0.0, size.width - label.width)
          .toDouble();
      label.paint(canvas, Offset(dx, plot.bottom + _labelGap));
    }
  }

  void _drawLine(Canvas canvas, Rect plot, ChartSeries line) {
    if (line.values.isEmpty) return;
    final last = line.values.length - 1;

    Offset pointAt(int i) {
      final x = last == 0 ? plot.right : plot.left + plot.width * i / last;
      final value = line.values[i].clamp(0.0, 1.0).toDouble();
      return Offset(x, plot.bottom - plot.height * value);
    }

    final path = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i <= last; i++) {
      final point = pointAt(i);
      path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = line.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _lineWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Dot on the newest value.
    canvas.drawCircle(pointAt(last), _dotRadius, Paint()..color = line.color);
  }

  TextPainter _layoutText(String text) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: colors.textSecondary, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.xLabels != xLabels ||
      oldDelegate.gridRows != gridRows ||
      oldDelegate.yLabel != yLabel ||
      oldDelegate.pixelRatio != pixelRatio ||
      oldDelegate.colors != colors;
}
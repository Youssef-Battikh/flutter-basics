import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'line_chart.dart';

/// A [LineChart] that reacts to fingers, through a [Listener] (raw pointer
/// events):
/// - one finger: shows the values under it;
/// - two fingers: pinch to zoom on the latest samples, or back out.
class ZoomableChart extends StatefulWidget {
  const ZoomableChart({
    super.key,
    required this.series,
    required this.secondsPerSample,
    this.yLabel,
  });

  final List<ChartSeries> series;
  final int secondsPerSample;
  final String Function(double fraction)? yLabel;

  @override
  State<ZoomableChart> createState() => _ZoomableChartState();
}

class _ZoomableChartState extends State<ZoomableChart> {
  static const int _minSamples = 5;
  static const double _minShare = 0.15;

  final Map<int, Offset> _pointers = {};

  /// Part of the samples on screen: 1 shows everything.
  double _share = 1;

  /// Finger distance and zoom when the second finger went down.
  double? _pinchStart;
  double _pinchStartShare = 1;

  /// Where the single finger is, or null.
  double? _touchX;

  double get _fingerDistance {
    final positions = _pointers.values.toList();
    return (positions[0] - positions[1]).distance;
  }

  void _down(PointerDownEvent event) {
    _pointers[event.pointer] = event.localPosition;
    if (_pointers.length == 2) {
      _pinchStart = _fingerDistance;
      _pinchStartShare = _share;
      setState(() => _touchX = null);
    } else if (_pointers.length == 1) {
      setState(() => _touchX = event.localPosition.dx);
    }
  }

  void _move(PointerMoveEvent event) {
    _pointers[event.pointer] = event.localPosition;
    final start = _pinchStart;
    if (start == null) {
      setState(() => _touchX = event.localPosition.dx);
    } else if (_pointers.length == 2) {
      final distance = _fingerDistance;
      if (distance <= 0) return;
      // Fingers apart: fewer samples, so a closer view.
      setState(() {
        _share = (_pinchStartShare * start / distance)
            .clamp(_minShare, 1.0)
            .toDouble();
      });
    }
  }

  void _end(PointerEvent event) {
    _pointers.remove(event.pointer);
    if (_pointers.isEmpty) {
      _pinchStart = null;
      setState(() => _touchX = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.series.isEmpty ? 0 : widget.series.first.values.length;
    final count = total <= _minSamples
        ? total
        : max(_minSamples, (total * _share).round());

    // The newest samples of every series.
    final shown = [
      for (final line in widget.series)
        ChartSeries(
          label: line.label,
          color: line.color,
          values: line.values.sublist(line.values.length - count),
        ),
    ];
    final span = max(0, count - 1) * widget.secondsPerSample;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _end,
      onPointerCancel: _end,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chart = LineChart(
            series: shown,
            xLabels: ['-${span}s', '-${span ~/ 2}s', 'now'],
            yLabel: widget.yLabel,
          );

          final touch = _touchX;
          final plotWidth =
              constraints.maxWidth - LineChart.plotLeft - LineChart.plotRight;
          if (touch == null || count < 2 || plotWidth <= 0) return chart;

          final fraction = ((touch - LineChart.plotLeft) / plotWidth).clamp(
            0.0,
            1.0,
          );
          final index = (fraction * (count - 1)).round();
          final x = LineChart.plotLeft + plotWidth * index / (count - 1);
          final age = (count - 1 - index) * widget.secondsPerSample;

          return Stack(
            children: [
              Positioned.fill(child: chart),
              Positioned(
                left: x,
                top: LineChart.plotTop,
                bottom: LineChart.plotBottom,
                width: snapToPixels(context, 1),
                child: ColoredBox(color: context.colors.textSecondary),
              ),
              Positioned(
                top: 0,
                right: LineChart.plotRight,
                child: _Readout(
                  age: age,
                  series: shown,
                  index: index,
                  yLabel: widget.yLabel,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// "-12 s   45%   30%", each value in the color of its line.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.age,
    required this.series,
    required this.index,
    required this.yLabel,
  });

  final int age;
  final List<ChartSeries> series;
  final int index;
  final String Function(double fraction)? yLabel;

  String _format(double value) =>
      yLabel?.call(value) ?? '${(value * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: context.colors.border,
          width: snapToPixels(context, 1),
        ),
      ),
      child: Text.rich(
        TextSpan(
          text: age == 0 ? 'now' : '-$age s',
          style: TextStyle(color: context.colors.textSecondary, fontSize: 12),
          children: [
            for (final line in series)
              TextSpan(
                text: '   ${_format(line.values[index])}',
                style: TextStyle(
                  color: line.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'line_chart.dart';

/// Legend of a [LineChart]: a Row with a colored marker and the name of each
/// series.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.series});

  final List<ChartSeries> series;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final line in series) ...[
          _LegendMarker(color: line.color),
          const SizedBox(width: AppSpacing.sm),
          Text(
            line.label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
      ],
    );
  }
}

/// Short rounded bar showing the color of a line.
class _LegendMarker extends StatelessWidget {
  const _LegendMarker({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
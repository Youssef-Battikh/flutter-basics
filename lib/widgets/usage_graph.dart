import 'package:material_ui/material_ui.dart';

import '../models/usage_sample.dart';
import '../theme.dart';
import 'chart_legend.dart';
import 'line_chart.dart';

/// Body of the CPU / GPU card: the legend on top, the chart below it.
/// Structure: Padding > Column [legend, Expanded chart].
class UsageGraph extends StatelessWidget {
  const UsageGraph({super.key, required this.samples});

  final List<UsageSample> samples;

  @override
  Widget build(BuildContext context) {
    final series = [
      ChartSeries(
        label: 'CPU',
        color: context.colors.cpu,
        values: [for (final sample in samples) sample.cpu],
      ),
      ChartSeries(
        label: 'GPU',
        color: context.colors.gpu,
        values: [for (final sample in samples) sample.gpu],
      ),
    ];

    final span = (samples.length - 1) * usageIntervalSeconds;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          ChartLegend(series: series),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: LineChart(
              series: series,
              xLabels: ['-${span}s', '-${span ~/ 2}s', 'now'],
            ),
          ),
        ],
      ),
    );
  }
}
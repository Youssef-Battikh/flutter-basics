import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'models/phone_sample.dart';
import 'providers/performance_provider.dart';
import 'theme.dart';
import 'widgets/chart_legend.dart';
import 'widgets/dash_card.dart';
import 'widgets/line_chart.dart';
import 'widgets/page_header.dart';

/// Live graphs of this phone over the last minute.
///
/// Phone: a scrolling Column of cards. Large screen: CPU and memory side by
/// side above the network graph.
class PerformancePage extends ConsumerWidget {
  const PerformancePage({super.key});

  static const double batteryCardHeight = 128;
  static const double graphCardHeight = 240;

  /// Smallest height for which every card fits without scrolling.
  static const double gridMinHeight = 560;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final performance = ref.watch(performanceProvider);
    final error = performance.error;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                PageHeader(
                  title: 'Phone performance',
                  onBack: () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: performance.samples.isEmpty
                      ? _Message(error ?? 'Reading the phone...')
                      : _Cards(samples: performance.samples),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colors.textSecondary, fontSize: 14),
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.samples});

  final List<PhoneSample> samples;

  @override
  Widget build(BuildContext context) {
    final battery = SizedBox(
      height: PerformancePage.batteryCardHeight,
      child: _BatteryCard(sample: samples.last),
    );
    const gap = SizedBox(height: AppSpacing.md, width: AppSpacing.md);

    return LayoutBuilder(
      builder: (context, constraints) {
        final grid =
            constraints.maxWidth >= AppBreakpoints.tablet &&
            constraints.maxHeight >= PerformancePage.gridMinHeight;

        if (grid) {
          return Column(
            children: [
              battery,
              gap,
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _cpuCard(context)),
                    gap,
                    Expanded(child: _memoryCard(context)),
                  ],
                ),
              ),
              gap,
              Expanded(child: _networkCard(context)),
            ],
          );
        }

        Widget sized(Widget card) =>
            SizedBox(height: PerformancePage.graphCardHeight, child: card);

        return SingleChildScrollView(
          child: Column(
            children: [
              battery,
              gap,
              sized(_cpuCard(context)),
              gap,
              sized(_memoryCard(context)),
              gap,
              sized(_networkCard(context)),
            ],
          ),
        );
      },
    );
  }

  Widget _cpuCard(BuildContext context) {
    final latest = samples.last;
    final speed = latest.cpuSpeed;

    return _GraphCard(
      title: 'CPU',
      samples: samples,
      series: [
        if (speed != null)
          ChartSeries(
            label: 'Clock speed ${_percent(speed)}',
            color: context.colors.cpu,
            values: [for (final s in samples) s.cpuSpeed ?? 0],
          ),
        ChartSeries(
          label: 'This app ${_percent(latest.appCpu)}',
          color: context.colors.gpu,
          values: [for (final s in samples) s.appCpu],
        ),
      ],
    );
  }

  Widget _memoryCard(BuildContext context) {
    final latest = samples.last;
    String gigabytes(int bytes) =>
        (bytes / (1024 * 1024 * 1024)).toStringAsFixed(1);

    return _GraphCard(
      title: 'Memory (RAM)',
      samples: samples,
      series: [
        ChartSeries(
          label:
              'Used ${gigabytes(latest.ramUsed)} of '
              '${gigabytes(latest.ramTotal)} GB',
          color: context.colors.cpu,
          values: [for (final s in samples) s.ramShare],
        ),
      ],
    );
  }

  Widget _networkCard(BuildContext context) {
    final latest = samples.last;

    // The top of the scale: the first of 64, 128, 256... kB/s that holds the
    // highest value on screen.
    var top = 64.0;
    for (final s in samples) {
      while (s.download > top || s.upload > top) {
        top *= 2;
      }
    }

    return _GraphCard(
      title: 'Network (kB/s)',
      samples: samples,
      yLabel: (fraction) => '${(fraction * top).round()}',
      series: [
        ChartSeries(
          label: 'Down ${latest.download.round()}',
          color: context.colors.cpu,
          values: [for (final s in samples) s.download / top],
        ),
        ChartSeries(
          label: 'Up ${latest.upload.round()}',
          color: context.colors.gpu,
          values: [for (final s in samples) s.upload / top],
        ),
      ],
    );
  }

  static String _percent(double value) => '${(value * 100).round()}%';
}

class _BatteryCard extends StatelessWidget {
  const _BatteryCard({required this.sample});

  final PhoneSample sample;

  @override
  Widget build(BuildContext context) {
    final battery = sample.battery;
    final temperature = sample.temperature;

    return DashCard(
      title: 'Battery',
      child: Row(
        children: [
          _Value(label: 'Level', value: battery == null ? '-' : '$battery%'),
          _Value(
            label: 'Temperature',
            value: temperature == null
                ? '-'
                : '${temperature.toStringAsFixed(1)} °C',
          ),
          _Value(
            label: 'Power',
            value: sample.charging ? 'Charging' : 'Battery',
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card with a legend and a line chart.
class _GraphCard extends StatelessWidget {
  const _GraphCard({
    required this.title,
    required this.samples,
    required this.series,
    this.yLabel,
  });

  final String title;
  final List<PhoneSample> samples;
  final List<ChartSeries> series;
  final String Function(double fraction)? yLabel;

  @override
  Widget build(BuildContext context) {
    final span = (samples.length - 1) * PerformanceNotifier.interval.inSeconds;

    return DashCard(
      title: title,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ChartLegend(series: series),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: LineChart(
                series: series,
                xLabels: ['-${span}s', '-${span ~/ 2}s', 'now'],
                yLabel: yLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
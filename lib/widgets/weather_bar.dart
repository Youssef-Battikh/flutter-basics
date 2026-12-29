import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/weather_api.dart';
import '../models/weather.dart';
import '../providers/weather_provider.dart';
import '../theme.dart';

/// Thin bar under the dashboard header:
///
/// [icon] Berlin · 3 °C · Rain · wind 12 km/h          Open-Meteo
///
/// Tapping it asks for the weather again.
class WeatherBar extends ConsumerWidget {
  const WeatherBar({super.key});

  static const double height = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    final colors = context.colors;

    final (icon, text) = switch (weather) {
      AsyncValue(:final value?) => (
        _iconFor(value),
        '${WeatherPlace.name} · ${value.temperature.round()} °C · '
            '${value.description} · wind ${value.windSpeed.round()} km/h',
      ),
      AsyncValue(hasError: true) => (
        Icons.cloud_off,
        'Weather unavailable - tap to retry',
      ),
      _ => (Icons.cloud_queue, 'Loading weather...'),
    };

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.border, width: snapToPixels(context, 1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref.invalidate(weatherProvider),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.md),
              Icon(icon, size: 18, color: colors.highlight),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.textPrimary, fontSize: 13),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Open-Meteo's licence asks for the source to be named.
              Text(
                'Open-Meteo',
                style: TextStyle(color: colors.textSecondary, fontSize: 11),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(Weather weather) => switch (weather.code) {
    0 => Icons.wb_sunny,
    >= 51 && <= 67 || >= 80 && <= 82 => Icons.water_drop,
    >= 71 && <= 77 || 85 || 86 => Icons.ac_unit,
    >= 95 => Icons.thunderstorm,
    _ => Icons.cloud,
  };
}
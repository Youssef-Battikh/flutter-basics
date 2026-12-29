import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../theme.dart';
import 'city_picker.dart';
import 'tap_card.dart';

/// The weather display of the home page. Tapping it opens the city picker.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityProvider);
    final weather = ref.watch(weatherProvider(city));
    final colors = context.colors;
    final secondary = TextStyle(color: colors.textSecondary, fontSize: 14);

    return TapCard(
      onTap: () => showCityPicker(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CityLine(city: city),
          const SizedBox(height: AppSpacing.md),
          ...switch (weather) {
            AsyncValue(:final value?) => _values(context, value),
            AsyncValue(hasError: true) => [
              Text('Weather unavailable.', style: secondary),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => ref.invalidate(weatherProvider(city)),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.highlight,
                  ),
                  child: const Text('Try again'),
                ),
              ),
            ],
            _ => [Text('Loading weather...', style: secondary)],
          },
          const SizedBox(height: AppSpacing.md),
          // Open-Meteo's licence asks for the source to be named.
          Text(
            'Tap to change city · Data: Open-Meteo',
            style: TextStyle(color: colors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  List<Widget> _values(BuildContext context, Weather weather) {
    final colors = context.colors;
    final secondary = TextStyle(color: colors.textSecondary, fontSize: 14);

    return [
      Row(
        children: [
          Icon(_iconFor(weather.code), size: 48, color: colors.highlight),
          const SizedBox(width: AppSpacing.md),
          Text(
            '${weather.temperature.round()} °C',
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 36,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(weather.description, style: secondary)),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        'Feels like ${weather.feelsLike.round()} °C · '
        'Humidity ${weather.humidity}% · '
        'Wind ${weather.windSpeed.round()} km/h',
        style: secondary,
      ),
    ];
  }

  static IconData _iconFor(int code) => switch (code) {
    0 => Icons.wb_sunny,
    >= 51 && <= 67 || >= 80 && <= 82 => Icons.water_drop,
    >= 71 && <= 77 || 85 || 86 => Icons.ac_unit,
    >= 95 => Icons.thunderstorm,
    _ => Icons.cloud,
  };
}

class _CityLine extends StatelessWidget {
  const _CityLine({required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.location_on, size: 18, color: context.colors.highlight),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            '${city.name}, ${city.country}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Icon(Icons.expand_more, color: context.colors.textSecondary),
      ],
    );
  }
}
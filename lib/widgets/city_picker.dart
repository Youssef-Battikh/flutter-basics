import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../providers/city_provider.dart';
import '../theme.dart';

/// Bottom sheet to choose a country, then one of its cities.
Future<void> showCityPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.surface,
    showDragHandle: true,
    builder: (context) => const _CityPicker(),
  );
}

class _CityPicker extends ConsumerWidget {
  const _CityPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(cityProvider);
    final colors = context.colors;
    final countries = {for (final city in cities) city.country};

    return SafeArea(
      child: ListView(
        children: [
          for (final country in countries)
            ExpansionTile(
              title: Text(
                country,
                style: TextStyle(color: colors.textPrimary, fontSize: 16),
              ),
              iconColor: colors.highlight,
              collapsedIconColor: colors.textSecondary,
              // The country of the current city starts open.
              initiallyExpanded: country == selected.country,
              children: [
                for (final city in cities)
                  if (city.country == country)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      title: Text(
                        city.name,
                        style: TextStyle(
                          color: city == selected
                              ? colors.highlight
                              : colors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                      trailing: city == selected
                          ? Icon(Icons.check, color: colors.highlight)
                          : null,
                      onTap: () {
                        ref.read(cityProvider.notifier).select(city);
                        Navigator.of(context).pop();
                      },
                    ),
              ],
            ),
        ],
      ),
    );
  }
}
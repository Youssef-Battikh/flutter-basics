import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../providers/city_provider.dart';
import '../providers/city_search_provider.dart';
import '../theme.dart';

/// Bottom sheet to choose a city: the two primary cities, or any city of the
/// world through the search field.
Future<void> showCityPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.surface,
    showDragHandle: true,
    // Lets the sheet be tall and move above the keyboard.
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: const FractionallySizedBox(
        heightFactor: 0.85,
        child: _CityPicker(),
      ),
    ),
  );
}

class _CityPicker extends ConsumerStatefulWidget {
  const _CityPicker();

  @override
  ConsumerState<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends ConsumerState<_CityPicker> {
  /// The search starts once the user stops typing for this long.
  static const Duration _delay = Duration(milliseconds: 400);

  /// The search service finds nothing for a single letter.
  static const int _minLength = 2;

  Timer? _timer;
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(_delay, () => setState(() => _query = text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final line = snapToPixels(context, 1);

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: line),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: TextField(
            onChanged: _onChanged,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            cursorColor: colors.highlight,
            style: TextStyle(color: colors.textPrimary, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Search any city',
              hintStyle: TextStyle(color: colors.textSecondary),
              prefixIcon: Icon(Icons.search, color: colors.textSecondary),
              filled: true,
              fillColor: colors.background,
              enabledBorder: border(colors.border),
              focusedBorder: border(colors.highlight),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: _results()),
      ],
    );
  }

  Widget _results() {
    if (_query.length < _minLength) {
      return const _CityList(cities: primaryCities);
    }

    return switch (ref.watch(citySearchProvider(_query))) {
      AsyncValue(:final value?) when value.isNotEmpty => _CityList(
        cities: value,
      ),
      AsyncValue(hasValue: true) => const _Note('No city found.'),
      AsyncValue(hasError: true) => const _Note(
        'The search failed. Check the internet connection and type again.',
      ),
      _ => const _Note('Searching...'),
    };
  }
}

class _CityList extends ConsumerWidget {
  const _CityList({required this.cities});

  final List<City> cities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(cityProvider);
    final colors = context.colors;

    return ListView.builder(
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        final isSelected = city == selected;
        final place = [
          city.region,
          city.country,
        ].where((part) => part.isNotEmpty).join(', ');

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          title: Text(
            city.name,
            style: TextStyle(
              color: isSelected ? colors.highlight : colors.textPrimary,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            place,
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
          trailing: isSelected
              ? Icon(Icons.check, color: colors.highlight)
              : null,
          onTap: () {
            ref.read(cityProvider.notifier).select(city);
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colors.textSecondary, fontSize: 14),
      ),
    );
  }
}
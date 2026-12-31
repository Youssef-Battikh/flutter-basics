import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/alert.dart';
import '../providers/dismissed_alerts_provider.dart';
import '../theme.dart';
import 'alert_tile.dart';
import 'divided_list.dart';

/// List of alerts. Swiping one sideways removes it.
class AlertList extends ConsumerWidget {
  const AlertList({super.key, required this.alerts, required this.emptyText});

  final List<Alert> alerts;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref.watch(dismissedAlertsProvider);
    final visible = [
      for (final alert in alerts)
        if (!dismissed.contains(alertId(alert))) alert,
    ];

    if (visible.isEmpty) {
      return Center(
        child: Text(
          emptyText,
          style: TextStyle(color: context.colors.textSecondary, fontSize: 14),
        ),
      );
    }

    return DividedList(
      children: [
        for (final alert in visible)
          Dismissible(
            key: ValueKey(alertId(alert)),
            onDismissed: (_) =>
                ref.read(dismissedAlertsProvider.notifier).dismiss(alert),
            background: ColoredBox(
              color: context.colors.critical.withAlpha(50),
              child: Icon(Icons.delete_outline, color: context.colors.critical),
            ),
            child: AlertTile(alert: alert),
          ),
      ],
    );
  }
}
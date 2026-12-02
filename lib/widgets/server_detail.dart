import 'package:material_ui/material_ui.dart';

import '../models/alert.dart';
import '../models/server.dart';
import '../models/usage_sample.dart';
import '../theme.dart';
import 'alert_tile.dart';
import 'dash_card.dart';
import 'divided_list.dart';
import 'server_stats.dart';
import 'usage_graph.dart';

/// Everything about one server, as a Column of cards:
///   summary (fixed height): status, CPU, GPU now
///   CPU / GPU history of this server (Expanded, flex 3)
///   alerts of this server (Expanded, flex 2), only when [showAlerts]
///
/// The phone shows the alerts here. The tablet leaves them out because its
/// left column already lists every alert.
class ServerDetail extends StatelessWidget {
  const ServerDetail({
    super.key,
    required this.server,
    required this.samples,
    required this.alerts,
    required this.showAlerts,
  });

  final Server server;
  final List<UsageSample> samples;
  final List<Alert> alerts;
  final bool showAlerts;

  /// Card header plus 76 px of body.
  static const double summaryHeight = DashCard.headerHeight + 76;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: summaryHeight,
          child: DashCard(
            title: server.name,
            status: server.status,
            child: ServerStats(server: server),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          flex: 3,
          child: DashCard(
            title: 'CPU / GPU',
            child: UsageGraph(samples: samples),
          ),
        ),
        if (showAlerts) ...[
          const SizedBox(height: AppSpacing.md),
          Expanded(
            flex: 2,
            child: DashCard(
              title: 'Alerts',
              child: alerts.isEmpty
                  ? const _NoAlerts()
                  : DividedList(
                      children: [
                        for (final alert in alerts) AlertTile(alert: alert),
                      ],
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NoAlerts extends StatelessWidget {
  const _NoAlerts();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No alerts for this server',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
      ),
    );
  }
}
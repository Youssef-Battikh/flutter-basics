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

/// Everything about one server, as cards.
///
/// Normal height: a Column
///   summary (fixed height): status, CPU, GPU now
///   CPU / GPU history of this server (Expanded, flex 3)
///   alerts of this server (Expanded, flex 2), only when [showAlerts]
///
/// Short height (less than [compactHeight], a phone held sideways): the graph
/// would be squeezed into a few pixels, so the cards go side by side in a Row
/// instead: summary on the left with its three values stacked, graph on the
/// right using the full height. The alerts are left out then.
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

  /// Below this height the stacked layout leaves the graph too little room:
  /// summary + gap + graph card (header, padding, legend and a usable chart).
  static const double compactHeight = 340;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < compactHeight) {
          return _buildSideBySide();
        }
        return _buildStacked();
      },
    );
  }

  Widget _buildStacked() {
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
        Expanded(flex: 3, child: _graphCard()),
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

  Widget _buildSideBySide() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: DashCard(
            title: server.name,
            status: server.status,
            child: ServerStats(server: server, direction: Axis.vertical),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(flex: 3, child: _graphCard()),
      ],
    );
  }

  Widget _graphCard() {
    return DashCard(
      title: 'CPU / GPU',
      child: UsageGraph(samples: samples),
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
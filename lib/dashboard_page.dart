import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'models/alert.dart';
import 'models/dashboard_data.dart';
import 'models/server.dart';
import 'models/usage_sample.dart';
import 'providers/dashboard_provider.dart';
import 'theme.dart';
import 'widgets/alert_tile.dart';
import 'widgets/dash_card.dart';
import 'widgets/divided_list.dart';
import 'widgets/header_icon_button.dart';
import 'widgets/logout_button.dart';
import 'widgets/server_detail.dart';
import 'widgets/server_tile.dart';
import 'widgets/status_indicator.dart';
import 'widgets/usage_graph.dart';

/// Dashboard shell. Structure is built only with Row, Column, Expanded and Stack.
///
/// Phone  (< 600 px wide): header, then three cards stacked in one Column.
///   With a server selected: header (with a back arrow), then that server's
///   detail instead of the three cards.
/// Tablet (>= 600 px wide): header, then a Row with
///   left  Column: servers + alerts
///   right: CPU / GPU graphs, or the detail of the selected server.
///
/// The data comes from [dashboardProvider]. The selected server comes from the
/// route (`/servers/:name`), so the back button and the back arrow both just go
/// to `/`.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, this.selectedServer});

  /// Name of the selected server, from the route, or null.
  final String? selectedServer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardProvider);
    final name = selectedServer;
    final selected = name == null ? null : data.serverNamed(name);

    return PopScope(
      // With a server open, the system back button closes it instead of
      // leaving the app.
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _Header(
                  onBack: selected == null
                      ? null
                      : () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= AppBreakpoints.tablet) {
                        return _TabletLayout(data: data, selected: selected);
                      }
                      return _PhoneLayout(data: data, selected: selected);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.onBack});

  /// Shows a back arrow before the title when not null.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          if (onBack != null) ...[
            HeaderIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Back to dashboard',
              onPressed: onBack,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          const Expanded(
            child: Text(
              'Server Dashboard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const StatusIndicator(level: StatusLevel.ok),
          const SizedBox(width: AppSpacing.sm),
          const Text(
            'Online',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(width: AppSpacing.md),
          const LogoutButton(),
        ],
      ),
    );
  }
}

class _PhoneLayout extends StatelessWidget {
  const _PhoneLayout({required this.data, required this.selected});

  final DashboardData data;
  final Server? selected;

  @override
  Widget build(BuildContext context) {
    final server = selected;
    if (server != null) {
      return ServerDetail(
        server: server,
        samples: data.history[server.name] ?? const <UsageSample>[],
        alerts: data.alertsFor(server.name),
        showAlerts: true,
      );
    }

    return Column(
      children: [
        Expanded(flex: 2, child: _ServersCard(servers: data.servers)),
        const SizedBox(height: AppSpacing.md),
        Expanded(flex: 2, child: _AlertsCard(alerts: data.alerts)),
        const SizedBox(height: AppSpacing.md),
        Expanded(flex: 3, child: _GraphsCard(samples: data.samples)),
      ],
    );
  }
}

class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.data, required this.selected});

  final DashboardData data;
  final Server? selected;

  @override
  Widget build(BuildContext context) {
    final server = selected;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(
                child: _ServersCard(
                  servers: data.servers,
                  selectedName: server?.name,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(child: _AlertsCard(alerts: data.alerts)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3,
          child: server == null
              ? _GraphsCard(samples: data.samples)
              : ServerDetail(
                  server: server,
                  samples: data.history[server.name] ?? const <UsageSample>[],
                  alerts: data.alertsFor(server.name),
                  showAlerts: false,
                ),
        ),
      ],
    );
  }
}

class _ServersCard extends StatelessWidget {
  const _ServersCard({required this.servers, this.selectedName});

  final List<Server> servers;
  final String? selectedName;

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Servers',
      status: worstOf(servers.map((server) => server.status)),
      child: DividedList(
        children: [
          for (final server in servers)
            ServerTile(
              server: server,
              isSelected: server.name == selectedName,
              // Tapping the selected server again closes its detail.
              onTap: () => context.go(
                server.name == selectedName
                    ? AppRoutes.home
                    : AppRoutes.serverPath(server.name),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts});

  final List<Alert> alerts;

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Alerts',
      status: worstOf(alerts.map((alert) => alert.severity)),
      child: DividedList(
        children: [for (final alert in alerts) AlertTile(alert: alert)],
      ),
    );
  }
}

class _GraphsCard extends StatelessWidget {
  const _GraphsCard({required this.samples});

  final List<UsageSample> samples;

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'CPU / GPU',
      child: UsageGraph(samples: samples),
    );
  }
}
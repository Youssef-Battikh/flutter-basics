import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'models/alert.dart';
import 'models/dashboard_data.dart';
import 'models/dashboard_state.dart';
import 'models/server.dart';
import 'models/usage_sample.dart';
import 'providers/dashboard_provider.dart';
import 'theme.dart';
import 'widgets/alert_tile.dart';
import 'widgets/dash_card.dart';
import 'widgets/divided_list.dart';
import 'widgets/header_icon_button.dart';
import 'widgets/local_data_banner.dart';
import 'widgets/logout_button.dart';
import 'widgets/server_detail.dart';
import 'widgets/server_tile.dart';
import 'widgets/status_indicator.dart';
import 'widgets/theme_toggle_button.dart';
import 'widgets/usage_graph.dart';
import 'widgets/weather_bar.dart';

/// Dashboard shell. Structure is built only with Row, Column, Expanded and Stack.
///
/// Every size: header (with the connection status), then, while the API
/// cannot be reached, the "local data" banner, then the body.
///
/// Phone  (< 600 px wide): three cards stacked in one Column.
///   With a server selected: that server's detail instead of the three cards.
/// Tablet (>= 600 px wide): a Row with
///   left  Column: servers + alerts
///   right: CPU / GPU graphs, or the detail of the selected server.
/// No data at all (first start, server unreachable, nothing saved): a message
/// instead of the cards.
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
    final dashboard = ref.watch(dashboardProvider);
    final data = dashboard.data;
    final name = selectedServer;
    final selected = name == null ? null : data.serverNamed(name);

    // The router cannot check server names any more (they come from the API):
    // once the data is there, an unknown name goes back to the dashboard.
    if (name != null && selected == null && !data.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.home);
      });
    }

    return PopScope(
      // With a server open, the system back button closes it instead of
      // leaving the app.
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _Header(
                  source: dashboard.source,
                  onBack: selected == null
                      ? null
                      : () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: AppSpacing.md),
                // Hidden on a server detail, which needs the height.
                if (selected == null) ...[
                  const WeatherBar(),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (dashboard.isLocal) ...[
                  LocalDataBanner(
                    savedAt: dashboard.savedAt,
                    reason: dashboard.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Expanded(
                  child: data.isEmpty
                      ? _NoData(
                          source: dashboard.source,
                          error: dashboard.error,
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth >= AppBreakpoints.tablet) {
                              return _TabletLayout(
                                data: data,
                                selected: selected,
                              );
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
  const _Header({required this.source, this.onBack});

  final DataSource source;

  /// Shows a back arrow before the title when not null.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    final (level, label) = switch (source) {
      DataSource.live => (StatusLevel.ok, 'Live'),
      DataSource.connecting => (StatusLevel.warning, 'Connecting'),
      DataSource.local => (StatusLevel.warning, 'Offline'),
      DataSource.unavailable => (StatusLevel.critical, 'Offline'),
    };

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
          Expanded(
            // Shrinks the title instead of cutting it on narrow phones.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Server Dashboard',
                maxLines: 1,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          StatusIndicator(level: level),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(color: context.colors.textSecondary, fontSize: 14),
          ),
          const SizedBox(width: AppSpacing.sm),
          const ThemeToggleButton(),
          const LogoutButton(),
        ],
      ),
    );
  }
}

/// Body when there is nothing to show: the first request is still running, or
/// it failed and nothing is saved on the device.
class _NoData extends StatelessWidget {
  const _NoData({required this.source, this.error});

  final DataSource source;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final connecting = source == DataSource.connecting;
    final error = this.error;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: connecting
                  ? CircularProgressIndicator(
                      strokeWidth: 3,
                      color: context.colors.highlight,
                    )
                  : Icon(
                      Icons.cloud_off,
                      size: 32,
                      color: context.colors.critical,
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              connecting ? 'Connecting to the server...' : 'No data available',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (!connecting) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${error ?? 'The server cannot be reached'}. '
                'No data is saved on this device yet. '
                'Retrying every $usageIntervalSeconds s.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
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
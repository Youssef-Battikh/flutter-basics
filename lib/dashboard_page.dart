import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'models/alert.dart';
import 'models/server.dart';
import 'models/usage_sample.dart';
import 'simulation.dart';
import 'theme.dart';
import 'widgets/alert_tile.dart';
import 'widgets/dash_card.dart';
import 'widgets/divided_list.dart';
import 'widgets/logout_button.dart';
import 'widgets/server_tile.dart';
import 'widgets/status_indicator.dart';
import 'widgets/usage_graph.dart';

/// Dashboard shell. Structure is built only with Row, Column, Expanded and Stack.
///
/// Phone  (< 600 px wide): header, then three cards stacked in one Column.
/// Tablet (>= 600 px wide): header, then a Row with
///   left  Column: servers + alerts
///   right: CPU / GPU graphs.
///
/// A timer asks the [DashboardSimulation] for a new tick every
/// [usageIntervalSeconds] seconds and the page is rebuilt with the new data.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardSimulation _simulation = DashboardSimulation();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: usageIntervalSeconds),
      (_) => setState(_simulation.step),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servers = _simulation.servers;
    final alerts = _simulation.alerts;
    final samples = _simulation.samples;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              const _Header(),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= AppBreakpoints.tablet) {
                      return _TabletLayout(
                        servers: servers,
                        alerts: alerts,
                        samples: samples,
                      );
                    }
                    return _PhoneLayout(
                      servers: servers,
                      alerts: alerts,
                      samples: samples,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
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
          StatusIndicator(level: StatusLevel.ok),
          SizedBox(width: AppSpacing.sm),
          Text(
            'Online',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          SizedBox(width: AppSpacing.md),
          LogoutButton(),
        ],
      ),
    );
  }
}

class _PhoneLayout extends StatelessWidget {
  const _PhoneLayout({
    required this.servers,
    required this.alerts,
    required this.samples,
  });

  final List<Server> servers;
  final List<Alert> alerts;
  final List<UsageSample> samples;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(flex: 2, child: _ServersCard(servers: servers)),
        const SizedBox(height: AppSpacing.md),
        Expanded(flex: 2, child: _AlertsCard(alerts: alerts)),
        const SizedBox(height: AppSpacing.md),
        Expanded(flex: 3, child: _GraphsCard(samples: samples)),
      ],
    );
  }
}

class _TabletLayout extends StatelessWidget {
  const _TabletLayout({
    required this.servers,
    required this.alerts,
    required this.samples,
  });

  final List<Server> servers;
  final List<Alert> alerts;
  final List<UsageSample> samples;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(child: _ServersCard(servers: servers)),
              const SizedBox(height: AppSpacing.md),
              Expanded(child: _AlertsCard(alerts: alerts)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(flex: 3, child: _GraphsCard(samples: samples)),
      ],
    );
  }
}

class _ServersCard extends StatelessWidget {
  const _ServersCard({required this.servers});

  final List<Server> servers;

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Servers',
      status: worstOf(servers.map((server) => server.status)),
      child: DividedList(
        children: [for (final server in servers) ServerTile(server: server)],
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
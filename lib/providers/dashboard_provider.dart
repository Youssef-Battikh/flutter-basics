import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dashboard_data.dart';
import '../models/usage_sample.dart';
import '../simulation.dart';

/// The live data of the dashboard, shared by the dashboard and the server
/// detail page. It is created when the first page watches it and disposed
/// (timer stopped) when nobody watches it any more, for example after a
/// logout. The next login starts a fresh simulation.
final dashboardProvider =
    NotifierProvider.autoDispose<DashboardNotifier, DashboardData>(
      DashboardNotifier.new,
    );

class DashboardNotifier extends Notifier<DashboardData> {
  final DashboardSimulation _simulation = DashboardSimulation();

  @override
  DashboardData build() {
    final timer = Timer.periodic(
      const Duration(seconds: usageIntervalSeconds),
      (_) {
        _simulation.step();
        state = _snapshot();
      },
    );
    ref.onDispose(timer.cancel);
    return _snapshot();
  }

  DashboardData _snapshot() {
    final servers = _simulation.servers;
    return DashboardData(
      servers: servers,
      alerts: _simulation.alerts,
      samples: List.of(_simulation.samples),
      history: {
        for (final server in servers)
          server.name: List.of(_simulation.historyOf(server.name)),
      },
    );
  }
}
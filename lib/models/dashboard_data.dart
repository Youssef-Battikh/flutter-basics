import 'alert.dart';
import 'server.dart';
import 'usage_sample.dart';

/// Immutable snapshot of everything the dashboard shows at one tick.
class DashboardData {
  const DashboardData({
    required this.servers,
    required this.alerts,
    required this.samples,
    required this.history,
  });

  final List<Server> servers;

  /// Newest first.
  final List<Alert> alerts;

  /// Fleet chart samples (average of the servers), oldest first.
  final List<UsageSample> samples;

  /// Own samples of each server, by server name, oldest first.
  final Map<String, List<UsageSample>> history;

  /// The server with this name, or null.
  Server? serverNamed(String name) {
    for (final server in servers) {
      if (server.name == name) return server;
    }
    return null;
  }

  List<Alert> alertsFor(String serverName) => [
    for (final alert in alerts)
      if (alert.server == serverName) alert,
  ];
}
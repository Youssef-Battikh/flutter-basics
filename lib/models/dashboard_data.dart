import 'alert.dart';
import 'server.dart';
import 'usage_sample.dart';

/// Everything the dashboard shows at one moment, as sent by `GET /dashboard`.
class DashboardData {
  const DashboardData({
    required this.servers,
    required this.alerts,
    required this.samples,
    required this.history,
  });

  /// No data yet: first start with the server unreachable and nothing saved.
  static const DashboardData empty = DashboardData(
    servers: [],
    alerts: [],
    samples: [],
    history: {},
  );

  /// Reads the API answer (or the copy saved in the cache). Throws a
  /// [FormatException] or a [TypeError] when [json] has the wrong shape.
  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final history = json['history'] as Map<String, dynamic>;
    return DashboardData(
      servers: [
        for (final item in json['servers'] as List)
          Server.fromJson(item as Map<String, dynamic>),
      ],
      alerts: [
        for (final item in json['alerts'] as List)
          Alert.fromJson(item as Map<String, dynamic>),
      ],
      samples: UsageSample.listFromJson(json['samples'] as List),
      history: {
        for (final entry in history.entries)
          entry.key: UsageSample.listFromJson(entry.value as List),
      },
    );
  }

  final List<Server> servers;

  /// Newest first.
  final List<Alert> alerts;

  /// Fleet average (the CPU / GPU card), oldest first.
  final List<UsageSample> samples;

  /// Own samples of every server, oldest first, by server name.
  final Map<String, List<UsageSample>> history;

  bool get isEmpty => servers.isEmpty;

  /// Null for an unknown name.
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
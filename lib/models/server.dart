import '../widgets/status_indicator.dart';

/// A simulated virtual server.
class Server {
  const Server({
    required this.name,
    required this.status,
    required this.cpu,
  });

  final String name;
  final StatusLevel status;

  /// CPU usage from 0.0 to 1.0.
  final double cpu;
}

/// Starting values. `lib/simulation.dart` moves them over time.
const List<Server> mockServers = [
  Server(name: 'web-01', status: StatusLevel.ok, cpu: 0.32),
  Server(name: 'web-02', status: StatusLevel.ok, cpu: 0.45),
  Server(name: 'db-01', status: StatusLevel.warning, cpu: 0.78),
  Server(name: 'cache-01', status: StatusLevel.ok, cpu: 0.21),
  Server(name: 'backup-01', status: StatusLevel.critical, cpu: 0.95),
];
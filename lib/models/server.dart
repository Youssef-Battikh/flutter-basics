import '../widgets/status_indicator.dart';

/// A simulated virtual server.
class Server {
  const Server({
    required this.name,
    required this.status,
    required this.cpu,
    required this.gpu,
  });

  /// Unique: also used as the id in the route `/servers/:name`.
  final String name;
  final StatusLevel status;

  /// CPU usage from 0.0 to 1.0.
  final double cpu;

  /// GPU usage from 0.0 to 1.0.
  final double gpu;
}

/// Starting values. `lib/simulation.dart` moves them over time.
const List<Server> mockServers = [
  Server(name: 'web-01', status: StatusLevel.ok, cpu: 0.32, gpu: 0.55),
  Server(name: 'web-02', status: StatusLevel.ok, cpu: 0.45, gpu: 0.60),
  Server(name: 'db-01', status: StatusLevel.warning, cpu: 0.78, gpu: 0.35),
  Server(name: 'cache-01', status: StatusLevel.ok, cpu: 0.21, gpu: 0.40),
  Server(name: 'backup-01', status: StatusLevel.critical, cpu: 0.95, gpu: 0.60),
];
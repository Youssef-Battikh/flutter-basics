import '../widgets/status_indicator.dart';

/// A simulated alert raised by a server.
class Alert {
  const Alert({
    required this.message,
    required this.server,
    required this.severity,
    required this.time,
  });

  final String message;
  final String server;
  final StatusLevel severity;

  /// Display text for now (for example "2 min ago").
  final String time;
}

/// Starting values. `lib/simulation.dart` moves them over time.
const List<Alert> mockAlerts = [
  Alert(
    message: 'Disk almost full',
    server: 'backup-01',
    severity: StatusLevel.critical,
    time: '2 min ago',
  ),
  Alert(
    message: 'High CPU usage',
    server: 'db-01',
    severity: StatusLevel.warning,
    time: '8 min ago',
  ),
  Alert(
    message: 'Slow response time',
    server: 'web-02',
    severity: StatusLevel.warning,
    time: '25 min ago',
  ),
  Alert(
    message: 'Backup completed',
    server: 'backup-01',
    severity: StatusLevel.ok,
    time: '1 h ago',
  ),
];
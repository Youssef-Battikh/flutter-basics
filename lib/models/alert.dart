import '../widgets/status_indicator.dart';
import 'server.dart' show statusFromJson;

/// An alert raised by a server, as sent by the API.
class Alert {
  const Alert({
    required this.message,
    required this.server,
    required this.severity,
    required this.createdAt,
  });

  /// `{"message": "High CPU usage", "server": "db-01",
  ///   "severity": "warning", "createdAt": "2026-12-02T21:48:03.000Z"}`
  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      message: json['message'] as String,
      server: json['server'] as String,
      severity: statusFromJson(json['severity']),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }

  final String message;
  final String server;
  final StatusLevel severity;

  /// When the server raised it. The API sends a date rather than "2 min ago",
  /// so the age stays right when the alert is shown from the local cache.
  final DateTime createdAt;

  /// Display text, computed now (for example "2 min ago").
  String get time {
    final age = DateTime.now().difference(createdAt);
    if (age.inSeconds < 10) return 'just now';
    if (age.inMinutes < 1) return '${age.inSeconds} s ago';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    if (age.inDays < 1) return '${age.inHours} h ago';
    return '${age.inDays} d ago';
  }
}
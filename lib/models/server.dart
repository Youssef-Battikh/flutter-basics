import '../widgets/status_indicator.dart';

/// A virtual server, as sent by the API.
class Server {
  const Server({
    required this.name,
    required this.status,
    required this.cpu,
    required this.gpu,
  });

  /// `{"name": "web-01", "status": "ok", "cpu": 0.32, "gpu": 0.55}`
  factory Server.fromJson(Map<String, dynamic> json) {
    return Server(
      name: json['name'] as String,
      status: statusFromJson(json['status']),
      cpu: (json['cpu'] as num).toDouble(),
      gpu: (json['gpu'] as num).toDouble(),
    );
  }

  /// Unique: also used as the id in the route `/servers/:name`.
  final String name;
  final StatusLevel status;

  /// CPU usage from 0.0 to 1.0.
  final double cpu;

  /// GPU usage from 0.0 to 1.0.
  final double gpu;
}

/// "ok", "warning" or "critical" (the names of [StatusLevel]).
StatusLevel statusFromJson(Object? value) {
  final level = StatusLevel.values.asNameMap()[value];
  if (level == null) throw FormatException('Unknown status: $value');
  return level;
}
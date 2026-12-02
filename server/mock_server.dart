// ignore_for_file: avoid_print

// Mock REST API of the dashboard. Plain Dart, no packages: it runs on the
// computer, next to the emulator, and owns the simulation that used to live
// in the app (lib/simulation.dart).
//
// Start it from the project folder:
//
//     dart run server/mock_server.dart            normal
//     dart run server/mock_server.dart --errors   1 request in 5 answers HTTP 500
//
// Stop it (Ctrl+C) to see the app switch to its local data.
//
// The Android emulator reaches the computer at http://10.0.2.2:8080.
//
// Endpoints (all GET, all JSON):
//   /dashboard        everything the app shows, in one call (used by the app)
//   /servers          the servers now
//   /servers/<name>   one server with its history and alerts (404 if unknown)
//   /alerts           the alerts, newest first

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

const int port = 8080;

/// Seconds between two ticks. Same value as `usageIntervalSeconds` in the app.
const int tickSeconds = 2;

Future<void> main(List<String> args) async {
  final withErrors = args.contains('--errors');
  final simulation = Simulation();
  Timer.periodic(
    const Duration(seconds: tickSeconds),
    (_) => simulation.step(),
  );

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  print('Mock API listening on http://localhost:$port');
  print('From the Android emulator: http://10.0.2.2:$port');
  if (withErrors) print('--errors: 1 request in 5 answers HTTP 500');

  final random = Random();
  await for (final request in server) {
    final (status, body) = withErrors && random.nextInt(5) == 0
        ? (500, {'error': 'Simulated server error'})
        : route(request, simulation);

    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await request.response.close();
    print('${request.method} ${request.uri.path} -> $status');
  }
}

/// Returns the HTTP status and the JSON body for [request].
(int, Object) route(HttpRequest request, Simulation simulation) {
  if (request.method != 'GET') {
    return (405, {'error': 'Only GET is supported'});
  }

  final path = request.uri.pathSegments.where((s) => s.isNotEmpty).toList();
  switch (path) {
    case ['dashboard']:
      return (200, simulation.dashboardJson());
    case ['servers']:
      return (200, simulation.serversJson());
    case ['servers', final name]:
      final json = simulation.serverJson(name);
      return json == null
          ? (404, {'error': 'Unknown server: $name'})
          : (200, json);
    case ['alerts']:
      return (200, simulation.alertsJson());
    default:
      return (404, {'error': 'Not found: ${request.uri.path}'});
  }
}

// ---------------------------------------------------------------------------
// Simulation (same behavior as the former lib/simulation.dart)
// ---------------------------------------------------------------------------

/// Status of a server. The names are sent in the JSON and must match
/// `StatusLevel` in the app (lib/widgets/status_indicator.dart).
enum Level { ok, warning, critical }

/// Same thresholds as `levelForUsage` in the app (lib/widgets/usage_bar.dart).
Level levelForUsage(double cpu) {
  if (cpu >= 0.9) return Level.critical;
  if (cpu >= 0.7) return Level.warning;
  return Level.ok;
}

/// Each tick:
/// - every server CPU and GPU drift a little around their starting values;
/// - one fleet sample (average of the servers) and one sample per server are
///   added, the oldest ones dropped past [windowSize];
/// - an alert is raised when a server gets worse (ok -> warning -> critical).
class Simulation {
  Simulation() {
    final now = DateTime.now();
    for (final seed in _seedAlerts) {
      _alerts.add(
        AlertRecord(
          message: seed.message,
          server: seed.server,
          severity: seed.severity,
          createdAt: now.subtract(Duration(seconds: seed.ageSeconds)),
        ),
      );
    }

    // Fill the window with history so the charts are full from the start.
    for (var i = 0; i < windowSize; i++) {
      _advanceLoad();
      _recordSample();
    }
  }

  /// Samples kept per chart (31 samples = the last minute).
  static const int windowSize = 31;

  /// Most alerts kept; the oldest ones are dropped.
  static const int maxAlerts = 6;

  /// A server cannot raise a new alert during this time.
  static const int alertCooldownSeconds = 20;

  static const List<
    ({String message, String server, Level severity, int ageSeconds})
  >
  _seedAlerts = [
    (
      message: 'Disk almost full',
      server: 'backup-01',
      severity: Level.critical,
      ageSeconds: 120,
    ),
    (
      message: 'High CPU usage',
      server: 'db-01',
      severity: Level.warning,
      ageSeconds: 480,
    ),
    (
      message: 'Slow response time',
      server: 'web-02',
      severity: Level.warning,
      ageSeconds: 1500,
    ),
    (
      message: 'Backup completed',
      server: 'backup-01',
      severity: Level.ok,
      ageSeconds: 3600,
    ),
  ];

  final Random _random = Random();

  /// Same names and starting values as `mockServers` in the app.
  final List<ServerState> _servers = [
    ServerState('web-01', cpuTarget: 0.32, gpuTarget: 0.55),
    ServerState('web-02', cpuTarget: 0.45, gpuTarget: 0.60),
    ServerState('db-01', cpuTarget: 0.78, gpuTarget: 0.35),
    ServerState('cache-01', cpuTarget: 0.21, gpuTarget: 0.40),
    ServerState('backup-01', cpuTarget: 0.95, gpuTarget: 0.60),
  ];

  /// Fleet average, oldest first.
  final List<Sample> _samples = [];

  /// Newest first.
  final List<AlertRecord> _alerts = [];

  void step() {
    final before = {for (final s in _servers) s.name: s.status};
    _advanceLoad();
    _recordSample();
    _raiseAlerts(before, DateTime.now());
  }

  void _advanceLoad() {
    for (final server in _servers) {
      server.cpu = _walk(server.cpu, server.cpuTarget, 0.12);
      server.gpu = _walk(server.gpu, server.gpuTarget, 0.2);
    }
  }

  /// One step of a random walk pulled back toward [target].
  double _walk(double value, double target, double volatility) {
    final next =
        value +
        (target - value) * 0.1 +
        (_random.nextDouble() - 0.5) * volatility;
    return next.clamp(0.02, 0.99).toDouble();
  }

  void _recordSample() {
    final count = _servers.length;
    final cpu = _servers.fold<double>(0, (sum, s) => sum + s.cpu) / count;
    final gpu = _servers.fold<double>(0, (sum, s) => sum + s.gpu) / count;
    _keepWindow(_samples, Sample(cpu, gpu));

    for (final server in _servers) {
      _keepWindow(server.history, Sample(server.cpu, server.gpu));
    }
  }

  void _keepWindow(List<Sample> list, Sample sample) {
    list.add(sample);
    if (list.length > windowSize) list.removeAt(0);
  }

  void _raiseAlerts(Map<String, Level> before, DateTime now) {
    for (final server in _servers) {
      if (server.status.index <= before[server.name]!.index) continue;
      if (_alertedRecently(server.name, now)) continue;

      _alerts.insert(
        0,
        AlertRecord(
          message: server.status == Level.critical
              ? 'CPU usage critical'
              : 'High CPU usage',
          server: server.name,
          severity: server.status,
          createdAt: now,
        ),
      );
    }
    while (_alerts.length > maxAlerts) {
      _alerts.removeLast();
    }
  }

  bool _alertedRecently(String server, DateTime now) {
    return _alerts.any(
      (alert) =>
          alert.server == server &&
          now.difference(alert.createdAt).inSeconds < alertCooldownSeconds,
    );
  }

  // --- JSON ----------------------------------------------------------------

  Map<String, Object> dashboardJson() => {
    'servers': serversJson(),
    'alerts': alertsJson(),
    'samples': [for (final sample in _samples) sample.toJson()],
    'history': {
      for (final server in _servers)
        server.name: [for (final sample in server.history) sample.toJson()],
    },
  };

  List<Object> serversJson() => [
    for (final server in _servers) server.toJson(),
  ];

  List<Object> alertsJson() => [for (final alert in _alerts) alert.toJson()];

  /// Null for an unknown server.
  Map<String, Object>? serverJson(String name) {
    for (final server in _servers) {
      if (server.name != name) continue;
      return {
        ...server.toJson(),
        'history': [for (final sample in server.history) sample.toJson()],
        'alerts': [
          for (final alert in _alerts)
            if (alert.server == name) alert.toJson(),
        ],
      };
    }
    return null;
  }
}

class ServerState {
  ServerState(this.name, {required this.cpuTarget, required this.gpuTarget})
    : cpu = cpuTarget,
      gpu = gpuTarget;

  final String name;
  final double cpuTarget;
  final double gpuTarget;
  double cpu;
  double gpu;

  /// Oldest first.
  final List<Sample> history = [];

  Level get status => levelForUsage(cpu);

  Map<String, Object> toJson() => {
    'name': name,
    'status': status.name,
    'cpu': _round(cpu),
    'gpu': _round(gpu),
  };
}

class Sample {
  const Sample(this.cpu, this.gpu);

  final double cpu;
  final double gpu;

  Map<String, Object> toJson() => {'cpu': _round(cpu), 'gpu': _round(gpu)};
}

class AlertRecord {
  const AlertRecord({
    required this.message,
    required this.server,
    required this.severity,
    required this.createdAt,
  });

  final String message;
  final String server;
  final Level severity;
  final DateTime createdAt;

  /// The app turns `createdAt` into "2 min ago", so the age stays right even
  /// when the alert comes from the local cache.
  Map<String, Object> toJson() => {
    'message': message,
    'server': server,
    'severity': severity.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };
}

/// Three decimals are enough for a percentage and keep the JSON readable.
double _round(double value) => (value * 1000).round() / 1000;
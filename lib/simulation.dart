import 'dart:math' show Random;

import 'models/alert.dart';
import 'models/server.dart';
import 'models/usage_sample.dart';
import 'widgets/status_indicator.dart';
import 'widgets/usage_bar.dart';

/// Fake live data for the whole dashboard. Plain Dart, no widgets.
///
/// Call [step] once per tick (every [usageIntervalSeconds] seconds). Each tick:
/// - every server CPU drifts a little around its starting value, and its
///   status follows [levelForUsage];
/// - the GPU drifts around 50 %;
/// - one new chart sample is added and the oldest one is dropped
///   (CPU = average of the servers);
/// - an alert is raised when a server gets worse (ok -> warning -> critical).
class DashboardSimulation {
  DashboardSimulation({Random? random}) : _random = random ?? Random() {
    final now = DateTime.now();

    // The sample alerts become the first entries of the list, given an age.
    for (var i = 0; i < mockAlerts.length; i++) {
      final alert = mockAlerts[i];
      _records.add(
        _AlertRecord(
          message: alert.message,
          server: alert.server,
          severity: alert.severity,
          createdAt: now.subtract(
            Duration(seconds: _seedAlertAges[i % _seedAlertAges.length]),
          ),
        ),
      );
    }

    // Fill the chart window with history so it is full from the first frame.
    for (var i = 0; i < windowSize; i++) {
      _advanceLoad();
      _recordSample();
    }
  }

  /// Number of samples kept for the chart (31 samples = the last minute).
  static const int windowSize = 31;

  /// Most alerts kept in the list; the oldest ones are dropped.
  static const int maxAlerts = 6;

  /// A server cannot raise a new alert during this time.
  static const int alertCooldownSeconds = 20;

  /// Age in seconds of the sample alerts, in the order of [mockAlerts].
  static const List<int> _seedAlertAges = [120, 480, 1500, 3600];

  final Random _random;

  /// Each server drifts back toward its starting CPU value.
  final Map<String, double> _targets = {
    for (final server in mockServers) server.name: server.cpu,
  };

  List<Server> _servers = mockServers;
  double _gpu = 0.35;
  final List<UsageSample> _samples = [];
  final List<_AlertRecord> _records = [];

  List<Server> get servers => _servers;

  /// Oldest first, at most [windowSize] items.
  List<UsageSample> get samples => _samples;

  /// Newest first, with the age text computed at the time of the call.
  List<Alert> get alerts {
    final now = DateTime.now();
    return [
      for (final record in _records)
        Alert(
          message: record.message,
          server: record.server,
          severity: record.severity,
          time: _ago(now.difference(record.createdAt)),
        ),
    ];
  }

  /// Moves the whole simulation forward by one tick.
  void step() {
    final previous = _servers;
    _advanceLoad();
    _recordSample();
    _raiseAlerts(previous, _servers, DateTime.now());
  }

  void _advanceLoad() {
    _servers = [for (final server in _servers) _nextServer(server)];
    _gpu = _walk(_gpu, 0.5, 0.16);
  }

  Server _nextServer(Server server) {
    final target = _targets[server.name] ?? server.cpu;
    final cpu = _walk(server.cpu, target, 0.12);
    return Server(name: server.name, status: levelForUsage(cpu), cpu: cpu);
  }

  /// One step of a random walk that is pulled back toward [target].
  double _walk(double value, double target, double volatility) {
    final next = value +
        (target - value) * 0.1 +
        (_random.nextDouble() - 0.5) * volatility;
    return next.clamp(0.02, 0.99).toDouble();
  }

  void _recordSample() {
    final cpu =
        _servers.fold<double>(0, (sum, server) => sum + server.cpu) /
        _servers.length;
    _samples.add(UsageSample(cpu: cpu, gpu: _gpu));
    if (_samples.length > windowSize) {
      _samples.removeAt(0);
    }
  }

  void _raiseAlerts(List<Server> previous, List<Server> current, DateTime now) {
    for (var i = 0; i < current.length; i++) {
      final server = current[i];
      if (server.status.index <= previous[i].status.index) continue;
      if (_alertedRecently(server.name, now)) continue;

      _records.insert(
        0,
        _AlertRecord(
          message: server.status == StatusLevel.critical
              ? 'CPU usage critical'
              : 'High CPU usage',
          server: server.name,
          severity: server.status,
          createdAt: now,
        ),
      );
    }
    while (_records.length > maxAlerts) {
      _records.removeLast();
    }
  }

  bool _alertedRecently(String server, DateTime now) {
    return _records.any(
      (record) =>
          record.server == server &&
          now.difference(record.createdAt).inSeconds < alertCooldownSeconds,
    );
  }

  String _ago(Duration age) {
    if (age.inSeconds < 10) return 'just now';
    if (age.inMinutes < 1) return '${age.inSeconds} s ago';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    return '${age.inHours} h ago';
  }
}

/// An alert with the moment it was raised, so its age can be recomputed.
class _AlertRecord {
  const _AlertRecord({
    required this.message,
    required this.server,
    required this.severity,
    required this.createdAt,
  });

  final String message;
  final String server;
  final StatusLevel severity;
  final DateTime createdAt;
}
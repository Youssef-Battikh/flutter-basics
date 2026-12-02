import 'dashboard_data.dart';

/// Where the data on screen comes from.
enum DataSource {
  /// First start: nothing saved yet, the first request is running.
  connecting,

  /// The last request succeeded: the data is live.
  live,

  /// The last request failed: the screen shows the data saved on the device.
  local,

  /// The request failed and nothing is saved on the device.
  unavailable,
}

/// What `dashboardProvider` exposes: the data plus where it comes from.
class DashboardState {
  const DashboardState({
    required this.data,
    required this.source,
    this.savedAt,
    this.error,
  });

  final DashboardData data;
  final DataSource source;

  /// When [data] was received from the API (null when there is no data).
  final DateTime? savedAt;

  /// Why the last request failed, or null after a success.
  final String? error;

  bool get isLocal => source == DataSource.local;
}
/// Seconds between two consecutive samples (one simulation tick).
const int usageIntervalSeconds = 2;

/// CPU and GPU usage at one moment.
class UsageSample {
  const UsageSample({required this.cpu, required this.gpu});

  /// CPU usage from 0.0 to 1.0.
  final double cpu;

  /// GPU usage from 0.0 to 1.0.
  final double gpu;
}
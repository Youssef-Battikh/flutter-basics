/// Seconds between two consecutive samples. The app asks the API for new data
/// at the same pace.
const int usageIntervalSeconds = 2;

/// CPU and GPU usage at one moment.
class UsageSample {
  const UsageSample({required this.cpu, required this.gpu});

  /// `{"cpu": 0.42, "gpu": 0.51}`
  factory UsageSample.fromJson(Map<String, dynamic> json) {
    return UsageSample(
      cpu: (json['cpu'] as num).toDouble(),
      gpu: (json['gpu'] as num).toDouble(),
    );
  }

  static List<UsageSample> listFromJson(List<dynamic> json) => [
    for (final item in json) UsageSample.fromJson(item as Map<String, dynamic>),
  ];

  /// CPU usage from 0.0 to 1.0.
  final double cpu;

  /// GPU usage from 0.0 to 1.0.
  final double gpu;
}
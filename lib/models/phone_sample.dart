/// The phone's figures at one moment, ready to be shown.
class PhoneSample {
  const PhoneSample({
    required this.cpuSpeed,
    required this.appCpu,
    required this.ramTotal,
    required this.ramUsed,
    required this.download,
    required this.upload,
    required this.battery,
    required this.charging,
    required this.temperature,
  });

  /// Built from two raw readings of the Android side: processor time and
  /// network bytes are counters, so only their change over time says how busy
  /// the phone is.
  factory PhoneSample.between(
    Map<String, Object?> before,
    Map<String, Object?> now,
  ) {
    num number(Map<String, Object?> reading, String key) =>
        reading[key]! as num;
    num change(String key) => number(now, key) - number(before, key);

    final elapsedMs = change('timeMs');
    // Bytes per millisecond is the same as kB per second.
    double rate(String key) =>
        elapsedMs > 0 && change(key) > 0 ? change(key) / elapsedMs : 0;

    final appCpu = elapsedMs > 0
        ? change('appCpuMs') / (elapsedMs * number(now, 'cores'))
        : 0.0;
    final ramTotal = number(now, 'ramTotal').toInt();

    return PhoneSample(
      cpuSpeed: (now['cpuSpeed'] as num?)?.toDouble().clamp(0.0, 1.0),
      appCpu: appCpu.clamp(0.0, 1.0).toDouble(),
      ramTotal: ramTotal,
      ramUsed: ramTotal - number(now, 'ramAvailable').toInt(),
      download: rate('rxBytes'),
      upload: rate('txBytes'),
      battery: (now['battery'] as num?)?.toInt(),
      charging: now['charging'] == true,
      temperature: (now['temperature'] as num?)?.toDouble(),
    );
  }

  /// 0 to 1, or null when the phone does not expose it.
  final double? cpuSpeed;

  /// Share of all cores used by this app, 0 to 1.
  final double appCpu;

  /// Memory in bytes.
  final int ramTotal;
  final int ramUsed;

  /// Network traffic of the whole phone, in kB per second.
  final double download;
  final double upload;

  /// Battery level in percent.
  final int? battery;
  final bool charging;

  /// Battery temperature in degrees Celsius.
  final double? temperature;

  double get ramShare => ramTotal > 0 ? ramUsed / ramTotal : 0;
}
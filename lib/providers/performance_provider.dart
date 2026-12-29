import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/phone_sample.dart';

/// The samples of the last minute, oldest first.
class PerformanceState {
  const PerformanceState({this.samples = const [], this.error});

  final List<PhoneSample> samples;

  /// Set when the phone's figures cannot be read.
  final String? error;
}

/// Reads the phone every second while the performance page is open.
final performanceProvider =
    NotifierProvider.autoDispose<PerformanceNotifier, PerformanceState>(
      PerformanceNotifier.new,
    );

class PerformanceNotifier extends Notifier<PerformanceState> {
  static const Duration interval = Duration(seconds: 1);

  /// 61 samples = the last minute.
  static const int windowSize = 61;

  /// Answered by MainActivity.kt.
  static const MethodChannel _channel = MethodChannel('test_app/performance');

  Map<String, Object?>? _previous;
  bool _reading = false;

  @override
  PerformanceState build() {
    _previous = null;
    final timer = Timer.periodic(interval, (_) => _read());
    ref.onDispose(timer.cancel);
    Future.microtask(_read);
    return const PerformanceState();
  }

  Future<void> _read() async {
    if (_reading || !ref.mounted) return;
    _reading = true;
    try {
      final now = await _channel.invokeMapMethod<String, Object?>('read');
      if (!ref.mounted || now == null) return;

      final before = _previous;
      _previous = now;
      // The first reading only serves as the starting point.
      if (before == null) return;

      final samples = [...state.samples, PhoneSample.between(before, now)];
      if (samples.length > windowSize) samples.removeAt(0);
      state = PerformanceState(samples: samples);
    } on MissingPluginException {
      _fail('Only available on Android. Restart the app after installing.');
    } on PlatformException catch (error) {
      _fail('The phone could not be read: ${error.message}');
    } finally {
      _reading = false;
    }
  }

  void _fail(String message) {
    if (ref.mounted) {
      state = PerformanceState(samples: state.samples, error: message);
    }
  }
}
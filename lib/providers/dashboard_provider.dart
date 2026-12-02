import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/dashboard_api.dart';
import '../api/logging_interceptor.dart';
import '../cache/dashboard_cache.dart';
import '../models/dashboard_data.dart';
import '../models/dashboard_state.dart';
import '../models/usage_sample.dart';

/// The dashboard data, shared by the dashboard and the server detail page.
///
/// - At start it shows the copy saved on the device (if any), marked as local
///   data, and asks the API right away.
/// - Then it asks `GET /dashboard` every [usageIntervalSeconds] seconds.
///   Each good answer is shown as live data and saved in the cache.
/// - When a request fails, the screen keeps the last data received (the same
///   data as the cache) and is marked as local data until the API answers
///   again.
///
/// It is disposed (timer stopped) when nothing watches it, after a logout.
final dashboardProvider =
    NotifierProvider.autoDispose<DashboardNotifier, DashboardState>(
      DashboardNotifier.new,
    );

class DashboardNotifier extends Notifier<DashboardState> {
  /// True while a request runs. A tick is skipped rather than sending a second
  /// request (the timeout is longer than the interval).
  bool _fetching = false;

  @override
  DashboardState build() {
    final timer = Timer.periodic(
      const Duration(seconds: usageIntervalSeconds),
      (_) => refresh(),
    );
    ref.onDispose(timer.cancel);

    // First request right away, once build() has returned the first state.
    Future.microtask(refresh);

    final cached = ref.read(dashboardCacheProvider).load();
    if (cached == null) {
      return const DashboardState(
        data: DashboardData.empty,
        source: DataSource.connecting,
      );
    }
    return DashboardState(
      data: cached.data,
      source: DataSource.local,
      savedAt: cached.savedAt,
    );
  }

  Future<void> refresh() async {
    if (_fetching || !ref.mounted) return;
    _fetching = true;

    final api = ref.read(dashboardApiProvider);
    final cache = ref.read(dashboardCacheProvider);

    Map<String, dynamic> json;
    DashboardData data;
    try {
      json = await api.fetchDashboard();
      // Read before saving: an answer the app cannot read is never cached.
      data = DashboardData.fromJson(json);
    } on DioException catch (error) {
      // Already logged by LoggingInterceptor.
      _showLocalData(describeDioError(error));
      return;
    } catch (error) {
      debugPrint('[API] Invalid /dashboard answer: $error');
      _showLocalData('Invalid data from the server');
      return;
    } finally {
      _fetching = false;
    }

    if (!ref.mounted) return;
    final now = DateTime.now();
    state = DashboardState(data: data, source: DataSource.live, savedAt: now);
    await cache.save(json, now);
  }

  void _showLocalData(String error) {
    if (!ref.mounted) return;
    final current = state;

    if (current.data.isEmpty) {
      state = DashboardState(
        data: DashboardData.empty,
        source: DataSource.unavailable,
        error: error,
      );
      return;
    }

    state = DashboardState(
      data: current.data,
      source: DataSource.local,
      savedAt: current.savedAt,
      error: error,
    );
  }
}
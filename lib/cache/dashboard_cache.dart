import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/dashboard_data.dart';

/// The last dashboard received from the API, kept on the device with Hive.
///
/// One box of strings, two keys: the JSON exactly as the API sent it, and the
/// moment it was received. Storing JSON text means no Hive adapter and no code
/// generation; the same `DashboardData.fromJson` reads the API and the cache.
class DashboardCache {
  DashboardCache(this._box);

  static const String boxName = 'dashboard_cache';
  static const String _snapshotKey = 'snapshot';
  static const String _savedAtKey = 'savedAt';

  /// Call once in `main()`, before `runApp`.
  static Future<void> open() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(boxName);
  }

  final Box<String> _box;

  /// Replaces the saved copy with [json], received at [savedAt].
  Future<void> save(Map<String, dynamic> json, DateTime savedAt) {
    return _box.putAll({
      _snapshotKey: jsonEncode(json),
      _savedAtKey: savedAt.toIso8601String(),
    });
  }

  /// The saved copy, or null when nothing was saved yet (or it can no longer
  /// be read, for example after the JSON format changed).
  ({DashboardData data, DateTime savedAt})? load() {
    final snapshot = _box.get(_snapshotKey);
    final savedAt = _box.get(_savedAtKey);
    if (snapshot == null || savedAt == null) return null;

    try {
      return (
        data: DashboardData.fromJson(
          jsonDecode(snapshot) as Map<String, dynamic>,
        ),
        savedAt: DateTime.parse(savedAt),
      );
    } catch (_) {
      return null;
    }
  }
}

/// The box is opened in `main()`, so it is ready when this is first read.
final dashboardCacheProvider = Provider<DashboardCache>(
  (ref) => DashboardCache(Hive.box<String>(DashboardCache.boxName)),
);
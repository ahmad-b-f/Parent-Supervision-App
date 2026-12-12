import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../apps_limits/data/models/app_limit.dart';
import '../../monitoring/data/upload_queue.dart';

class CachedLimits {
  const CachedLimits({
    required this.version,
    this.updatedAt,
    required this.limits,
  });

  const CachedLimits.empty()
    : version = LimitsCache.currentVersion,
      updatedAt = null,
      limits = const {};

  final int version;
  final DateTime? updatedAt;
  final Map<String, AppLimit> limits;
}

class LimitsCache {
  const LimitsCache(this._store);

  static const int currentVersion = 1;
  static const String _keyPrefix = 'limits_cache_v1_';

  final KeyValueStore _store;

  static String keyFor(String childId) => '$_keyPrefix$childId';

  static Future<CachedLimits> reloadAndRead(String childId) async {
    final prefs = await SharedPreferences.getInstance();
    // Each isolate caches SharedPreferences separately; reload before reading.
    await prefs.reload();
    return LimitsCache(PrefsKeyValueStore(prefs)).read(childId);
  }

  CachedLimits read(String childId) {
    final raw = _store.getString(keyFor(childId));
    if (raw == null || raw.isEmpty) return const CachedLimits.empty();

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const CachedLimits.empty();
      final map = Map<String, dynamic>.from(decoded);
      final version = (map['version'] as num?)?.toInt();
      if (version != currentVersion) return const CachedLimits.empty();

      final rawItems = map['limits'];
      if (rawItems is! Map) return const CachedLimits.empty();

      final parsed = <String, AppLimit>{};
      for (final entry in rawItems.entries) {
        if (entry.value is! Map) continue;
        try {
          final item = AppLimit.fromMap(
            Map<String, dynamic>.from(entry.value as Map),
          );
          if (item.childId == childId && item.sortedDays.isNotEmpty) {
            parsed[item.package] = item;
          }
        } catch (_) {
          // Ignore individual malformed entries.
        }
      }

      final updatedRaw = map['updated_at'] as String?;
      return CachedLimits(
        version: version!,
        updatedAt: updatedRaw != null
            ? DateTime.tryParse(updatedRaw)?.toLocal()
            : null,
        limits: parsed,
      );
    } catch (_) {
      return const CachedLimits.empty();
    }
  }

  Future<void> save(
    String childId,
    List<AppLimit> limits, {
    DateTime? savedAt,
  }) async {
    final now = (savedAt ?? DateTime.now()).toUtc();
    final encoded = jsonEncode({
      'version': currentVersion,
      'updated_at': now.toIso8601String(),
      'limits': {
        for (final limit in limits)
          if (limit.childId == childId) limit.package: limit.toJson(),
      },
    });
    await _store.setString(keyFor(childId), encoded);
  }

  Future<void> clear(String childId) async {
    await _store.remove(keyFor(childId));
  }
}

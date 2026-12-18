import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../location/data/models/location_point.dart';
import '../../location/domain/location_policy.dart';
import '../../lock/data/lock_event_repository.dart';

abstract class KeyValueStore {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  Future<bool> remove(String key);
}

class PrefsKeyValueStore implements KeyValueStore {
  const PrefsKeyValueStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}

class DeviceStatusPayload {
  const DeviceStatusPayload({
    required this.childId,
    required this.deviceName,
    required this.androidVersion,
    this.battery,
    required this.lastSeenIso,
    this.currentPackage,
    this.currentAppName,
    this.currentAppSinceIso,
    this.lat,
    this.lng,
    this.accuracy,
    this.locAtIso,
  });

  final String childId;
  final String deviceName;
  final String androidVersion;
  final int? battery;
  final String lastSeenIso;
  final String? currentPackage;
  final String? currentAppName;
  final String? currentAppSinceIso;
  final double? lat;
  final double? lng;
  final double? accuracy;
  final String? locAtIso;

  Map<String, dynamic> toMap() => {
    'child_id': childId,
    'device_name': deviceName,
    'android_version': androidVersion,
    'battery': battery,
    'last_seen': lastSeenIso,
    'current_package': currentPackage,
    'current_app_name': currentAppName,
    'current_app_since': currentAppSinceIso,
    if (locAtIso != null && lat != null && lng != null) ...{
      'lat': lat,
      'lng': lng,
      'accuracy': accuracy,
      'loc_at': locAtIso,
    },
  };

  factory DeviceStatusPayload.fromMap(Map<String, dynamic> map) {
    return DeviceStatusPayload(
      childId: map['child_id'] as String,
      deviceName: (map['device_name'] as String?) ?? '',
      androidVersion: (map['android_version'] as String?) ?? '',
      battery: (map['battery'] as num?)?.toInt(),
      lastSeenIso: map['last_seen'] as String,
      currentPackage: map['current_package'] as String?,
      currentAppName: map['current_app_name'] as String?,
      currentAppSinceIso: map['current_app_since'] as String?,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
      locAtIso: map['loc_at'] as String?,
    );
  }
}

class UsageRowPayload {
  const UsageRowPayload({
    required this.package,
    required this.seconds,
    required this.opens,
  });

  final String package;
  final int seconds;
  final int opens;

  Map<String, dynamic> toJson() => {
    'package': package,
    'seconds': seconds,
    'opens': opens,
  };

  factory UsageRowPayload.fromJson(Map<String, dynamic> map) {
    return UsageRowPayload(
      package: map['package'] as String,
      seconds: (map['seconds'] as num).toInt(),
      opens: (map['opens'] as num).toInt(),
    );
  }
}

class DailySnapshotPayload {
  const DailySnapshotPayload({
    required this.childId,
    required this.day,
    required this.totalSeconds,
    required this.unlocks,
    required this.apps,
  });

  final String childId;
  final String day;
  final int totalSeconds;
  final int unlocks;
  final List<UsageRowPayload> apps;

  Map<String, dynamic> toJson() => {
    'child_id': childId,
    'day': day,
    'total_seconds': totalSeconds,
    'unlocks': unlocks,
    'apps': apps.map((e) => e.toJson()).toList(),
  };

  factory DailySnapshotPayload.fromJson(Map<String, dynamic> map) {
    final rawApps = (map['apps'] as List?) ?? const [];
    return DailySnapshotPayload(
      childId: map['child_id'] as String,
      day: map['day'] as String,
      totalSeconds: (map['total_seconds'] as num).toInt(),
      unlocks: (map['unlocks'] as num).toInt(),
      apps: rawApps
          .whereType<Map>()
          .map((e) => UsageRowPayload.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class UploadQueue {
  const UploadQueue(this._store);

  static const statusKey = 'upload_queue_status_v1';
  static const dailyKey = 'upload_queue_daily_v1';
  static const locationPointsKey = 'upload_queue_location_v1';
  static const eventsKey = 'upload_queue_events_v1';
  static const maxDays = 7;
  static const maxBytes = 256 * 1024;
  static const maxLocationPoints = LocationPolicy.maxQueuedPoints;
  static const maxEvents = 50;
  static const _locationBatchSize = 50;

  final KeyValueStore _store;

  DeviceStatusPayload? getPendingStatus() {
    final raw = _store.getString(statusKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return DeviceStatusPayload.fromMap(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, DailySnapshotPayload> getPendingDaily() {
    final raw = _store.getString(dailyKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return {
        for (final entry in decoded.entries)
          entry.key: DailySnapshotPayload.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          ),
      };
    } catch (_) {
      return {};
    }
  }

  List<LocationPoint> getPendingLocationPoints() {
    final raw = _store.getString(locationPointsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .whereType<Map>()
          .map((e) => LocationPoint.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  List<LockEventPayload> getPendingEvents() {
    final raw = _store.getString(eventsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .whereType<Map>()
          .map((e) => LockEventPayload.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> enqueueEvent(LockEventPayload event) async {
    final list = List<LockEventPayload>.from(getPendingEvents());
    if (list.any((e) => e.dedupeKey == event.dedupeKey)) return;
    list.add(event);
    await _saveEventList(list);
  }

  Future<void> enqueueStatus(DeviceStatusPayload status) async {
    await _store.setString(statusKey, jsonEncode(status.toMap()));
  }

  Future<void> enqueueDaily(DailySnapshotPayload snapshot) async {
    final map = getPendingDaily();
    map[snapshot.day] = snapshot;
    await _saveDailyMap(map);
  }

  Future<void> enqueueLocationPoint(LocationPoint point) async {
    final list = List<LocationPoint>.from(getPendingLocationPoints())
      ..add(point);
    await _saveLocationList(list);
  }

  Future<void> _saveDailyMap(Map<String, DailySnapshotPayload> map) async {
    if (map.isEmpty) {
      await _store.remove(dailyKey);
      return;
    }

    final sortedKeys = map.keys.toList()..sort();
    while (sortedKeys.length > maxDays) {
      map.remove(sortedKeys.removeAt(0));
    }

    var encoded = _encodeDaily(map);
    while (utf8.encode(encoded).length > maxBytes && sortedKeys.length > 1) {
      map.remove(sortedKeys.removeAt(0));
      encoded = _encodeDaily(map);
    }

    await _store.setString(dailyKey, encoded);
  }

  Future<void> _saveLocationList(List<LocationPoint> points) async {
    if (points.isEmpty) {
      await _store.remove(locationPointsKey);
      return;
    }

    if (points.length > maxLocationPoints) {
      points.removeRange(0, points.length - maxLocationPoints);
    }

    var encoded = _encodeLocations(points);
    while (utf8.encode(encoded).length > maxBytes && points.length > 1) {
      points.removeAt(0);
      encoded = _encodeLocations(points);
    }

    await _store.setString(locationPointsKey, encoded);
  }

  String _encodeDaily(Map<String, DailySnapshotPayload> map) => jsonEncode({
    for (final entry in map.entries) entry.key: entry.value.toJson(),
  });

  String _encodeLocations(List<LocationPoint> points) =>
      jsonEncode([for (final point in points) point.toJson()]);

  Future<void> _saveEventList(List<LockEventPayload> events) async {
    if (events.isEmpty) {
      await _store.remove(eventsKey);
      return;
    }
    if (events.length > maxEvents) {
      events.removeRange(0, events.length - maxEvents);
    }
    var encoded = jsonEncode([for (final e in events) e.toJson()]);
    while (utf8.encode(encoded).length > maxBytes && events.length > 1) {
      events.removeAt(0);
      encoded = jsonEncode([for (final e in events) e.toJson()]);
    }
    await _store.setString(eventsKey, encoded);
  }

  Future<void> flush({
    required Future<void> Function(DailySnapshotPayload snapshot) uploadDaily,
    required Future<void> Function(DeviceStatusPayload status) uploadStatus,
    Future<void> Function(List<LocationPoint> points)? uploadLocationPoints,
    Future<void> Function(List<LockEventPayload> events)? uploadEvents,
  }) async {
    final dailyMap = getPendingDaily();
    final days = dailyMap.keys.toList()..sort();
    for (final day in days) {
      final snap = dailyMap[day];
      if (snap == null) continue;
      await uploadDaily(snap);
      dailyMap.remove(day);
      await _saveDailyMap(dailyMap);
    }

    final status = getPendingStatus();
    if (status != null) {
      await uploadStatus(status);
      await _store.remove(statusKey);
    }

    if (uploadLocationPoints != null) {
      final remaining = List<LocationPoint>.from(getPendingLocationPoints());
      while (remaining.isNotEmpty) {
        final end = remaining.length > _locationBatchSize
            ? _locationBatchSize
            : remaining.length;
        final batch = remaining.sublist(0, end);
        await uploadLocationPoints(batch);
        remaining.removeRange(0, end);
        await _saveLocationList(remaining);
      }
    }

    if (uploadEvents != null) {
      final events = List<LockEventPayload>.from(getPendingEvents());
      if (events.isNotEmpty) {
        await uploadEvents(events);
        await _store.remove(eventsKey);
      }
    }
  }
}

import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../onboarding_permissions/data/permission_repository.dart';
import '../data/models/location_point.dart';
import '../domain/location_policy.dart';

const lastHistoryLatKey = 'location_last_hist_lat_v1';
const lastHistoryLngKey = 'location_last_hist_lng_v1';
const lastHistoryAtKey = 'location_last_hist_at_v1';

class LocationTracker {
  LocationTracker({required this.prefs, required this.onHistoryPoint});

  final SharedPreferences prefs;
  final Future<void> Function(LocationPoint point) onHistoryPoint;

  StreamSubscription<Position>? _sub;
  String? _activeChildId;
  LocationPoint? _latestValid;

  LocationPoint? get latestValidPosition => _latestValid;

  Future<void> ensureRunningIfAllowed(String childId) async {
    try {
      final consentIso = prefs.getString(
        DevicePermissionRepository.consentKey(childId),
      );
      if (consentIso == null || consentIso.isEmpty) {
        await stop();
        return;
      }

      final perm = await Geolocator.checkPermission();
      final allowed =
          perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
      if (!allowed) {
        await stop();
        return;
      }

      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        await stop();
        return;
      }

      if (_sub != null && _activeChildId == childId) return;
      await stop();

      _activeChildId = childId;
      final settings = AndroidSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 25,
        intervalDuration: const Duration(seconds: 15),
      );

      _sub = Geolocator.getPositionStream(locationSettings: settings).listen(
        (pos) => _onPosition(childId, pos),
        onError: (_) {
          // Stop safely on stream error; the next 30s sync tick retries.
          stop();
        },
        cancelOnError: true,
      );
    } catch (_) {
      await stop();
    }
  }

  Future<void> _onPosition(String childId, Position pos) async {
    if (!LocationPolicy.isAccuracyAcceptable(pos.accuracy)) return;

    final recordedAt = pos.timestamp.toUtc();
    final point = LocationPoint(
      childId: childId,
      lat: pos.latitude,
      lng: pos.longitude,
      accuracy: pos.accuracy,
      recordedAt: recordedAt,
    );
    _latestValid = point;

    final lastLat = prefs.getDouble(lastHistoryLatKey);
    final lastLng = prefs.getDouble(lastHistoryLngKey);
    final lastAtIso = prefs.getString(lastHistoryAtKey);
    final lastAt = lastAtIso != null
        ? DateTime.tryParse(lastAtIso)?.toUtc()
        : null;

    if (LocationPolicy.shouldRecordHistory(
      lat: point.lat,
      lng: point.lng,
      recordedAt: recordedAt,
      lastLat: lastLat,
      lastLng: lastLng,
      lastRecordedAt: lastAt,
    )) {
      await prefs.setDouble(lastHistoryLatKey, point.lat);
      await prefs.setDouble(lastHistoryLngKey, point.lng);
      await prefs.setString(lastHistoryAtKey, recordedAt.toIso8601String());
      try {
        await onHistoryPoint(point);
      } catch (_) {}
    }
  }

  Future<void> stop() async {
    final sub = _sub;
    _sub = null;
    _activeChildId = null;
    if (sub != null) {
      await sub.cancel();
    }
  }
}

import 'dart:async';

import 'package:safescreen_native/safescreen_native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/date_utils.dart';
import '../../location/data/location_repository.dart';
import '../../location/service/location_tracker.dart';
import '../../lock/data/lock_event_repository.dart';
import '../../lock/service/enforcement_loop.dart';
import '../../lock/service/limits_sync.dart';
import '../../lock/service/usage_tracker.dart';
import '../data/device_status_repository.dart';
import '../data/installed_apps_repository.dart';
import '../data/upload_queue.dart';
import '../data/usage_repository.dart';
import '../domain/sync_policy.dart';
import '../domain/usage_calc.dart';

const monitoringEnabledKey = 'monitoring_enabled_v1';
const monitoringChildIdKey = 'monitoring_child_id_v1';
const lastSyncAtKey = 'monitoring_last_sync_at_v1';
const lastAppsSyncAtKey = 'monitoring_last_apps_sync_at_v1';
const lastAppsCountKey = 'monitoring_last_apps_count_v1';

class ServiceLoop {
  ServiceLoop({
    required NativeApi nativeApi,
    required SharedPreferences prefs,
    SupabaseClient? supabase,
    LocationTracker? locationTracker,
    LimitsSync? limitsSync,
    EnforcementLoop? enforcementLoop,
  }) : _native = nativeApi,
       _prefs = prefs,
       _client = supabase,
       _queue = UploadQueue(PrefsKeyValueStore(prefs)) {
    _locationTracker =
        locationTracker ??
        LocationTracker(
          prefs: prefs,
          onHistoryPoint: _queue.enqueueLocationPoint,
        );
    _limitsSync =
        limitsSync ??
        LimitsSync(
          prefs: prefs,
          client: supabase,
          onLimitsChanged: _triggerImmediateFastCheck,
        );
    final tracker = UsageTracker(
      loadEvents: (startMs, endMs) =>
          _native.getUsageEvents(startMs: startMs, endMs: endMs),
    );
    _enforcement =
        enforcementLoop ??
        EnforcementLoop(
          platform: NativeLockPlatform(_native),
          store: PrefsKeyValueStore(_prefs),
          usageTracker: tracker,
          onLimitReachedEvent: _handleLimitEvent,
        );
  }

  final NativeApi _native;
  final SharedPreferences _prefs;
  final SupabaseClient? _client;
  final UploadQueue _queue;
  late final LocationTracker _locationTracker;
  late final LimitsSync _limitsSync;
  late final EnforcementLoop _enforcement;

  Timer? _fastTimer;
  Timer? _syncTimer;
  bool _running = false;
  bool _fastTickBusy = false;
  bool _syncing = false;
  String? _lastDay;
  Map<String, AppUsageStat> _lastUploadedUsage = {};
  String? _lastFgPkg;
  DateTime? _lastFgSince;

  void start() {
    stop();
    _running = true;
    _scheduleFastTick(Duration.zero);
    _syncTimer = Timer.periodic(
      SyncPolicy.syncLoopInterval,
      (_) => _runSyncTick(),
    );
    _runSyncTick();
  }

  void stop() {
    _running = false;
    _fastTimer?.cancel();
    _fastTimer = null;
    _syncTimer?.cancel();
    _syncTimer = null;
    unawaited(_locationTracker.stop());
    unawaited(_limitsSync.stop());
    unawaited(_enforcement.stop());
  }

  void _triggerImmediateFastCheck() {
    if (!_running || _fastTickBusy) return;
    _fastTimer?.cancel();
    _scheduleFastTick(Duration.zero);
  }

  void _scheduleFastTick(Duration delay) {
    if (!_running) return;
    _fastTimer?.cancel();
    _fastTimer = Timer(delay, _runFastTick);
  }

  Future<void> _runFastTick() async {
    if (!_running || _fastTickBusy) return;
    _fastTickBusy = true;
    var nextDelay = SyncPolicy.fastLoopInterval;
    try {
      await _prefs.reload();
      if (!(_prefs.getBool(monitoringEnabledKey) ?? false)) {
        await _enforcement.stop();
        return;
      }
      final childId =
          _client?.auth.currentUser?.id ??
          _prefs.getString(monitoringChildIdKey);
      if (childId != null && childId.isNotEmpty) {
        nextDelay = await _enforcement.runIteration(childId);
      }
    } catch (_) {
    } finally {
      _fastTickBusy = false;
      if (_running) {
        _scheduleFastTick(nextDelay);
      }
    }
  }

  Future<void> _handleLimitEvent(LockEventPayload event) async {
    final client = _client;
    if (client == null) {
      await _queue.enqueueEvent(event);
      return;
    }
    try {
      await SupabaseLockEventRepository(client).insertEvents([event]);
    } catch (_) {
      await _queue.enqueueEvent(event);
    }
  }

  Future<void> _runSyncTick() async {
    if (_syncing) return;
    _syncing = true;
    try {
      await _prefs.reload();
      if (!(_prefs.getBool(monitoringEnabledKey) ?? false)) return;

      final childId =
          _client?.auth.currentUser?.id ??
          _prefs.getString(monitoringChildIdKey);
      if (childId == null || childId.isEmpty) return;

      final hasAccess = await _native.hasUsageAccess();
      if (!hasAccess) return;

      final now = DateTime.now();
      final dayStart = startOfDay(now);
      final dayStr = _formatDate(dayStart);
      if (_lastDay != dayStr) {
        _lastDay = dayStr;
        _lastUploadedUsage = {};
      }

      String? launcherPkg;
      String? dialerPkg;
      try {
        final sysPkgs = await _native.getSystemPackages();
        launcherPkg = sysPkgs.launcher ?? await _native.getDefaultLauncher();
        dialerPkg = sysPkgs.dialer;
      } catch (_) {
        try {
          launcherPkg = await _native.getDefaultLauncher();
        } catch (_) {}
      }

      final excluded = SyncPolicy.excludedPackages(
        launcherPackage: launcherPkg,
      );
      final installedApps = await _native.getInstalledApps();
      final nameMap = {
        for (final app in installedApps) app.package: app.appName,
      };
      _enforcement.updateMetadata(
        appNames: nameMap,
        launcherPackage: launcherPkg,
        dialerPackage: dialerPkg,
      );

      final events = await _native.getUsageEvents(
        startMs: dayStart.millisecondsSinceEpoch,
        endMs: now.millisecondsSinceEpoch,
      );
      final usage = calculateDailyUsage(
        events: events,
        dayStartMs: dayStart.millisecondsSinceEpoch,
        nowMs: now.millisecondsSinceEpoch,
        excludedPackages: excluded,
      );

      String? rawFg;
      try {
        rawFg = await _native.getForegroundApp();
      } catch (_) {}

      final currentPkg = rawFg != null && !excluded.contains(rawFg)
          ? rawFg
          : usage.currentPackage;
      if (currentPkg != _lastFgPkg) {
        _lastFgPkg = currentPkg;
        _lastFgSince = currentPkg != null
            ? (usage.currentAppSince ?? now.toUtc())
            : null;
      }

      final currentAppName = currentPkg != null
          ? (nameMap[currentPkg] ?? currentPkg)
          : null;

      final battery = await _native.getBatteryLevel();
      final deviceInfo = await _native.getDeviceInfo();
      await _locationTracker.ensureRunningIfAllowed(childId);
      await _limitsSync.ensureStarted(childId);
      final latestLoc = _locationTracker.latestValidPosition;

      final statusPayload = DeviceStatusPayload(
        childId: childId,
        deviceName: deviceInfo.deviceName,
        androidVersion: deviceInfo.androidVersion,
        battery: battery,
        lastSeenIso: now.toUtc().toIso8601String(),
        currentPackage: currentPkg,
        currentAppName: currentAppName,
        currentAppSinceIso: _lastFgSince?.toUtc().toIso8601String(),
        lat: latestLoc?.lat,
        lng: latestLoc?.lng,
        accuracy: latestLoc?.accuracy,
        locAtIso: latestLoc?.recordedAt.toUtc().toIso8601String(),
      );

      final snapshot = DailySnapshotPayload(
        childId: childId,
        day: dayStr,
        totalSeconds: usage.totalSeconds,
        unlocks: usage.unlocks,
        apps: [
          for (final entry in usage.apps.entries)
            UsageRowPayload(
              package: entry.key,
              seconds: entry.value.seconds,
              opens: entry.value.opens,
            ),
        ],
      );

      await _syncOrQueue(
        childId: childId,
        snapshot: snapshot,
        statusPayload: statusPayload,
        currentUsage: usage.apps,
        installedApps: installedApps,
        now: now,
      );
    } catch (_) {
      // Never let a single iteration failure stop the monitoring loop.
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncOrQueue({
    required String childId,
    required DailySnapshotPayload snapshot,
    required DeviceStatusPayload statusPayload,
    required Map<String, AppUsageStat> currentUsage,
    required List<NativeApp> installedApps,
    required DateTime now,
  }) async {
    final client = _client;
    if (client == null) {
      await _queue.enqueueDaily(snapshot);
      await _queue.enqueueStatus(statusPayload);
      return;
    }

    final usageRepo = UsageRepository(client);
    final statusRepo = DeviceStatusRepository(client);
    final locationRepo = SupabaseLocationRepository(client);
    final eventRepo = SupabaseLockEventRepository(client);

    try {
      await _queue.flush(
        uploadDaily: (d) => usageRepo.upsertSnapshot(d),
        uploadStatus: (s) => statusRepo.upsertStatus(s),
        uploadLocationPoints: (pts) => locationRepo.insertPoints(pts),
        uploadEvents: (evs) => eventRepo.insertEvents(evs),
      );

      final changed = SyncPolicy.diffChangedUsage(
        _lastUploadedUsage,
        currentUsage,
      );
      await usageRepo.upsertSnapshot(snapshot, changedOnly: changed);
      await statusRepo.upsertStatus(statusPayload);

      _lastUploadedUsage = Map<String, AppUsageStat>.from(currentUsage);
      await _prefs.setString(lastSyncAtKey, now.toUtc().toIso8601String());

      await _maybeSyncApps(client, childId, installedApps, now);
    } catch (e) {
      await _queue.enqueueDaily(snapshot);
      await _queue.enqueueStatus(statusPayload);
      if (_isAuthFailure(e)) {
        await _tryRecoverPersistedSession(client);
      }
    }
  }

  Future<void> _maybeSyncApps(
    SupabaseClient client,
    String childId,
    List<NativeApp> installedApps,
    DateTime now,
  ) async {
    try {
      final lastIso = _prefs.getString(lastAppsSyncAtKey);
      final lastSyncedAt = lastIso != null ? DateTime.tryParse(lastIso) : null;
      final lastCount = _prefs.getInt(lastAppsCountKey);

      if (!SyncPolicy.shouldSyncInstalledApps(
        lastSyncedAt: lastSyncedAt,
        lastPackageCount: lastCount,
        currentPackageCount: installedApps.length,
        now: now,
      )) {
        return;
      }

      await InstalledAppsRepository(client)
          .syncInstalledApps(childId, installedApps);
      await _prefs.setString(lastAppsSyncAtKey, now.toUtc().toIso8601String());
      await _prefs.setInt(lastAppsCountKey, installedApps.length);
    } catch (_) {}
  }

  bool _isAuthFailure(Object error) {
    if (error is AuthException) return true;
    if (error is PostgrestException) {
      final msg = error.message.toLowerCase();
      return error.code == 'PGRST301' ||
          msg.contains('jwt') ||
          msg.contains('expired') ||
          msg.contains('unauthorized');
    }
    return false;
  }

  Future<void> _tryRecoverPersistedSession(SupabaseClient client) async {
    try {
      await _prefs.reload();
      final persisted = _prefs.getString('supabase.auth.token');
      if (persisted != null && persisted.isNotEmpty) {
        await client.auth.recoverSession(persisted);
      }
    } catch (_) {
      // Retry on the next 30-second tick without signing the user out.
    }
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

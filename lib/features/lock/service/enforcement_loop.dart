import 'dart:convert';

import 'package:safescreen_native/safescreen_native.dart';

import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../monitoring/data/upload_queue.dart';
import '../../monitoring/domain/sync_policy.dart';
import '../data/limits_cache.dart';
import '../data/lock_event_repository.dart';
import '../domain/exempt_apps.dart';
import '../domain/lock_decision.dart';
import 'usage_tracker.dart';

abstract class LockPlatform {
  Future<bool> hasOverlayPermission();
  Future<bool> hasUsageAccess();
  Future<String?> getForegroundApp();
  Future<bool> showLock({
    required String package,
    required String title,
    required String message,
    required String okLabel,
    required String askLabel,
  });
  Future<void> hideLock();
  Future<bool> isLockShowing();
  Future<void> showOverlayMissingNotification();
}

class NativeLockPlatform implements LockPlatform {
  const NativeLockPlatform(this._native);

  static const int overlayNotifId = 889;
  static const String alertsChannelId = 'safescreen_alerts';

  final NativeApi _native;

  @override
  Future<bool> hasOverlayPermission() => _native.hasOverlayPermission();

  @override
  Future<bool> hasUsageAccess() => _native.hasUsageAccess();

  @override
  Future<String?> getForegroundApp() => _native.getForegroundApp();

  @override
  Future<bool> showLock({
    required String package,
    required String title,
    required String message,
    required String okLabel,
    required String askLabel,
  }) => _native.showLock(
    package: package,
    title: title,
    message: message,
    okLabel: okLabel,
    askLabel: askLabel,
  );

  @override
  Future<void> hideLock() => _native.hideLock();

  @override
  Future<bool> isLockShowing() => _native.isLockShowing();

  @override
  Future<void> showOverlayMissingNotification() =>
      _native.showAlertNotification(
        channelId: alertsChannelId,
        channelName: Strings.overlayMissingChannelName,
        channelDesc: Strings.overlayMissingChannelDesc,
        notificationId: overlayNotifId,
        title: Strings.overlayMissingNotifTitle,
        body: Strings.overlayMissingNotifBody,
      );
}

class EnforcementLoop {
  EnforcementLoop({
    required this.platform,
    required KeyValueStore store,
    required this.usageTracker,
    required this.onLimitReachedEvent,
    DateTime Function()? now,
  }) : _store = store,
       _cache = LimitsCache(store),
       _now = now ?? DateTime.now;

  static const String _overlayNotifDayKey = 'overlay_missing_notif_day_v1';
  static const String _sentDayKey = 'limit_event_sent_day_v1';
  static const String _sentKeysKey = 'limit_event_sent_keys_v1';

  final LockPlatform platform;
  final KeyValueStore _store;
  final LimitsCache _cache;
  final UsageTracker usageTracker;
  final Future<void> Function(LockEventPayload event) onLimitReachedEvent;
  final DateTime Function() _now;

  bool _wasLocked = false;
  Map<String, String> _appNames = const {};
  String? _launcherPkg;
  String? _dialerPkg;

  void updateMetadata({
    Map<String, String>? appNames,
    String? launcherPackage,
    String? dialerPackage,
  }) {
    if (appNames != null) _appNames = appNames;
    if (launcherPackage != null) _launcherPkg = launcherPackage;
    if (dialerPackage != null) _dialerPkg = dialerPackage;
  }

  Future<Duration> runIteration(String childId) async {
    try {
      final current = _now();
      final dayKey = formatIsoDate(current);

      final hasOverlay = await platform.hasOverlayPermission();
      if (!hasOverlay) {
        if (_wasLocked || await platform.isLockShowing()) {
          await platform.hideLock();
          _wasLocked = false;
        }
        await _notifyOverlayMissingOncePerDay(dayKey);
        return SyncPolicy.fastLoopInterval;
      }

      if (!await platform.hasUsageAccess()) {
        await _hideIfShown();
        return SyncPolicy.fastLoopInterval;
      }

      final fgPkg = await platform.getForegroundApp();
      final excluded = SyncPolicy.excludedPackages(
        launcherPackage: _launcherPkg,
      );
      final usedSeconds = await usageTracker.secondsUsedToday(
        foregroundPackage: fgPkg,
        excludedPackages: excluded,
      );

      final cached = _cache.read(childId);
      final exempt = <String>{
        ...ExemptApps.fixedExemptPackages,
        if (_launcherPkg != null && _launcherPkg!.isNotEmpty) _launcherPkg!,
        if (_dialerPkg != null && _dialerPkg!.isNotEmpty) _dialerPkg!,
      };

      final decision = LockDecision.decide(
        foregroundPackage: fgPkg,
        nowLocal: current,
        limits: cached.limits,
        usedSecondsToday: usedSeconds,
        exemptPackages: exempt,
      );

      if (decision.shouldLock && decision.package != null) {
        final pkg = decision.package!;
        final limit = decision.limit!;
        final appName = _appNames[pkg] ?? pkg;
        final msg = decision.reason == LockReason.blockedAllDay
            ? Strings.lockMessageBlocked(appName)
            : Strings.lockMessageTimeUp(appName);

        final shown = await platform.showLock(
          package: pkg,
          title: Strings.lockTitle,
          message: msg,
          okLabel: Strings.lockOkButton,
          askLabel: Strings.lockAskMoreTime,
        );
        _wasLocked = shown;

        await _recordEventOncePerDay(
          childId: childId,
          package: pkg,
          appName: appName,
          dailyMinutes: limit.dailyMinutes,
          usedSeconds: usedSeconds,
          dayKey: dayKey,
          now: current,
        );
      } else {
        await _hideIfShown();
      }

      return SyncPolicy.fastLoopIntervalFor(
        foregroundPackage: fgPkg,
        nowLocal: current,
        limits: cached.limits,
        usedSecondsByPackage: usageTracker.snapshotSeconds,
        exemptPackages: exempt,
      );
    } catch (_) {
      // Never crash the service or leave the lock overlay stuck after an error.
      try {
        await _hideIfShown();
      } catch (_) {}
      return SyncPolicy.fastLoopInterval;
    }
  }

  Future<void> stop() async {
    try {
      _wasLocked = false;
      await platform.hideLock();
    } catch (_) {}
  }

  Future<void> _hideIfShown() async {
    if (_wasLocked || await platform.isLockShowing()) {
      await platform.hideLock();
      _wasLocked = false;
    }
  }

  Future<void> _notifyOverlayMissingOncePerDay(String dayKey) async {
    final lastDay = _store.getString(_overlayNotifDayKey);
    if (lastDay == dayKey) return;
    await _store.setString(_overlayNotifDayKey, dayKey);
    await platform.showOverlayMissingNotification();
  }

  Future<void> _recordEventOncePerDay({
    required String childId,
    required String package,
    required String appName,
    required int dailyMinutes,
    required int usedSeconds,
    required String dayKey,
    required DateTime now,
  }) async {
    final dedupeKey = 'limit:$package:$dayKey';
    final storedDay = _store.getString(_sentDayKey);
    final keys = storedDay == dayKey ? _readSentKeys() : <String>{};
    if (keys.contains(dedupeKey)) return;

    keys.add(dedupeKey);
    await _store.setString(_sentDayKey, dayKey);
    await _store.setString(_sentKeysKey, jsonEncode(keys.toList()));

    await onLimitReachedEvent(
      LockEventPayload(
        childId: childId,
        package: package,
        appName: appName,
        minutes: dailyMinutes,
        usedSeconds: usedSeconds,
        dedupeKey: dedupeKey,
        createdAtIso: now.toUtc().toIso8601String(),
      ),
    );
  }

  Set<String> _readSentKeys() {
    final raw = _store.getString(_sentKeysKey);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      return (jsonDecode(raw) as List).whereType<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/lock/data/limits_cache.dart';
import 'package:safescreen/features/lock/data/lock_event_repository.dart';
import 'package:safescreen/features/lock/service/enforcement_loop.dart';
import 'package:safescreen/features/lock/service/usage_tracker.dart';
import 'package:safescreen/features/monitoring/data/upload_queue.dart';
import 'package:safescreen_native/safescreen_native.dart';

class _MemStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  String? getString(String key) => data[key];

  @override
  Future<bool> remove(String key) async {
    data.remove(key);
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    data[key] = value;
    return true;
  }
}

class _FakePlatform implements LockPlatform {
  bool overlay = true;
  bool usageAccess = true;
  String? foreground;
  bool showing = false;
  bool throwOnForeground = false;

  int showLockCalls = 0;
  int hideLockCalls = 0;
  int overlayNotifCalls = 0;
  String? lastMessage;

  @override
  Future<String?> getForegroundApp() async {
    if (throwOnForeground) throw Exception('boom');
    return foreground;
  }

  @override
  Future<bool> hasOverlayPermission() async => overlay;

  @override
  Future<bool> hasUsageAccess() async => usageAccess;

  @override
  Future<void> hideLock() async {
    hideLockCalls++;
    showing = false;
  }

  @override
  Future<bool> isLockShowing() async => showing;

  @override
  Future<bool> showLock({
    required String package,
    required String title,
    required String message,
    required String okLabel,
    required String askLabel,
  }) async {
    showLockCalls++;
    lastMessage = message;
    showing = true;
    return true;
  }

  @override
  Future<void> showOverlayMissingNotification() async {
    overlayNotifCalls++;
  }
}

void main() {
  const childId = 'child-1';
  const chrome = 'com.android.chrome';
  const launcher = 'com.google.android.apps.nexuslauncher';

  late DateTime now;
  late _MemStore store;
  late _FakePlatform platform;
  late LimitsCache cache;
  late List<LockEventPayload> eventsOut;
  late List<NativeUsageEvent> rawUsage;
  late EnforcementLoop loop;

  setUp(() {
    now = DateTime(2026, 6, 1, 14, 0, 0);
    store = _MemStore();
    platform = _FakePlatform();
    cache = LimitsCache(store);
    eventsOut = [];
    rawUsage = [];

    final tracker = UsageTracker(
      now: () => now,
      loadEvents: (_, _) async => rawUsage,
    );
    loop =
        EnforcementLoop(
          platform: platform,
          store: store,
          usageTracker: tracker,
          onLimitReachedEvent: (ev) async => eventsOut.add(ev),
          now: () => now,
        )..updateMetadata(
          appNames: const {chrome: 'Chrome'},
          launcherPackage: launcher,
        );
  });

  test('under limit -> lock repeated -> launcher hide -> reopen lock -> single event/day -> raise limit hides', () async {
    await cache.save(childId, const [
      AppLimit(
        childId: childId,
        package: chrome,
        dailyMinutes: 10,
        days: {1},
        enabled: true,
      ),
    ]);

    // Under limit (5 min)
    platform.foreground = chrome;
    rawUsage = [
      NativeUsageEvent(
        package: chrome,
        type: UsageEventType.resumed,
        timestampMs: now
            .subtract(const Duration(minutes: 5))
            .millisecondsSinceEpoch,
      ),
    ];
    await loop.runIteration(childId);
    expect(platform.showLockCalls, 0);
    expect(eventsOut, isEmpty);

    // At limit (10 min): iteration 1 & 2 call showLock each time, emit 1 event
    now = now.add(const Duration(minutes: 5));
    await loop.runIteration(childId);
    expect(platform.showLockCalls, 1);
    expect(eventsOut.length, 1);
    expect(eventsOut.first.dedupeKey, 'limit:$chrome:2026-06-01');

    now = now.add(const Duration(seconds: 1));
    await loop.runIteration(childId);
    expect(platform.showLockCalls, 2);
    expect(eventsOut.length, 1);

    // Switching to launcher calls hideLock
    platform.foreground = launcher;
    await loop.runIteration(childId);
    expect(platform.hideLockCalls, 1);
    expect(platform.showing, isFalse);

    // Reopening Chrome locks again without duplicating event
    now = now.add(const Duration(seconds: 2));
    platform.foreground = chrome;
    await loop.runIteration(childId);
    expect(platform.showLockCalls, 3);
    expect(eventsOut.length, 1);

    // Parent raises limit to 30m -> hideLock
    await cache.save(childId, const [
      AppLimit(
        childId: childId,
        package: chrome,
        dailyMinutes: 30,
        days: {1},
        enabled: true,
      ),
    ]);
    await loop.runIteration(childId);
    expect(platform.hideLockCalls, 2);
  });

  test('missing overlay permission skips lock, notifies once per day, and exceptions do not crash loop', () async {
    await cache.save(childId, const [
      AppLimit(
        childId: childId,
        package: chrome,
        dailyMinutes: 0,
        days: {1, 2},
        enabled: true,
      ),
    ]);
    platform.foreground = chrome;
    platform.overlay = false;
    platform.showing = true;

    await loop.runIteration(childId);
    await loop.runIteration(childId);
    expect(platform.showLockCalls, 0);
    expect(platform.hideLockCalls, 1);
    expect(platform.overlayNotifCalls, 1);

    // Next day sends notification again
    now = now.add(const Duration(days: 1));
    await loop.runIteration(childId);
    expect(platform.overlayNotifCalls, 2);

    // Exception hides overlay and recovers safely on next iteration
    platform.overlay = true;
    await loop.runIteration(childId);
    expect(platform.showing, isTrue);

    platform.throwOnForeground = true;
    await loop.runIteration(childId);
    expect(platform.showing, isFalse);

    platform.throwOnForeground = false;
    await loop.runIteration(childId);
    expect(platform.showing, isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/monitoring/domain/usage_calc.dart';
import 'package:safescreen_native/safescreen_native.dart';

void main() {
  const dayStart = 1000000;
  int t(int sec) => dayStart + sec * 1000;

  group('calculateDailyUsage', () {
    test('empty event list returns zeros', () {
      final res = calculateDailyUsage(
        events: const [],
        dayStartMs: dayStart,
        nowMs: t(3600),
      );
      expect(res.apps, isEmpty);
      expect(res.totalSeconds, 0);
      expect(res.unlocks, 0);
      expect(res.currentPackage, isNull);
    });

    test('single closed session', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: 'com.youtube',
            type: UsageEventType.resumed,
            timestampMs: t(10),
          ),
          NativeUsageEvent(
            package: 'com.youtube',
            type: UsageEventType.paused,
            timestampMs: t(70),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(100),
      );

      expect(
        res.apps['com.youtube'],
        const AppUsageStat(seconds: 60, opens: 1),
      );
      expect(res.totalSeconds, 60);
      expect(res.currentPackage, isNull);
    });

    test('open session closes at now and sets currentPackage', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: 'com.chrome',
            type: UsageEventType.resumed,
            timestampMs: t(100),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(145),
      );

      expect(res.apps['com.chrome'], const AppUsageStat(seconds: 45, opens: 1));
      expect(res.totalSeconds, 45);
      expect(res.currentPackage, 'com.chrome');
      expect(res.currentAppSince?.millisecondsSinceEpoch, t(100));
    });

    test('two apps alternating closes previous at next resume', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.resumed,
            timestampMs: t(10),
          ),
          NativeUsageEvent(
            package: 'com.b',
            type: UsageEventType.resumed,
            timestampMs: t(40),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.resumed,
            timestampMs: t(90),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.paused,
            timestampMs: t(110),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(120),
      );

      expect(res.apps['com.a'], const AppUsageStat(seconds: 50, opens: 2));
      expect(res.apps['com.b'], const AppUsageStat(seconds: 50, opens: 1));
      expect(res.totalSeconds, 100);
    });

    test('same-package re-resume within 3s is not a new open', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.resumed,
            timestampMs: t(10),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.paused,
            timestampMs: t(20),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.resumed,
            timestampMs: t(22),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.paused,
            timestampMs: t(32),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.resumed,
            timestampMs: t(40),
          ),
          NativeUsageEvent(
            package: 'com.a',
            type: UsageEventType.paused,
            timestampMs: t(50),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(60),
      );

      expect(res.apps['com.a'], const AppUsageStat(seconds: 30, opens: 2));
    });

    test('orphan pause at start counts from dayStartMs', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: 'com.night',
            type: UsageEventType.paused,
            timestampMs: t(120),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(200),
      );

      expect(res.apps['com.night'], const AppUsageStat(seconds: 120, opens: 1));
      expect(res.totalSeconds, 120);
    });

    test('counts unlocks and excludes launcher and systemui', () {
      final res = calculateDailyUsage(
        events: [
          NativeUsageEvent(
            package: '',
            type: UsageEventType.keyguardHidden,
            timestampMs: t(5),
          ),
          NativeUsageEvent(
            package: 'com.android.launcher3',
            type: UsageEventType.resumed,
            timestampMs: t(6),
          ),
          NativeUsageEvent(
            package: 'com.android.systemui',
            type: UsageEventType.resumed,
            timestampMs: t(10),
          ),
          NativeUsageEvent(
            package: 'com.youtube',
            type: UsageEventType.resumed,
            timestampMs: t(15),
          ),
          NativeUsageEvent(
            package: '',
            type: UsageEventType.screenOff,
            timestampMs: t(45),
          ),
          NativeUsageEvent(
            package: '',
            type: UsageEventType.keyguardHidden,
            timestampMs: t(60),
          ),
        ],
        dayStartMs: dayStart,
        nowMs: t(70),
        excludedPackages: {'com.android.launcher3', 'com.android.systemui'},
      );

      expect(res.unlocks, 2);
      expect(res.apps.containsKey('com.android.launcher3'), isFalse);
      expect(res.apps.containsKey('com.android.systemui'), isFalse);
      expect(
        res.apps['com.youtube'],
        const AppUsageStat(seconds: 30, opens: 1),
      );
      expect(res.totalSeconds, 30);
    });
  });
}

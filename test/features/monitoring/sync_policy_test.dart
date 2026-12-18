import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/monitoring/domain/sync_policy.dart';
import 'package:safescreen/features/monitoring/domain/usage_calc.dart';

void main() {
  group('SyncPolicy', () {
    test(
      'shouldSyncInstalledApps returns true when never synced or count changed',
      () {
        final now = DateTime(2026, 12, 1, 12, 0);
        expect(
          SyncPolicy.shouldSyncInstalledApps(
            lastSyncedAt: null,
            lastPackageCount: null,
            currentPackageCount: 10,
            now: now,
          ),
          isTrue,
        );

        expect(
          SyncPolicy.shouldSyncInstalledApps(
            lastSyncedAt: now.subtract(const Duration(minutes: 10)),
            lastPackageCount: 10,
            currentPackageCount: 11,
            now: now,
          ),
          isTrue,
        );

        expect(
          SyncPolicy.shouldSyncInstalledApps(
            lastSyncedAt: now.subtract(const Duration(hours: 2)),
            lastPackageCount: 10,
            currentPackageCount: 10,
            now: now,
          ),
          isFalse,
        );

        expect(
          SyncPolicy.shouldSyncInstalledApps(
            lastSyncedAt: now.subtract(const Duration(hours: 6)),
            lastPackageCount: 10,
            currentPackageCount: 10,
            now: now,
          ),
          isTrue,
        );
      },
    );

    test('diffChangedUsage returns only changed entries', () {
      final prev = {
        'com.a': const AppUsageStat(seconds: 10, opens: 1),
        'com.b': const AppUsageStat(seconds: 20, opens: 1),
      };
      final curr = {
        'com.a': const AppUsageStat(seconds: 10, opens: 1),
        'com.b': const AppUsageStat(seconds: 25, opens: 1),
        'com.c': const AppUsageStat(seconds: 5, opens: 1),
      };

      final diff = SyncPolicy.diffChangedUsage(prev, curr);
      expect(diff.keys, unorderedEquals(['com.b', 'com.c']));
    });

    test(
      'fastLoopIntervalFor switches to 1s when reached or under 10 min left',
      () {
        final monday = DateTime(2026, 6, 1, 14, 0);
        const yt = 'com.google.android.youtube';
        const chrome = 'com.android.chrome';
        const limits = {
          yt: AppLimit(
            childId: 'c-1',
            package: yt,
            dailyMinutes: 30,
            days: {1},
            enabled: true,
          ),
        };

        // Plenty of time left -> 3s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: yt,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 600}, // 20m remaining
            exemptPackages: const {},
          ),
          SyncPolicy.fastLoopInterval,
        );

        // Foreground under 10 minutes left -> 1s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: yt,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 1201}, // 599s remaining
            exemptPackages: const {},
          ),
          SyncPolicy.adaptiveFastLoopInterval,
        );

        // Any active limit reached even when another app is in foreground -> 1s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: chrome,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 1800},
            exemptPackages: const {},
          ),
          SyncPolicy.adaptiveFastLoopInterval,
        );
      },
    );

    test(
      'fastLoopIntervalFor switches to 1s when reached or under 10 min left',
      () {
        final monday = DateTime(2026, 6, 1, 14, 0);
        const yt = 'com.google.android.youtube';
        const chrome = 'com.android.chrome';
        const limits = {
          yt: AppLimit(
            childId: 'c-1',
            package: yt,
            dailyMinutes: 30,
            days: {1},
            enabled: true,
          ),
        };

        // Plenty of time left -> 3s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: yt,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 600}, // 20m remaining
            exemptPackages: const {},
          ),
          SyncPolicy.fastLoopInterval,
        );

        // Foreground under 10 minutes left -> 1s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: yt,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 1201}, // 599s remaining
            exemptPackages: const {},
          ),
          SyncPolicy.adaptiveFastLoopInterval,
        );

        // Any active limit reached even when another app is in foreground -> 1s
        expect(
          SyncPolicy.fastLoopIntervalFor(
            foregroundPackage: chrome,
            nowLocal: monday,
            limits: limits,
            usedSecondsByPackage: const {yt: 1800},
            exemptPackages: const {},
          ),
          SyncPolicy.adaptiveFastLoopInterval,
        );
      },
    );
  });
}

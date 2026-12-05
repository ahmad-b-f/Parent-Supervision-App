import 'package:flutter_test/flutter_test.dart';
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
  });
}

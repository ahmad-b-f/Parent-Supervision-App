import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/features/apps_limits/data/apps_repository.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/apps_limits/data/models/installed_app.dart';
import 'package:safescreen/features/apps_limits/presentation/providers/apps_providers.dart';
import 'package:safescreen/features/dashboard/data/models/usage_item.dart';
import 'package:safescreen/features/lock/data/limits_cache.dart';
import 'package:safescreen/features/lock/domain/exempt_apps.dart';
import 'package:safescreen/features/monitoring/data/upload_queue.dart';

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

void main() {
  group('ExemptApps', () {
    test(
      'exempts SafeScreen, SystemUI, Settings, emergency, launcher, dialer',
      () {
        expect(ExemptApps.isExempt('com.safescreen.safescreen'), isTrue);
        expect(ExemptApps.isExempt('com.android.systemui'), isTrue);
        expect(ExemptApps.isExempt('com.android.settings'), isTrue);
        expect(ExemptApps.isExempt('com.android.emergency'), isTrue);
        expect(ExemptApps.isExempt('com.android.dialer'), isTrue);
        expect(
          ExemptApps.isExempt(
            'com.custom.oem.launcher',
            launcherPackage: 'com.custom.oem.launcher',
          ),
          isTrue,
        );
        expect(
          ExemptApps.isExempt(
            'com.custom.oem.dialer',
            dialerPackage: 'com.custom.oem.dialer',
          ),
          isTrue,
        );
        expect(ExemptApps.isExempt('com.google.android.youtube'), isFalse);
      },
    );
  });

  group('LimitsCache', () {
    test(
      'saves, loads, overwrites, isolates per child, and ignores corrupt data',
      () async {
        final store = _MemStore();
        final cache = LimitsCache(store);

        const yt = AppLimit(
          childId: 'c-1',
          package: 'com.google.android.youtube',
          dailyMinutes: 60,
          days: {1, 2, 3},
          enabled: true,
        );
        const chrome = AppLimit(
          childId: 'c-1',
          package: 'com.android.chrome',
          dailyMinutes: 30,
          days: {1, 5},
          enabled: false,
        );
        const otherChild = AppLimit(
          childId: 'c-2',
          package: 'com.whatsapp',
          dailyMinutes: 45,
          days: {1, 2, 3, 4, 5},
          enabled: true,
        );

        await cache.save('c-1', [yt, chrome, otherChild]);
        var loaded = cache.read('c-1');
        expect(loaded.limits.length, 2);
        expect(loaded.limits['com.google.android.youtube']?.dailyMinutes, 60);
        expect(loaded.limits['com.android.chrome']?.enabled, isFalse);
        expect(cache.read('c-2').limits, isEmpty);

        // Overwrite with only Chrome
        await cache.save('c-1', [chrome]);
        loaded = cache.read('c-1');
        expect(loaded.limits.keys, ['com.android.chrome']);

        // Corrupt JSON is ignored safely
        await store.setString(LimitsCache.keyFor('c-1'), '{not json');
        expect(cache.read('c-1').limits, isEmpty);

        // Wrong version is ignored safely
        await store.setString(
          LimitsCache.keyFor('c-1'),
          '{"version":99,"limits":{}}',
        );
        expect(cache.read('c-1').limits, isEmpty);

        await cache.clear('c-1');
        expect(cache.read('c-1').limits, isEmpty);
      },
    );
  });

  group('Models, repository error mapping, and buildAppEntries', () {
    test('InstalledApp and AppLimit fromMap parse correctly', () {
      final app = InstalledApp.fromMap({
        'child_id': 'c-1',
        'package': 'com.whatsapp',
        'app_name': 'WhatsApp',
        'is_system': false,
      });
      expect(app.appName, 'WhatsApp');
      expect(app.isSystem, isFalse);

      final limit = AppLimit.fromMap({
        'child_id': 'c-1',
        'package': 'com.whatsapp',
        'daily_minutes': 90,
        'days': [1, 3, 5],
        'enabled': true,
      });
      expect(limit.dailyMinutes, 90);
      expect(limit.days, {1, 3, 5});
      expect(limit.enabled, isTrue);
    });

    test('mapAppsLimitsError maps network and AppError properly', () {
      expect(
        mapAppsLimitsError(const SocketException('offline')).message,
        Strings.offlineError,
      );
      expect(mapAppsLimitsError(const AppError('Bad')).message, 'Bad');
      expect(
        mapAppsLimitsError(Exception('unknown')).message,
        Strings.genericError,
      );
    });

    test(
      'buildAppEntries filters exempt/system/search and sorts used first',
      () {
        const apps = [
          InstalledApp(
            childId: 'c-1',
            package: 'com.safescreen.safescreen',
            appName: 'SafeScreen',
            isSystem: false,
          ),
          InstalledApp(
            childId: 'c-1',
            package: 'com.android.camera2',
            appName: 'Camera',
            isSystem: true,
          ),
          InstalledApp(
            childId: 'c-1',
            package: 'com.zeta.unused',
            appName: 'Alpha Unused',
            isSystem: false,
          ),
          InstalledApp(
            childId: 'c-1',
            package: 'com.google.android.youtube',
            appName: 'YouTube',
            isSystem: false,
          ),
        ];
        const usage = [
          UsageItem(
            package: 'com.google.android.youtube',
            appName: 'YouTube',
            seconds: 1200,
            opens: 3,
          ),
        ];

        final list = buildAppEntries(
          apps: apps,
          usage: usage,
          limits: const [],
          query: '',
          filter: AppsFilter.all,
          showSystemApps: false,
        );

        expect(list.map((e) => e.app.appName).toList(), [
          'YouTube',
          'Alpha Unused',
        ]);

        final withSys = buildAppEntries(
          apps: apps,
          usage: usage,
          limits: const [],
          query: 'cam',
          filter: AppsFilter.all,
          showSystemApps: true,
        );
        expect(withSys.map((e) => e.app.appName).toList(), ['Camera']);
      },
    );
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/features/dashboard/data/dashboard_repository.dart';
import 'package:safescreen/features/dashboard/data/models/daily_total.dart';
import 'package:safescreen/features/dashboard/data/models/device_status.dart';

void main() {
  group('Dashboard model mapping', () {
    test('DeviceStatus.fromMap parses full and nullable fields', () {
      final full = DeviceStatus.fromMap({
        'child_id': 'c-1',
        'device_name': 'Pixel 8',
        'android_version': '14',
        'battery': 82,
        'last_seen': '2026-05-14T10:15:00.000Z',
        'current_package': 'com.google.android.youtube',
        'current_app_name': 'YouTube',
        'current_app_since': '2026-05-14T10:03:00.000Z',
      });

      expect(full.childId, 'c-1');
      expect(full.deviceName, 'Pixel 8');
      expect(full.battery, 82);
      expect(full.lastSeen, isNotNull);
      expect(full.currentPackage, 'com.google.android.youtube');
      expect(full.currentAppName, 'YouTube');
      expect(full.currentAppSince, isNotNull);

      final minimal = DeviceStatus.fromMap({'child_id': 'c-2'});
      expect(minimal.childId, 'c-2');
      expect(minimal.lastSeen, isNull);
      expect(minimal.currentPackage, isNull);
    });

    test('DailyTotal.fromMap parses ISO day and totals', () {
      final total = DailyTotal.fromMap({
        'day': '2026-05-14',
        'total_seconds': 4500,
        'unlocks': 19,
      });

      expect(total.day, DateTime(2026, 5, 14));
      expect(total.totalSeconds, 4500);
      expect(total.unlocks, 19);
    });
  });

  group('joinUsageWithApps', () {
    test('joins installed app names, falls back for unknown, and sorts', () {
      final items = joinUsageWithApps(
        usageRows: [
          {'package': 'com.unknown.study_helper', 'seconds': 900, 'opens': 3},
          {
            'package': 'com.google.android.youtube',
            'seconds': 2400,
            'opens': 7,
          },
          {'package': 'com.whatsapp', 'seconds': 600, 'opens': 12},
        ],
        appRows: [
          {'package': 'com.google.android.youtube', 'app_name': 'YouTube'},
          {'package': 'com.whatsapp', 'app_name': '   '},
        ],
      );

      expect(items.length, 3);
      expect(items[0].package, 'com.google.android.youtube');
      expect(items[0].appName, 'YouTube');
      expect(items[0].seconds, 2400);
      expect(items[1].package, 'com.unknown.study_helper');
      expect(items[1].appName, 'Study Helper');
      expect(items[2].package, 'com.whatsapp');
      expect(items[2].appName, 'Whatsapp');
    });
  });

  group('mapDashboardError', () {
    test('maps SocketException and network messages to offlineError', () {
      expect(
        mapDashboardError(const SocketException('Failed host lookup')).message,
        Strings.offlineError,
      );
      expect(
        mapDashboardError(Exception('Network connection lost')).message,
        Strings.offlineError,
      );
      expect(mapDashboardError(const AppError('Custom')).message, 'Custom');
      expect(
        mapDashboardError(Exception('boom')).message,
        Strings.genericError,
      );
    });
  });
}

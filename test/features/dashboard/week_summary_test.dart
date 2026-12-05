import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/utils/time_format.dart';
import 'package:safescreen/features/dashboard/data/models/daily_total.dart';
import 'package:safescreen/features/dashboard/data/models/usage_item.dart';
import 'package:safescreen/features/dashboard/domain/week_summary.dart';

void main() {
  final today = DateTime(2026, 5, 14, 15, 30);

  group('buildWeekSummary', () {
    test('always returns 7 days ending today with missing days zeroed', () {
      final totals = [
        DailyTotal(day: DateTime(2026, 5, 10), totalSeconds: 3600, unlocks: 12),
        DailyTotal(day: DateTime(2026, 5, 14), totalSeconds: 5400, unlocks: 20),
      ];

      final summary = buildWeekSummary(totals: totals, today: today);

      expect(summary.days.length, 7);
      expect(summary.days.first.day, DateTime(2026, 5, 8));
      expect(summary.days.last.day, DateTime(2026, 5, 14));
      expect(summary.days.where((d) => d.isToday).length, 1);
      expect(summary.days.last.isToday, isTrue);
      expect(summary.days[0].totalSeconds, 0);
      expect(summary.days[0].hasData, isFalse);
      expect(summary.days[2].totalSeconds, 3600);
      expect(summary.days[2].hasData, isTrue);
      expect(summary.todaySeconds, 5400);
      expect(summary.maxSeconds, 5400);
      expect(summary.diffVsYesterdaySeconds, isNull);
    });

    test('calculates positive, negative, and zero diff vs yesterday', () {
      final yesterday = DateTime(2026, 5, 13);

      final more = buildWeekSummary(
        totals: [
          DailyTotal(day: yesterday, totalSeconds: 1800, unlocks: 5),
          DailyTotal(day: today, totalSeconds: 4080, unlocks: 8),
        ],
        today: today,
      );
      expect(more.diffVsYesterdaySeconds, 2280);
      expect(
        formatDiffMinutes(more.diffVsYesterdaySeconds!),
        '+38 min vs yesterday',
      );

      final less = buildWeekSummary(
        totals: [
          DailyTotal(day: yesterday, totalSeconds: 3000, unlocks: 5),
          DailyTotal(day: today, totalSeconds: 2280, unlocks: 8),
        ],
        today: today,
      );
      expect(less.diffVsYesterdaySeconds, -720);
      expect(
        formatDiffMinutes(less.diffVsYesterdaySeconds!),
        '-12 min vs yesterday',
      );

      final same = buildWeekSummary(
        totals: [
          DailyTotal(day: yesterday, totalSeconds: 1200, unlocks: 5),
          DailyTotal(day: today, totalSeconds: 1200, unlocks: 5),
        ],
        today: today,
      );
      expect(same.diffVsYesterdaySeconds, 0);
      expect(
        formatDiffMinutes(same.diffVsYesterdaySeconds!),
        Strings.diffSameAsYesterday,
      );
    });

    test('applies todaySecondsOverride to today bar and diff', () {
      final summary = buildWeekSummary(
        totals: [
          DailyTotal(
            day: DateTime(2026, 5, 13),
            totalSeconds: 1800,
            unlocks: 4,
          ),
        ],
        today: today,
        todaySecondsOverride: 2400,
      );

      expect(summary.todaySeconds, 2400);
      expect(summary.days.last.hasData, isTrue);
      expect(summary.diffVsYesterdaySeconds, 600);
      expect(summary.maxSeconds, 2400);
    });
  });

  group('topAppsWithShare', () {
    test(
      'filters zero usage, sorts descending, limits, and scales to top app',
      () {
        const items = [
          UsageItem(package: 'com.a', appName: 'Alpha', seconds: 600, opens: 2),
          UsageItem(package: 'com.b', appName: 'Beta', seconds: 1200, opens: 5),
          UsageItem(package: 'com.z', appName: 'Zero', seconds: 0, opens: 0),
          UsageItem(package: 'com.c', appName: 'Gamma', seconds: 300, opens: 1),
          UsageItem(package: 'com.d', appName: 'Delta', seconds: 100, opens: 1),
        ];

        final ranked = topAppsWithShare(items, limit: 3);

        expect(ranked.length, 3);
        expect(ranked[0].item.package, 'com.b');
        expect(ranked[0].share, 1.0);
        expect(ranked[1].item.package, 'com.a');
        expect(ranked[1].share, 0.5);
        expect(ranked[2].item.package, 'com.c');
        expect(ranked[2].share, 0.25);
      },
    );

    test('returns empty list when no app has positive seconds', () {
      const items = [
        UsageItem(package: 'com.z', appName: 'Zero', seconds: 0, opens: 0),
      ];
      expect(topAppsWithShare(items), isEmpty);
    });
  });

  group('isDeviceOnline and time formatting helpers', () {
    final now = DateTime(2026, 5, 14, 12, 0, 0);

    test('online threshold is 90 seconds', () {
      expect(isDeviceOnline(null, now: now), isFalse);
      expect(isDeviceOnline(now, now: now), isTrue);
      expect(
        isDeviceOnline(now.subtract(const Duration(seconds: 90)), now: now),
        isTrue,
      );
      expect(
        isDeviceOnline(now.subtract(const Duration(seconds: 91)), now: now),
        isFalse,
      );
    });

    test('formatLastSeen handles null, seconds, minutes, hours, days', () {
      expect(formatLastSeen(null, now: now), Strings.neverSeen);
      expect(
        formatLastSeen(now.subtract(const Duration(seconds: 20)), now: now),
        Strings.lastSeenJustNow,
      );
      expect(
        formatLastSeen(now.subtract(const Duration(minutes: 4)), now: now),
        'Last seen 4 min ago',
      );
      expect(
        formatLastSeen(now.subtract(const Duration(hours: 2)), now: now),
        'Last seen 2 h ago',
      );
      expect(
        formatLastSeen(now.subtract(const Duration(days: 3)), now: now),
        'Last seen 3 d ago',
      );
    });

    test('formatOpenFor handles under 1 min, minutes, and hours', () {
      expect(
        formatOpenFor(now.subtract(const Duration(seconds: 40)), now: now),
        Strings.openForLessThanMin,
      );
      expect(
        formatOpenFor(now.subtract(const Duration(minutes: 14)), now: now),
        'for 14 min',
      );
      expect(
        formatOpenFor(now.subtract(const Duration(minutes: 75)), now: now),
        'for 1h 15m',
      );
    });

    test('readablePackageName builds friendly fallback label', () {
      expect(readablePackageName('com.google.android.youtube'), 'Youtube');
      expect(readablePackageName('com.example.my_app'), 'My App');
      expect(readablePackageName(''), '');
    });
  });
}

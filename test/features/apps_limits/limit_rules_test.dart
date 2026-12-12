import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/apps_limits/domain/limit_rules.dart';

void main() {
  // 2026-06-01 is a Monday (weekday = 1).
  final monday = DateTime(2026, 6, 1, 14, 0);

  AppLimit makeLimit({
    int dailyMinutes = 15,
    Set<int> days = const {1, 2, 3, 4, 5, 6, 7},
    bool enabled = true,
  }) {
    return AppLimit(
      childId: 'c-1',
      package: 'com.google.android.youtube',
      dailyMinutes: dailyMinutes,
      days: days,
      enabled: enabled,
    );
  }

  group('isActiveToday across weekdays', () {
    test('checks every weekday 1 to 7 and excluded days', () {
      for (var w = 1; w <= 7; w++) {
        final day = monday.add(Duration(days: w - 1));
        expect(day.weekday, w);

        expect(LimitRules.isActiveToday(makeLimit(days: {w}), day), isTrue);

        final otherDays = {1, 2, 3, 4, 5, 6, 7}..remove(w);
        expect(
          LimitRules.isActiveToday(makeLimit(days: otherDays), day),
          isFalse,
        );
      }

      expect(
        LimitRules.isActiveToday(makeLimit(enabled: false), monday),
        isFalse,
      );
    });
  });

  group('remainingSeconds and isLocked', () {
    test(
      'equal is locked, one second less is not, 0 minutes locks at once',
      () {
        final limit = makeLimit(dailyMinutes: 15);

        expect(LimitRules.remainingSeconds(limit, 0), 900);
        expect(LimitRules.remainingSeconds(limit, 899), 1);
        expect(LimitRules.remainingSeconds(limit, 900), 0);
        expect(LimitRules.remainingSeconds(limit, 1200), 0);

        expect(LimitRules.isLocked(limit, 899, monday), isFalse);
        expect(LimitRules.isLocked(limit, 900, monday), isTrue);
        expect(LimitRules.isLocked(limit, 901, monday), isTrue);

        final blocked = makeLimit(dailyMinutes: 0);
        expect(LimitRules.remainingSeconds(blocked, 0), 0);
        expect(LimitRules.isLocked(blocked, 0, monday), isTrue);

        final disabled = makeLimit(dailyMinutes: 0, enabled: false);
        expect(LimitRules.isLocked(disabled, 9999, monday), isFalse);

        final excludedDay = makeLimit(dailyMinutes: 0, days: const {2, 3});
        expect(LimitRules.isLocked(excludedDay, 9999, monday), isFalse);
      },
    );
  });

  group('usageLevel', () {
    test('matches ok, near (>=90%), and over (>=100%) thresholds', () {
      final limit = makeLimit(dailyMinutes: 100); // 6000 seconds

      expect(LimitRules.usageLevel(limit, 5340), UsageLevel.ok); // 89%
      expect(LimitRules.usageLevel(limit, 5400), UsageLevel.near); // 90%
      expect(LimitRules.usageLevel(limit, 5940), UsageLevel.near); // 99%
      expect(LimitRules.usageLevel(limit, 6000), UsageLevel.over); // 100%
      expect(LimitRules.usageLevel(limit, 7200), UsageLevel.over); // 120%

      expect(
        LimitRules.usageLevel(makeLimit(dailyMinutes: 0), 0),
        UsageLevel.over,
      );
    });
  });
}

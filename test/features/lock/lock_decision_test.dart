import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/lock/domain/lock_decision.dart';

void main() {
  final monday = DateTime(2026, 6, 1, 15, 0);
  const pkg = 'com.google.android.youtube';
  const exempt = {'com.safescreen.safescreen', 'com.android.settings'};

  AppLimit limit({
    int dailyMinutes = 15,
    Set<int> days = const {1, 2, 3, 4, 5},
    bool enabled = true,
  }) => AppLimit(
    childId: 'c-1',
    package: pkg,
    dailyMinutes: dailyMinutes,
    days: days,
    enabled: enabled,
  );

  group('LockDecision.decide', () {
    test('returns none for null/empty foreground or exempt package', () {
      final limits = {pkg: limit(dailyMinutes: 0)};

      expect(
        LockDecision.decide(
          foregroundPackage: null,
          nowLocal: monday,
          limits: limits,
          usedSecondsToday: 9999,
          exemptPackages: exempt,
        ).shouldLock,
        isFalse,
      );
      expect(
        LockDecision.decide(
          foregroundPackage: '',
          nowLocal: monday,
          limits: limits,
          usedSecondsToday: 9999,
          exemptPackages: exempt,
        ).shouldLock,
        isFalse,
      );
      expect(
        LockDecision.decide(
          foregroundPackage: 'com.safescreen.safescreen',
          nowLocal: monday,
          limits: {
            'com.safescreen.safescreen': const AppLimit(
              childId: 'c-1',
              package: 'com.safescreen.safescreen',
              dailyMinutes: 0,
              days: {1},
              enabled: true,
            ),
          },
          usedSecondsToday: 9999,
          exemptPackages: exempt,
        ).shouldLock,
        isFalse,
      );
      expect(
        LockDecision.decide(
          foregroundPackage: 'com.android.settings',
          nowLocal: monday,
          limits: limits,
          usedSecondsToday: 9999,
          exemptPackages: exempt,
        ).shouldLock,
        isFalse,
      );
    });

    test(
      'returns none when no limit, disabled, inactive day, or time left',
      () {
        expect(
          LockDecision.decide(
            foregroundPackage: pkg,
            nowLocal: monday,
            limits: const {},
            usedSecondsToday: 9999,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );
        expect(
          LockDecision.decide(
            foregroundPackage: pkg,
            nowLocal: monday,
            limits: {pkg: limit(enabled: false)},
            usedSecondsToday: 9999,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );
        expect(
          LockDecision.decide(
            foregroundPackage: pkg,
            nowLocal: monday,
            limits: {
              pkg: limit(days: {2, 3}),
            },
            usedSecondsToday: 9999,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );
        expect(
          LockDecision.decide(
            foregroundPackage: pkg,
            nowLocal: monday,
            limits: {pkg: limit(dailyMinutes: 15)},
            usedSecondsToday: 899,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );
      },
    );

    test(
      'locks at exact limit, 0 minutes, and unlocks on package change or raise',
      () {
        final atLimit = LockDecision.decide(
          foregroundPackage: pkg,
          nowLocal: monday,
          limits: {pkg: limit(dailyMinutes: 15)},
          usedSecondsToday: 900,
          exemptPackages: exempt,
        );
        expect(atLimit.shouldLock, isTrue);
        expect(atLimit.reason, LockReason.limitReached);
        expect(atLimit.package, pkg);

        final blocked = LockDecision.decide(
          foregroundPackage: pkg,
          nowLocal: monday,
          limits: {pkg: limit(dailyMinutes: 0)},
          usedSecondsToday: 0,
          exemptPackages: exempt,
        );
        expect(blocked.shouldLock, isTrue);
        expect(blocked.reason, LockReason.blockedAllDay);

        // Switching to another un-limited package unlocks
        expect(
          LockDecision.decide(
            foregroundPackage: 'com.other.app',
            nowLocal: monday,
            limits: {pkg: limit(dailyMinutes: 15)},
            usedSecondsToday: 0,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );

        // Raising limit while locked unlocks
        expect(
          LockDecision.decide(
            foregroundPackage: pkg,
            nowLocal: monday,
            limits: {pkg: limit(dailyMinutes: 30)},
            usedSecondsToday: 900,
            exemptPackages: exempt,
          ).shouldLock,
          isFalse,
        );
      },
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/onboarding_permissions/domain/permission_state.dart';

void main() {
  group('PermissionState', () {
    test('requiredComplete needs consent, usageAccess, and notification', () {
      const base = PermissionState.empty();
      expect(base.requiredComplete, isFalse);
      expect(base.setupComplete, isFalse);

      final onlyConsent = base.copyWith(consentGiven: true);
      expect(onlyConsent.requiredComplete, isFalse);

      final reqDone = base.copyWith(
        consentGiven: true,
        usageAccess: true,
        notification: PermissionGrantStatus.granted,
      );
      expect(reqDone.requiredComplete, isTrue);
      expect(reqDone.setupComplete, isFalse);

      final allDone = reqDone.copyWith(wizardCompleted: true);
      expect(allDone.setupComplete, isTrue);
      expect(allDone.missingOptionalSteps, [
        SetupStep.overlay,
        SetupStep.location,
        SetupStep.battery,
      ]);
    });

    test(
      'missingOptionalSteps shrinks as optional permissions are granted',
      () {
        final partial = const PermissionState.empty().copyWith(
          overlay: PermissionGrantStatus.granted,
          locationWhenInUse: PermissionGrantStatus.granted,
          locationAlways: PermissionGrantStatus.granted,
        );

        expect(partial.missingOptionalSteps, [SetupStep.battery]);
      },
    );
  });
}

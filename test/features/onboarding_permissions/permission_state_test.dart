import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/onboarding_permissions/domain/permission_state.dart';

void main() {
  group('PermissionState', () {
    test(
      'requiredComplete needs consent, usageAccess, notification, and overlay',
      () {
        const base = PermissionState.empty();
        expect(base.requiredComplete, isFalse);
        expect(base.setupComplete, isFalse);

        final withoutOverlay = base.copyWith(
          consentGiven: true,
          usageAccess: true,
          notification: PermissionGrantStatus.granted,
          wizardCompleted: true,
        );
        expect(withoutOverlay.requiredComplete, isFalse);
        expect(withoutOverlay.setupComplete, isFalse);

        final reqDone = withoutOverlay.copyWith(
          overlay: PermissionGrantStatus.granted,
        );
        expect(reqDone.requiredComplete, isTrue);
        expect(reqDone.setupComplete, isTrue);
        expect(reqDone.missingOptionalSteps, [
          SetupStep.location,
          SetupStep.battery,
        ]);
      },
    );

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

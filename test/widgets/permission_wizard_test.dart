import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/router/routes.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/features/auth/presentation/providers/auth_providers.dart';
import 'package:safescreen/features/monitoring/service/background_service.dart';
import 'package:safescreen/features/onboarding_permissions/data/permission_repository.dart';
import 'package:safescreen/features/onboarding_permissions/domain/permission_state.dart';
import 'package:safescreen/features/onboarding_permissions/presentation/providers/permission_providers.dart';
import 'package:safescreen/features/onboarding_permissions/presentation/screens/setup_wizard_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakePermissionRepository implements PermissionRepository {
  PermissionState current = const PermissionState.empty();

  PermissionGrantStatus nextOverlay = PermissionGrantStatus.granted;
  PermissionGrantStatus nextLocationWhenInUse = PermissionGrantStatus.granted;
  PermissionGrantStatus nextLocationAlways = PermissionGrantStatus.granted;
  PermissionGrantStatus nextNotification = PermissionGrantStatus.granted;
  PermissionGrantStatus nextBattery = PermissionGrantStatus.granted;
  bool openedSettings = false;

  @override
  Future<PermissionState> loadState(String childId) async => current;

  @override
  Future<void> saveConsent(String childId, DateTime at) async {
    current = current.copyWith(consentGiven: true, consentAt: at);
  }

  @override
  Future<void> markWizardCompleted(String childId) async {
    current = current.copyWith(wizardCompleted: true);
  }

  @override
  Future<void> openUsageAccessSettings() async {
    openedSettings = true;
  }

  @override
  Future<PermissionGrantStatus> requestOverlay() async {
    current = current.copyWith(overlay: nextOverlay);
    return nextOverlay;
  }

  @override
  Future<PermissionGrantStatus> requestLocationWhenInUse() async {
    current = current.copyWith(locationWhenInUse: nextLocationWhenInUse);
    return nextLocationWhenInUse;
  }

  @override
  Future<PermissionGrantStatus> requestLocationAlways() async {
    current = current.copyWith(locationAlways: nextLocationAlways);
    return nextLocationAlways;
  }

  @override
  Future<PermissionGrantStatus> requestNotification() async {
    current = current.copyWith(notification: nextNotification);
    return nextNotification;
  }

  @override
  Future<PermissionGrantStatus> requestBatteryExemption() async {
    current = current.copyWith(batteryExemption: nextBattery);
    return nextBattery;
  }

  @override
  Future<bool> openAppSettings() async {
    openedSettings = true;
    return true;
  }
}

class FakeBackgroundServiceController implements BackgroundServiceController {
  bool started = false;

  @override
  Future<void> ensureStarted(String childId) async {
    started = true;
  }

  @override
  Future<bool> isRunning() async => started;

  @override
  Future<void> stop() async {
    started = false;
  }
}

void main() {
  late FakePermissionRepository fakeRepo;
  late FakeBackgroundServiceController fakeService;

  final mockSession = Session(
    accessToken: 'token',
    tokenType: 'bearer',
    user: const User(
      id: 'child-1',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-01-01',
    ),
  );

  setUp(() {
    fakeRepo = FakePermissionRepository();
    fakeService = FakeBackgroundServiceController();
  });

  Widget createSubject({
    SetupStep? initialStep,
    double width = 411,
    double textScale = 1.0,
  }) {
    final router = GoRouter(
      initialLocation: Routes.childSetup,
      routes: [
        GoRoute(
          path: Routes.childSetup,
          builder: (context, state) =>
              SetupWizardScreen(initialStep: initialStep),
        ),
        GoRoute(
          path: Routes.childHome,
          builder: (context, state) => const Scaffold(body: Text('Child Home')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        currentSessionProvider.overrideWithValue(mockSession),
        permissionRepositoryProvider.overrideWithValue(fakeRepo),
        backgroundServiceControllerProvider.overrideWithValue(fakeService),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }

  Future<void> setSize(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'wizard advances through required and optional steps to Child Home',
    (tester) async {
      await setSize(tester, 411);
      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      // Step 1: Consent (no Not now button)
      expect(find.text(Strings.consentTitle), findsOneWidget);
      expect(find.text(Strings.notNow), findsNothing);
      final agreeBtn = find.text(Strings.consentAgreeButton);
      await tester.ensureVisible(agreeBtn);
      await tester.tap(agreeBtn);
      await tester.pumpAndSettle();

      // Step 2: Usage Access (required, no Not now button)
      expect(find.text(Strings.usageAccessTitle), findsOneWidget);
      expect(find.text(Strings.notNow), findsNothing);
      fakeRepo.current = fakeRepo.current.copyWith(usageAccess: true);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SetupWizardScreen)),
      );
      await container.read(permissionStateProvider.notifier).refresh();
      await tester.pumpAndSettle();

      // Step 3: Overlay (required, no Not now)
      expect(find.text(Strings.overlayTitle), findsOneWidget);
      expect(find.text(Strings.notNow), findsNothing);
      await tester.tap(
        find.widgetWithText(ElevatedButton, Strings.overlayButton),
      );
      await tester.pumpAndSettle();

      // Step 4: Location (optional, has Not now)
      expect(find.text(Strings.locationTitle), findsOneWidget);
      expect(find.text(Strings.locationWhenInUseButton), findsOneWidget);
      await tester.tap(find.text(Strings.locationWhenInUseButton));
      await tester.pumpAndSettle();
      expect(find.text(Strings.locationAlwaysButton), findsOneWidget);
      await tester.tap(find.text(Strings.notNow));
      await tester.pumpAndSettle();

      // Step 5: Notifications (required, no Not now)
      expect(find.text(Strings.notificationTitle), findsAtLeastNWidgets(1));
      expect(find.text(Strings.notNow), findsNothing);
      await tester.tap(
        find.widgetWithText(ElevatedButton, Strings.notificationButton),
      );
      await tester.pumpAndSettle();

      // Step 6: Battery (optional, has Not now)
      expect(find.text(Strings.batteryTitle), findsOneWidget);
      expect(find.text(Strings.notNow), findsOneWidget);
      await tester.tap(find.text(Strings.notNow));
      await tester.pumpAndSettle();

      expect(fakeService.started, isTrue);
      expect(find.text('Child Home'), findsOneWidget);
    },
  );

  testWidgets('permanently denied shows Open app settings', (tester) async {
    await setSize(tester, 411);
    fakeRepo.current = fakeRepo.current.copyWith(
      consentGiven: true,
      usageAccess: true,
      overlay: PermissionGrantStatus.permanentlyDenied,
    );

    await tester.pumpWidget(createSubject());
    await tester.pumpAndSettle();

    expect(find.text(Strings.overlayTitle), findsOneWidget);
    expect(find.text(Strings.permissionPermanentlyDenied), findsOneWidget);
    expect(find.text(Strings.openAppSettings), findsOneWidget);

    await tester.tap(find.text(Strings.openAppSettings));
    await tester.pumpAndSettle();
    expect(fakeRepo.openedSettings, isTrue);
  });

  testWidgets(
    'consent screen renders without overflow at 320 dp and 1.3 scale',
    (tester) async {
      await setSize(tester, 320);
      await tester.pumpWidget(createSubject(width: 320, textScale: 1.3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}

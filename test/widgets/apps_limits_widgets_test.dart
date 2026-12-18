import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/core/theme/app_colors.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/core/widgets/day_circles.dart';
import 'package:safescreen/features/apps_limits/data/limits_repository.dart';
import 'package:safescreen/features/apps_limits/data/models/app_limit.dart';
import 'package:safescreen/features/apps_limits/data/models/installed_app.dart';
import 'package:safescreen/features/apps_limits/presentation/providers/apps_providers.dart';
import 'package:safescreen/features/apps_limits/presentation/screens/apps_screen.dart';
import 'package:safescreen/features/apps_limits/presentation/screens/limit_editor_screen.dart';
import 'package:safescreen/features/apps_limits/presentation/widgets/child_limits_section.dart';
import 'package:safescreen/features/dashboard/data/models/usage_item.dart';
import 'package:safescreen/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
import 'package:safescreen/features/pairing/presentation/providers/pairing_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLimitsRepository implements LimitsRepository {
  AppLimit? lastSaved;

  @override
  Future<void> deleteLimit({
    required String childId,
    required String package,
  }) async {}

  @override
  Future<List<AppLimit>> getLimits(String childId) async => const [];

  @override
  Future<void> setEnabled({
    required String childId,
    required String package,
    required bool enabled,
  }) async {}

  @override
  Future<AppLimit> upsertLimit(AppLimit limit) async {
    lastSaved = limit;
    return limit;
  }

  @override
  Stream<List<AppLimit>> watchLimits(String childId) => Stream.value(const []);
}

void main() {
  final fixedMonday = DateTime(2026, 6, 1, 14, 0);
  final child = Link(
    id: 'l-1',
    parentId: 'p-1',
    childId: 'c-1',
    parentName: 'Parent',
    childName: 'Amina',
    createdAt: fixedMonday,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setSize(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget wrapScreen(
    Widget screen, {
    required List<dynamic> overrides,
    double width = 411,
    double textScale = 1.3,
  }) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        clockProvider.overrideWithValue(() => fixedMonday),
        ...overrides.cast(),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: screen,
        ),
      ),
    );
  }

  group('AppsScreen states', () {
    testWidgets('loading, waiting, error states render cleanly', (
      tester,
    ) async {
      final loadingCompleter = Completer<List<InstalledApp>>();

      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapScreen(
          const AppsScreen(),
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            installedAppsProvider('c-1')
                .overrideWith((ref) => loadingCompleter.future),
            appLimitsProvider('c-1')
                .overrideWith((ref) => Stream.value(const [])),
            todayUsageProvider('c-1').overrideWith((ref) async => const []),
          ],
        ),
      );
      await tester.pump();
      expect(find.text(Strings.appsWaitingTitle), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapScreen(
          const AppsScreen(),
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            installedAppsProvider('c-1').overrideWith((ref) async => const []),
            appLimitsProvider('c-1')
                .overrideWith((ref) => Stream.value(const [])),
            todayUsageProvider('c-1').overrideWith((ref) async => const []),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Strings.appsWaitingBody('Amina')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapScreen(
          const AppsScreen(),
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            installedAppsProvider('c-1').overrideWith(
              (ref) async => throw const AppError(Strings.offlineError),
            ),
            appLimitsProvider('c-1')
                .overrideWith((ref) => Stream.value(const [])),
            todayUsageProvider('c-1').overrideWith((ref) async => const []),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Strings.offlineError), findsOneWidget);
      expect(find.text(Strings.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'lists apps, filters by search/chips/system toggle at 320 & 411',
      (tester) async {
        const apps = [
          InstalledApp(
            childId: 'c-1',
            package: 'com.google.android.youtube',
            appName: 'YouTube',
            isSystem: false,
          ),
          InstalledApp(
            childId: 'c-1',
            package: 'com.whatsapp',
            appName: 'WhatsApp',
            isSystem: false,
          ),
          InstalledApp(
            childId: 'c-1',
            package: 'com.android.camera2',
            appName: 'Camera',
            isSystem: true,
          ),
        ];
        const limits = [
          AppLimit(
            childId: 'c-1',
            package: 'com.google.android.youtube',
            dailyMinutes: 90,
            days: {1, 2, 3, 4, 5, 6, 7},
            enabled: true,
          ),
        ];
        const usage = [
          UsageItem(
            package: 'com.google.android.youtube',
            appName: 'YouTube',
            seconds: 3120, // 52m
            opens: 4,
          ),
          UsageItem(
            package: 'com.whatsapp',
            appName: 'WhatsApp',
            seconds: 720, // 12m
            opens: 6,
          ),
        ];

        for (final width in [320.0, 411.0]) {
          await setSize(tester, width);
          await tester.pumpWidget(
            wrapScreen(
              const AppsScreen(),
              width: width,
              overrides: [
                linksProvider.overrideWith((ref) => Stream.value([child])),
                installedAppsProvider('c-1').overrideWith((ref) async => apps),
                appLimitsProvider('c-1')
                    .overrideWith((ref) => Stream.value(limits)),
                todayUsageProvider('c-1').overrideWith((ref) async => usage),
              ],
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('YouTube'), findsOneWidget);
          expect(find.text('Used 52m, limit 1h 30m'), findsOneWidget);
          expect(find.text('WhatsApp'), findsOneWidget);
          expect(find.text('Used 12m, no limit'), findsOneWidget);
          expect(find.text('Camera'), findsNothing);
          expect(tester.takeException(), isNull);
        }

        // Filter With limits
        await tester.tap(find.text(Strings.appsFilterWithLimits));
        await tester.pumpAndSettle();
        expect(find.text('YouTube'), findsOneWidget);
        expect(find.text('WhatsApp'), findsNothing);

        // Reset to All and search missing app
        await tester.tap(find.text(Strings.appsFilterAll));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'doesnotexist');
        await tester.pumpAndSettle();
        expect(find.text(Strings.appsNoMatchesTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('LimitEditorScreen', () {
    testWidgets(
      'stepper bounds 15m..12h, Block all day, min 1 day, dark banner',
      (tester) async {
        final fakeRepo = _FakeLimitsRepository();
        await setSize(tester, 320);

        await tester.pumpWidget(
          wrapScreen(
            const LimitEditorScreen(
              args: LimitEditorArgs(
                childId: 'c-1',
                childName: 'Amina',
                package: 'com.google.android.youtube',
                appName: 'YouTube',
                usedSeconds: 900,
                initialLimit: AppLimit(
                  childId: 'c-1',
                  package: 'com.google.android.youtube',
                  dailyMinutes: 15,
                  days: {1},
                  enabled: true,
                ),
              ),
            ),
            width: 320,
            overrides: [limitsRepositoryProvider.overrideWithValue(fakeRepo)],
          ),
        );
        await tester.pumpAndSettle();

        // At 15m, minus does not drop below 15m
        expect(find.text('15m'), findsOneWidget);
        await tester.tap(find.byTooltip(Strings.decreaseLimit));
        await tester.pumpAndSettle();
        expect(find.text('15m'), findsOneWidget);

        // Block all day chip shows Blocked
        await tester.tap(find.text(Strings.blockAllDay));
        await tester.pumpAndSettle();
        expect(find.text(Strings.blockedLabel), findsOneWidget);

        // Quick chip 2h sets 2h 0m
        await tester.tap(find.text('2h 0m'));
        await tester.pumpAndSettle();
        expect(find.text('2h 0m'), findsWidgets);

        // Uncheck the only selected day (Monday) -> refused with inline error
        await tester.ensureVisible(find.byType(DayCircles));
        await tester.tap(find.text('M').first);
        await tester.pumpAndSettle();
        expect(find.text(Strings.atLeastOneDayError), findsOneWidget);

        // Dark info banner text present
        expect(
          find.text(Strings.limitInfoBanner('YouTube', 'Amina')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // Upper cap 12h (720m) via widget test starting at 720
        await tester.pumpWidget(
          wrapScreen(
            const LimitEditorScreen(
              args: LimitEditorArgs(
                childId: 'c-1',
                childName: 'Amina',
                package: 'com.google.android.youtube',
                appName: 'YouTube',
                usedSeconds: 900,
                initialLimit: AppLimit(
                  childId: 'c-1',
                  package: 'com.google.android.youtube',
                  dailyMinutes: 720,
                  days: {1, 2},
                  enabled: true,
                ),
              ),
            ),
            width: 411,
            overrides: [limitsRepositoryProvider.overrideWithValue(fakeRepo)],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('12h 0m'), findsOneWidget);
        await tester.tap(find.byTooltip(Strings.increaseLimit));
        await tester.pumpAndSettle();
        expect(find.text('12h 0m'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ChildLimitsSection', () {
    testWidgets(
      'hides when empty/disabled and renders active/inactive limits',
      (tester) async {
        await setSize(tester, 320);

        // Empty
        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: ChildLimitsSection(
                limits: const [],
                usedSecondsByPackage: const {},
                appNamesByPackage: const {},
                now: fixedMonday,
              ),
            ),
            width: 320,
            overrides: const [],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(Strings.yourLimitsTitle), findsNothing);

        // Active today + not active today + disabled
        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: ChildLimitsSection(
                limits: const [
                  AppLimit(
                    childId: 'c-1',
                    package: 'com.google.android.youtube',
                    dailyMinutes: 60,
                    days: {1, 2},
                    enabled: true,
                  ),
                  AppLimit(
                    childId: 'c-1',
                    package: 'com.whatsapp',
                    dailyMinutes: 30,
                    days: {6, 7},
                    enabled: true,
                  ),
                  AppLimit(
                    childId: 'c-1',
                    package: 'com.disabled.app',
                    dailyMinutes: 15,
                    days: {1},
                    enabled: false,
                  ),
                ],
                usedSecondsByPackage: const {
                  'com.google.android.youtube': 34 * 60,
                },
                appNamesByPackage: const {
                  'com.google.android.youtube': 'YouTube',
                  'com.whatsapp': 'WhatsApp',
                  'com.disabled.app': 'HiddenDisabled',
                },
                now: fixedMonday,
              ),
            ),
            width: 320,
            overrides: const [],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(Strings.yourLimitsTitle), findsOneWidget);
        expect(find.text('YouTube'), findsOneWidget);
        expect(find.text('34m of 1h 0m'), findsOneWidget);
        expect(find.text('WhatsApp'), findsOneWidget);
        expect(find.text(Strings.notActiveToday), findsOneWidget);
        expect(find.text('HiddenDisabled'), findsNothing);
        expect(tester.takeException(), isNull);

        // Reached limit shows Time's up in danger color
        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: ChildLimitsSection(
                limits: const [
                  AppLimit(
                    childId: 'c-1',
                    package: 'com.google.android.youtube',
                    dailyMinutes: 30,
                    days: {1},
                    enabled: true,
                  ),
                ],
                usedSecondsByPackage: const {
                  'com.google.android.youtube': 30 * 60,
                },
                appNamesByPackage: const {
                  'com.google.android.youtube': 'YouTube',
                },
                now: fixedMonday,
              ),
            ),
            width: 320,
            overrides: const [],
          ),
        );
        await tester.pumpAndSettle();

        final timesUpFinder = find.text(Strings.timesUpShort);
        expect(timesUpFinder, findsOneWidget);
        final textWidget = tester.widget<Text>(timesUpFinder);
        expect(textWidget.style?.color, AppColors.danger);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

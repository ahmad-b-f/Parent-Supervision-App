import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/core/theme/app_colors.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/features/dashboard/data/models/daily_total.dart';
import 'package:safescreen/features/dashboard/data/models/device_status.dart';
import 'package:safescreen/features/dashboard/data/models/usage_item.dart';
import 'package:safescreen/features/dashboard/domain/week_summary.dart';
import 'package:safescreen/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safescreen/features/dashboard/presentation/screens/parent_home_screen.dart';
import 'package:safescreen/features/dashboard/presentation/widgets/screen_time_hero.dart';
import 'package:safescreen/features/dashboard/presentation/widgets/week_chart.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
import 'package:safescreen/features/pairing/presentation/providers/pairing_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixedNow = DateTime(2026, 5, 14, 14, 0, 0);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setSize(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget wrapWidget(
    Widget child, {
    double width = 411,
    double textScale = 1.3,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: SafeArea(child: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  Widget wrapParentScreen({
    required List<dynamic> overrides,
    double width = 411,
    double textScale = 1.3,
  }) {
    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => fixedNow),
        ...overrides.cast(),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: const ParentHomeScreen(),
        ),
      ),
    );
  }

  group('ScreenTimeHero and WeekChart', () {
    testWidgets(
      'ScreenTimeHero renders with and without diff at 320 and 411 dp',
      (tester) async {
        final summary = buildWeekSummary(
          totals: [
            DailyTotal(
              day: fixedNow.subtract(const Duration(days: 1)),
              totalSeconds: 3600,
              unlocks: 10,
            ),
            DailyTotal(day: fixedNow, totalSeconds: 5880, unlocks: 14),
          ],
          today: fixedNow,
        );

        for (final width in [320.0, 411.0]) {
          await setSize(tester, width);
          await tester.pumpWidget(
            wrapWidget(
              ScreenTimeHero(
                totalSeconds: summary.todaySeconds,
                diffVsYesterdaySeconds: summary.diffVsYesterdaySeconds,
                weekSummary: summary,
              ),
              width: width,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('1h 38m'), findsOneWidget);
          expect(find.text('+38 min vs yesterday'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            wrapWidget(const ScreenTimeHero(totalSeconds: 1800), width: width),
          );
          await tester.pumpAndSettle();

          expect(find.text('30m'), findsOneWidget);
          expect(find.textContaining('vs yesterday'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('WeekChart handles all-zero data cleanly with Semantics', (
      tester,
    ) async {
      final zeroSummary = buildWeekSummary(totals: const [], today: fixedNow);
      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapWidget(
          ColoredBox(
            color: AppColors.primaryDeep,
            child: WeekChart(summary: zeroSummary),
          ),
          width: 320,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WeekChart), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Screen time over the last 7 days')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ParentHomeScreen states', () {
    final childA = Link(
      id: 'l-1',
      parentId: 'p-1',
      childId: 'c-1',
      parentName: 'Parent',
      childName: 'Amina',
      createdAt: fixedNow,
    );
    final childB = Link(
      id: 'l-2',
      parentId: 'p-1',
      childId: 'c-2',
      parentName: 'Parent',
      childName: 'Bilal',
      createdAt: fixedNow.add(const Duration(minutes: 1)),
    );

    testWidgets('shows loading skeletons while links are loading', (
      tester,
    ) async {
      final controller = StreamController<List<Link>>();
      addTearDown(controller.close);

      await setSize(tester, 411);
      await tester.pumpWidget(
        wrapParentScreen(
          overrides: [linksProvider.overrideWith((ref) => controller.stream)],
        ),
      );
      await tester.pump();

      expect(find.text(Strings.parentEmptyTitle), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows empty state when no children are linked', (
      tester,
    ) async {
      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapParentScreen(
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value(const [])),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(Strings.parentEmptyTitle), findsOneWidget);
      expect(find.text(Strings.parentAddChild), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows waiting state when linked child has sent no data yet', (
      tester,
    ) async {
      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapParentScreen(
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([childA])),
            deviceStatusProvider('c-1')
                .overrideWith((ref) => Stream.value(null)),
            todayUsageProvider('c-1').overrideWith((ref) async => const []),
            weekTotalsProvider('c-1').overrideWith((ref) async => const []),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Amina'), findsOneWidget);
      expect(find.text(Strings.waitingFirstReportTitle), findsOneWidget);
      expect(
        find.text(Strings.waitingFirstReportBody('Amina')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows full dashboard data at 320 dp and 411 dp', (
      tester,
    ) async {
      final onlineStatus = DeviceStatus(
        childId: 'c-1',
        deviceName: 'Pixel',
        battery: 85,
        lastSeen: fixedNow.subtract(const Duration(seconds: 20)),
        currentPackage: 'com.google.android.youtube',
        currentAppName: 'YouTube',
        currentAppSince: fixedNow.subtract(const Duration(minutes: 12)),
      );
      const usage = [
        UsageItem(
          package: 'com.google.android.youtube',
          appName: 'YouTube',
          seconds: 3600,
          opens: 4,
        ),
        UsageItem(
          package: 'com.whatsapp',
          appName: 'WhatsApp',
          seconds: 1800,
          opens: 9,
        ),
        UsageItem(
          package: 'com.android.chrome',
          appName: 'Chrome',
          seconds: 900,
          opens: 3,
        ),
        UsageItem(
          package: 'com.spotify.music',
          appName: 'Spotify',
          seconds: 300,
          opens: 1,
        ),
      ];
      final week = [
        DailyTotal(
          day: fixedNow.subtract(const Duration(days: 1)),
          totalSeconds: 4800,
          unlocks: 12,
        ),
        DailyTotal(day: fixedNow, totalSeconds: 6600, unlocks: 18),
      ];

      for (final width in [320.0, 411.0]) {
        await setSize(tester, width);
        await tester.pumpWidget(
          wrapParentScreen(
            width: width,
            overrides: [
              linksProvider.overrideWith((ref) => Stream.value([childA])),
              deviceStatusProvider('c-1')
                  .overrideWith((ref) => Stream.value(onlineStatus)),
              todayUsageProvider('c-1').overrideWith((ref) async => usage),
              weekTotalsProvider('c-1').overrideWith((ref) async => week),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Amina'), findsOneWidget);
        expect(find.text(Strings.online), findsOneWidget);
        expect(find.text('1h 50m'), findsOneWidget);
        expect(find.text('+30 min vs yesterday'), findsOneWidget);
        expect(find.text(Strings.openRightNow), findsOneWidget);
        expect(find.text('YouTube'), findsNWidgets(2));
        expect(find.text('for 12 min'), findsOneWidget);
        expect(find.text('WhatsApp'), findsOneWidget);
        expect(find.text('Chrome'), findsOneWidget);
        expect(find.text('Spotify'), findsNothing);
        expect(find.text(Strings.seeAll), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
      'shows offline phone state and quiet offline banner on stale error',
      (tester) async {
        final offlineStatus = DeviceStatus(
          childId: 'c-1',
          lastSeen: fixedNow.subtract(const Duration(minutes: 15)),
          currentPackage: 'com.google.android.youtube',
          currentAppName: 'YouTube',
        );
        const usage = [
          UsageItem(
            package: 'com.whatsapp',
            appName: 'WhatsApp',
            seconds: 1200,
            opens: 5,
          ),
        ];

        await setSize(tester, 411);
        await tester.pumpWidget(
          wrapParentScreen(
            overrides: [
              linksProvider.overrideWith((ref) => Stream.value([childA])),
              deviceStatusProvider('c-1')
                  .overrideWith((ref) => Stream.value(offlineStatus)),
              todayUsageProvider('c-1').overrideWith((ref) async => usage),
              weekTotalsProvider('c-1').overrideWith(
                (ref) async => throw const AppError(Strings.offlineError),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Last seen 15 min ago'), findsNWidgets(2));
        expect(find.text(Strings.phoneIsOffline), findsOneWidget);
        expect(find.textContaining('Offline'), findsOneWidget);
        expect(find.text('WhatsApp'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('shows error view with retry when initial load fails', (
      tester,
    ) async {
      await setSize(tester, 411);
      await tester.pumpWidget(
        wrapParentScreen(
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([childA])),
            deviceStatusProvider('c-1').overrideWith(
              (ref) => Stream.error(const AppError(Strings.offlineError)),
            ),
            todayUsageProvider('c-1').overrideWith(
              (ref) async => throw const AppError(Strings.offlineError),
            ),
            weekTotalsProvider('c-1').overrideWith(
              (ref) async => throw const AppError(Strings.offlineError),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(Strings.offlineError), findsOneWidget);
      expect(find.text(Strings.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('switches between two linked children via ChildSwitcher', (
      tester,
    ) async {
      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapParentScreen(
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([childA, childB])),
            deviceStatusProvider('c-1').overrideWith(
              (ref) => Stream.value(
                DeviceStatus(childId: 'c-1', lastSeen: fixedNow),
              ),
            ),
            deviceStatusProvider('c-2').overrideWith(
              (ref) => Stream.value(
                DeviceStatus(childId: 'c-2', lastSeen: fixedNow),
              ),
            ),
            todayUsageProvider('c-1').overrideWith((ref) async => const []),
            todayUsageProvider('c-2').overrideWith(
              (ref) async => const [
                UsageItem(
                  package: 'com.duolingo',
                  appName: 'Duolingo',
                  seconds: 600,
                  opens: 2,
                ),
              ],
            ),
            weekTotalsProvider('c-1').overrideWith(
              (ref) async => [
                DailyTotal(day: fixedNow, totalSeconds: 1800, unlocks: 3),
              ],
            ),
            weekTotalsProvider('c-2').overrideWith(
              (ref) async => [
                DailyTotal(day: fixedNow, totalSeconds: 900, unlocks: 1),
              ],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('30m'), findsOneWidget);
      expect(find.text('Duolingo'), findsNothing);

      await tester.tap(find.text('Bilal'));
      await tester.pumpAndSettle();

      expect(find.text('15m'), findsOneWidget);
      expect(find.text('Duolingo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

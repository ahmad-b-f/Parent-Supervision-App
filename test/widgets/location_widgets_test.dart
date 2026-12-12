import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/features/dashboard/data/models/device_status.dart';
import 'package:safescreen/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safescreen/features/dashboard/presentation/widgets/child_monitoring_cards.dart';
import 'package:safescreen/features/location/data/models/location_point.dart';
import 'package:safescreen/features/location/presentation/providers/location_providers.dart';
import 'package:safescreen/features/location/presentation/screens/location_history_screen.dart';
import 'package:safescreen/features/location/presentation/screens/location_screen.dart';
import 'package:safescreen/features/location/presentation/widgets/home_location_card.dart';
import 'package:safescreen/features/location/presentation/widgets/map_view.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
import 'package:safescreen/features/pairing/presentation/providers/pairing_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixedNow = DateTime(2026, 6, 1, 14, 0, 0);
  final child = Link(
    id: 'l-1',
    parentId: 'p-1',
    childId: 'c-1',
    parentName: 'Parent',
    childName: 'Amina',
    createdAt: fixedNow,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setSize(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget fakeMapBuilder(BuildContext context, MapViewConfig config) {
    return Container(
      key: const Key('fake_map_view'),
      alignment: Alignment.center,
      child: Text(
        '${config.center.lat.toStringAsFixed(3)},${config.center.lng.toStringAsFixed(3)}',
      ),
    );
  }

  Widget wrapScreen(
    Widget screen, {
    required List<dynamic> overrides,
    MapViewBuilder? mapBuilder,
    double width = 411,
    double textScale = 1.3,
  }) {
    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => fixedNow),
        mapViewBuilderProvider.overrideWithValue(mapBuilder ?? fakeMapBuilder),
        reverseGeocoderProvider.overrideWithValue(
          (_, _) async => 'Model Town, Lahore',
        ),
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

  group('LocationScreen states', () {
    testWidgets('waiting for first location at 320 and 411 dp', (tester) async {
      for (final width in [320.0, 411.0]) {
        await setSize(tester, width);
        await tester.pumpWidget(
          wrapScreen(
            const LocationScreen(),
            width: width,
            overrides: [
              linksProvider.overrideWith((ref) => Stream.value([child])),
              deviceStatusProvider('c-1').overrideWith(
                (ref) => Stream.value(
                  DeviceStatus(childId: 'c-1', lastSeen: fixedNow),
                ),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(Strings.locationWaitingTitle), findsOneWidget);
        expect(find.text(Strings.locationWaitingBody('Amina')), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
      'normal live location with address, accuracy, and History button',
      (tester) async {
        final status = DeviceStatus(
          childId: 'c-1',
          lastSeen: fixedNow.subtract(const Duration(seconds: 25)),
          lat: 31.4825,
          lng: 74.3248,
          accuracy: 18,
          locAt: fixedNow.subtract(const Duration(minutes: 3)),
        );

        for (final width in [320.0, 411.0]) {
          await setSize(tester, width);
          await tester.pumpWidget(
            wrapScreen(
              const LocationScreen(),
              width: width,
              overrides: [
                linksProvider.overrideWith((ref) => Stream.value([child])),
                deviceStatusProvider('c-1')
                    .overrideWith((ref) => Stream.value(status)),
              ],
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('fake_map_view')), findsOneWidget);
          expect(find.text('Model Town, Lahore'), findsOneWidget);
          expect(find.text('Updated 3 min ago'), findsOneWidget);
          expect(find.text('Accuracy about 18 m'), findsOneWidget);
          expect(find.text(Strings.locationHistoryButton), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('stale location shows warning banner while phone is online', (
      tester,
    ) async {
      final staleStatus = DeviceStatus(
        childId: 'c-1',
        lastSeen: fixedNow.subtract(const Duration(seconds: 20)),
        lat: 31.4825,
        lng: 74.3248,
        accuracy: 25,
        locAt: fixedNow.subtract(const Duration(minutes: 20)),
      );

      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapScreen(
          const LocationScreen(),
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            deviceStatusProvider('c-1')
                .overrideWith((ref) => Stream.value(staleStatus)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(Strings.locationStaleMessage('Amina')), findsOneWidget);
      expect(find.text('Updated 20 min ago'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('offline child shows last known location and offline banner', (
      tester,
    ) async {
      final offlineStatus = DeviceStatus(
        childId: 'c-1',
        lastSeen: fixedNow.subtract(const Duration(minutes: 12)),
        lat: 31.4825,
        lng: 74.3248,
        accuracy: 30,
        locAt: fixedNow.subtract(const Duration(minutes: 14)),
      );

      await setSize(tester, 411);
      await tester.pumpWidget(
        wrapScreen(
          const LocationScreen(),
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            deviceStatusProvider('c-1')
                .overrideWith((ref) => Stream.value(offlineStatus)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining(Strings.phoneIsOffline), findsOneWidget);
      expect(find.text('Updated 14 min ago'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('error state shows ErrorView with Retry', (tester) async {
      await setSize(tester, 411);
      await tester.pumpWidget(
        wrapScreen(
          const LocationScreen(),
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            deviceStatusProvider('c-1').overrideWith(
              (ref) => Stream.error(const AppError(Strings.offlineError)),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(Strings.offlineError), findsOneWidget);
      expect(find.text(Strings.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('LocationHistoryScreen states', () {
    testWidgets('empty state shows message and range chips', (tester) async {
      await setSize(tester, 320);
      await tester.pumpWidget(
        wrapScreen(
          const LocationHistoryScreen(),
          width: 320,
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            locationHistoryProvider((
              childId: 'c-1',
              range: HistoryRange.sixHours,
            )).overrideWith((ref) async => const []),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(Strings.locationRange1h), findsOneWidget);
      expect(find.text(Strings.locationRange6h), findsOneWidget);
      expect(find.text(Strings.locationRange24h), findsOneWidget);
      expect(find.text(Strings.locationHistoryEmptyTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('data state renders map, point list, and centers map on tap', (
      tester,
    ) async {
      MapViewConfig? latestConfig;
      final points = [
        LocationPoint(
          id: 1,
          childId: 'c-1',
          lat: 31.4800,
          lng: 74.3200,
          accuracy: 15,
          recordedAt: fixedNow.subtract(const Duration(minutes: 40)),
        ),
        LocationPoint(
          id: 2,
          childId: 'c-1',
          lat: 31.4900,
          lng: 74.3300,
          accuracy: 24,
          recordedAt: fixedNow.subtract(const Duration(minutes: 10)),
        ),
      ];

      await setSize(tester, 411);
      await tester.pumpWidget(
        wrapScreen(
          const LocationHistoryScreen(),
          mapBuilder: (_, cfg) {
            latestConfig = cfg;
            return const SizedBox(key: Key('fake_hist_map'));
          },
          overrides: [
            linksProvider.overrideWith((ref) => Stream.value([child])),
            locationHistoryProvider((
              childId: 'c-1',
              range: HistoryRange.sixHours,
            )).overrideWith((ref) async => points),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('fake_hist_map')), findsOneWidget);
      expect(find.text('Accuracy about 15 m'), findsOneWidget);
      expect(find.text('Accuracy about 24 m'), findsOneWidget);

      await tester.tap(find.text('Accuracy about 15 m'));
      await tester.pumpAndSettle();

      expect(latestConfig?.controller?.lastCenter?.lat, 31.4800);
      expect(latestConfig?.controller?.lastCenter?.lng, 74.3200);
      expect(tester.takeException(), isNull);
    });
  });

  group('HomeLocationCard and MonitoringStatusCard', () {
    testWidgets(
      'HomeLocationCard renders waiting and populated states and taps',
      (tester) async {
        var taps = 0;
        await setSize(tester, 320);

        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: HomeLocationCard(
                status: const DeviceStatus(childId: 'c-1'),
                now: fixedNow,
                onTap: () => taps++,
              ),
            ),
            width: 320,
            overrides: const [],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(Strings.locationCardWaiting), findsOneWidget);
        await tester.tap(find.byType(HomeLocationCard));
        expect(taps, 1);

        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: HomeLocationCard(
                status: DeviceStatus(
                  childId: 'c-1',
                  lat: 31.4825,
                  lng: 74.3248,
                  accuracy: 20,
                  locAt: fixedNow.subtract(const Duration(minutes: 4)),
                ),
                now: fixedNow,
                onTap: () => taps++,
              ),
            ),
            width: 320,
            overrides: const [],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Model Town, Lahore'), findsOneWidget);
        expect(find.text('Updated 4 min ago'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('MonitoringStatusCard displays location sharing on and off', (
      tester,
    ) async {
      var turnOnTapped = false;
      await setSize(tester, 320);

      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: MonitoringStatusCard(
              running: true,
              lastSyncAt: fixedNow,
              onStart: () {},
              locationSharingOn: false,
              onTurnOnLocation: () => turnOnTapped = true,
            ),
          ),
          width: 320,
          overrides: const [],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Strings.locationSharingOff), findsOneWidget);
      await tester.tap(find.text(Strings.locationTurnOn));
      expect(turnOnTapped, isTrue);

      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: MonitoringStatusCard(
              running: true,
              lastSyncAt: fixedNow,
              onStart: () {},
              locationSharingOn: true,
            ),
          ),
          width: 320,
          overrides: const [],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Strings.locationSharingOn), findsOneWidget);
      expect(find.text(Strings.locationTurnOn), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}

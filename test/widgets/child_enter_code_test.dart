import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/router/routes.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
import 'package:safescreen/features/pairing/data/models/pairing_code.dart';
import 'package:safescreen/features/pairing/data/pairing_repository.dart';
import 'package:safescreen/features/pairing/presentation/providers/pairing_providers.dart';
import 'package:safescreen/features/pairing/presentation/screens/child_enter_code_screen.dart';
import 'package:safescreen/features/pairing/presentation/screens/linked_screen.dart';

class FakePairingRepository implements PairingRepository {
  String? lastClaimedCode;
  String? errorCodeToThrow;
  ClaimResult resultToReturn = const ClaimResult(
    parentId: 'p-1',
    parentName: 'Alice Parent',
  );

  @override
  Future<PairingCode> createCode() async {
    return PairingCode(
      code: 'AB23CD',
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<ClaimResult> claimCode(String code) async {
    lastClaimedCode = code;
    if (errorCodeToThrow != null) {
      throw mapPairingError(errorCodeToThrow!);
    }
    return resultToReturn;
  }

  @override
  Future<List<Link>> getLinks() async => const [];

  @override
  Stream<List<Link>> watchLinks() => Stream.value(const []);
}

void main() {
  late FakePairingRepository fakeRepo;

  setUp(() {
    fakeRepo = FakePairingRepository();
  });

  Widget createSubject({double width = 411, double textScale = 1.0}) {
    final router = GoRouter(
      initialLocation: Routes.childPair,
      routes: [
        GoRoute(
          path: Routes.childPair,
          builder: (context, state) => const ChildEnterCodeScreen(),
        ),
        GoRoute(
          path: Routes.linked,
          builder: (context, state) =>
              LinkedScreen(name: state.uri.queryParameters['name'] ?? ''),
        ),
      ],
    );

    return ProviderScope(
      overrides: [pairingRepositoryProvider.overrideWithValue(fakeRepo)],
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
    'input filtering strips invalid chars, upper-cases, and limits to 6',
    (tester) async {
      await setSize(tester, 411);
      await tester.pumpWidget(createSubject());

      final field = find.byType(TextField);
      await tester.enterText(field, 'ab0o1i!cd234');
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(field);
      expect(tf.controller?.text, 'ABCD23');
    },
  );

  testWidgets('validation error shows on empty or short code', (tester) async {
    await setSize(tester, 411);
    await tester.pumpWidget(createSubject());

    await tester.tap(
      find.widgetWithText(ElevatedButton, Strings.pairLinkButton),
    );
    await tester.pumpAndSettle();
    expect(find.text(Strings.pairCodeInvalidInput), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ABC');
    await tester.tap(
      find.widgetWithText(ElevatedButton, Strings.pairLinkButton),
    );
    await tester.pumpAndSettle();
    expect(find.text(Strings.pairCodeInvalidInput), findsOneWidget);
  });

  testWidgets('valid claim navigates to LinkedScreen with parent name', (
    tester,
  ) async {
    await setSize(tester, 411);
    await tester.pumpWidget(createSubject());

    await tester.enterText(find.byType(TextField), 'ab23cd');
    await tester.tap(
      find.widgetWithText(ElevatedButton, Strings.pairLinkButton),
    );
    await tester.pumpAndSettle();

    expect(fakeRepo.lastClaimedCode, 'AB23CD');
    expect(find.text(Strings.linkedWith('Alice Parent')), findsOneWidget);
  });

  testWidgets('displays mapped inline error for every pairing failure', (
    tester,
  ) async {
    final errors = <String, String>{
      'invalid_code': Strings.pairErrorInvalid,
      'expired_code': Strings.pairErrorExpired,
      'used_code': Strings.pairErrorUsed,
      'already_linked': Strings.pairErrorAlreadyLinked,
      'too_many_attempts': Strings.pairErrorTooManyAttempts,
      'not_a_child': Strings.pairErrorNotChild,
    };

    for (final entry in errors.entries) {
      fakeRepo.errorCodeToThrow = entry.key;
      await setSize(tester, 411);
      await tester.pumpWidget(createSubject());

      await tester.enterText(find.byType(TextField), 'AB23CD');
      await tester.tap(
        find.widgetWithText(ElevatedButton, Strings.pairLinkButton),
      );
      await tester.pumpAndSettle();

      expect(find.text(entry.value), findsOneWidget);
    }
  });

  testWidgets('renders without overflow at 320 dp width and 1.3 text scale', (
    tester,
  ) async {
    await setSize(tester, 320);
    await tester.pumpWidget(createSubject(width: 320, textScale: 1.3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

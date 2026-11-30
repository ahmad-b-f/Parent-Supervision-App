import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/features/auth/data/auth_repository.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';
import 'package:safescreen/features/auth/presentation/providers/auth_providers.dart';
import 'package:safescreen/features/auth/presentation/screens/auth_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<Session?>.broadcast();
  Session? _session;

  String? lastSignUpEmail;
  String? lastSignUpPassword;
  String? lastSignUpFullName;
  UserRole? lastSignUpRole;

  bool signUpRequiresConfirmation = false;
  Exception? errorToThrow;

  @override
  Stream<Session?> get authStateChanges => _controller.stream;

  @override
  Session? get currentSession => _session;

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    lastSignUpFullName = fullName;
    lastSignUpRole = role;
    return signUpRequiresConfirmation;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _controller.add(null);
  }
}

void main() {
  late FakeAuthRepository fakeAuth;

  setUp(() {
    fakeAuth = FakeAuthRepository();
  });

  Widget createSubject() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const AuthScreen(),
      ),
    );
  }

  Future<void> setViewSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(411, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('Validation messages appear on empty submission for Sign Up',
      (tester) async {
    await setViewSize(tester);
    await tester.pumpWidget(createSubject());

    final submitButton = find.widgetWithText(ElevatedButton, Strings.btnSignUp);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text(Strings.valRoleRequired), findsOneWidget);
    expect(find.text(Strings.valNameRequired), findsOneWidget);
    expect(find.text(Strings.valEmailRequired), findsOneWidget);
    expect(find.text(Strings.valPasswordRequired), findsOneWidget);
  });

  testWidgets('Validation messages appear on empty submission for Log In',
      (tester) async {
    await setViewSize(tester);
    await tester.pumpWidget(createSubject());

    // Switch to Log In tab
    await tester.tap(find.text(Strings.tabLogIn));
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(ElevatedButton, Strings.btnLogIn);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text(Strings.valEmailRequired), findsOneWidget);
    expect(find.text(Strings.valPasswordRequired), findsOneWidget);
  });

  testWidgets('Role card selects and Sign up passes correct arguments',
      (tester) async {
    await setViewSize(tester);
    await tester.pumpWidget(createSubject());

    // Select Parent role card
    await tester.tap(find.text(Strings.roleParent));
    await tester.pumpAndSettle();

    // Enter name, email, password
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'John Doe');
    await tester.enterText(fields.at(1), 'john@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(ElevatedButton, Strings.btnSignUp);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(fakeAuth.lastSignUpFullName, 'John Doe');
    expect(fakeAuth.lastSignUpEmail, 'john@example.com');
    expect(fakeAuth.lastSignUpPassword, 'password123');
    expect(fakeAuth.lastSignUpRole, UserRole.parent);
  });

  testWidgets('Failed login displays mapped error message', (tester) async {
    await setViewSize(tester);
    fakeAuth.errorToThrow = const AppError(Strings.authErrorWrongCredentials);

    await tester.pumpWidget(createSubject());

    // Switch to Log In tab
    await tester.tap(find.text(Strings.tabLogIn));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'john@example.com');
    await tester.enterText(fields.at(1), 'wrongpass');
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(ElevatedButton, Strings.btnLogIn);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text(Strings.authErrorWrongCredentials), findsOneWidget);
  });

  testWidgets('Check email state appears when confirmation is required',
      (tester) async {
    await setViewSize(tester);
    fakeAuth.signUpRequiresConfirmation = true;

    await tester.pumpWidget(createSubject());

    // Select Child role
    await tester.tap(find.text(Strings.roleChild));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Child User');
    await tester.enterText(fields.at(1), 'child@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(ElevatedButton, Strings.btnSignUp);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text(Strings.checkEmailTitle), findsOneWidget);
    expect(find.text(Strings.checkEmailBody), findsOneWidget);
    expect(find.text(Strings.btnBackToLogin), findsOneWidget);

    // Tapping back to login returns to form on Log In tab
    final backBtn = find.text(Strings.btnBackToLogin);
    await tester.ensureVisible(backBtn);
    await tester.tap(backBtn);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, Strings.btnLogIn), findsOneWidget);
  });
}

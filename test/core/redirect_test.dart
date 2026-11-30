import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/router/app_router.dart';
import 'package:safescreen/core/router/routes.dart';
import 'package:safescreen/features/auth/data/models/profile.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('computeRedirect rules', () {
    final mockSession = Session(
      accessToken: 'token',
      tokenType: 'bearer',
      user: const User(
        id: 'user-123',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-01-01',
      ),
    );

    final parentProfile = Profile(
      id: 'user-123',
      role: UserRole.parent,
      fullName: 'Parent User',
      createdAt: DateTime.now(),
    );

    final childProfile = Profile(
      id: 'user-123',
      role: UserRole.child,
      fullName: 'Child User',
      createdAt: DateTime.now(),
    );

    test('1. Not configured redirects to /config-missing', () {
      final res = computeRedirect(
        isConfigured: false,
        session: null,
        profileAsync: const AsyncValue.data(null),
        location: Routes.splash,
      );
      expect(res, Routes.configMissing);

      // Already on config missing returns null
      final res2 = computeRedirect(
        isConfigured: false,
        session: null,
        profileAsync: const AsyncValue.data(null),
        location: Routes.configMissing,
      );
      expect(res2, isNull);
    });

    test('2. No session redirects to /auth', () {
      final res = computeRedirect(
        isConfigured: true,
        session: null,
        profileAsync: const AsyncValue.data(null),
        location: Routes.splash,
      );
      expect(res, Routes.auth);

      // Already on /auth returns null
      final res2 = computeRedirect(
        isConfigured: true,
        session: null,
        profileAsync: const AsyncValue.data(null),
        location: Routes.auth,
      );
      expect(res2, isNull);
    });

    test('3. Session exists but profile is loading redirects to /splash', () {
      final res = computeRedirect(
        isConfigured: true,
        session: mockSession,
        profileAsync: const AsyncValue.loading(),
        location: Routes.auth,
      );
      expect(res, Routes.splash);

      final res2 = computeRedirect(
        isConfigured: true,
        session: mockSession,
        profileAsync: const AsyncValue.loading(),
        location: Routes.splash,
      );
      expect(res2, isNull);
    });

    test('3b. Session exists but profile errored stays on /splash', () {
      final res = computeRedirect(
        isConfigured: true,
        session: mockSession,
        profileAsync: AsyncValue.error('Network error', StackTrace.empty),
        location: Routes.auth,
      );
      expect(res, Routes.splash);
    });

    test('4. Parent user role redirects', () {
      // Parent on /splash or /auth redirects to /parent/home
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          location: Routes.splash,
        ),
        Routes.parentHome,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          location: Routes.auth,
        ),
        Routes.parentHome,
      );

      // Parent navigating within parent routes is allowed
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          location: Routes.parentApps,
        ),
        isNull,
      );

      // Parent attempting to navigate to child route redirects to /parent/home
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          location: Routes.childHome,
        ),
        Routes.parentHome,
      );
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          location: Routes.childSettings,
        ),
        Routes.parentHome,
      );
    });

    test('5. Child user role redirects', () {
      // Child on /splash or /auth redirects to /child/home
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          location: Routes.splash,
        ),
        Routes.childHome,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          location: Routes.auth,
        ),
        Routes.childHome,
      );

      // Child navigating within child routes is allowed
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          location: Routes.childChat,
        ),
        isNull,
      );

      // Child attempting to navigate to parent route redirects to /child/home
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          location: Routes.parentHome,
        ),
        Routes.childHome,
      );
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          location: Routes.parentSettings,
        ),
        Routes.childHome,
      );
    });
  });
}

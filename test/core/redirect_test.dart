import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/router/app_router.dart';
import 'package:safescreen/core/router/routes.dart';
import 'package:safescreen/features/auth/data/models/profile.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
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

    final sampleLink = Link(
      id: 'link-1',
      parentId: 'parent-1',
      childId: 'user-123',
      parentName: 'Parent User',
      childName: 'Child User',
      createdAt: DateTime.now(),
    );

    const noLinks = AsyncValue<List<Link>>.data([]);
    final hasLinks = AsyncValue<List<Link>>.data([sampleLink]);

    test('1. Not configured redirects to /config-missing', () {
      expect(
        computeRedirect(
          isConfigured: false,
          session: null,
          profileAsync: const AsyncValue.data(null),
          linksAsync: noLinks,
          location: Routes.splash,
        ),
        Routes.configMissing,
      );

      expect(
        computeRedirect(
          isConfigured: false,
          session: null,
          profileAsync: const AsyncValue.data(null),
          linksAsync: noLinks,
          location: Routes.configMissing,
        ),
        isNull,
      );
    });

    test('2. No session redirects to /auth', () {
      expect(
        computeRedirect(
          isConfigured: true,
          session: null,
          profileAsync: const AsyncValue.data(null),
          linksAsync: noLinks,
          location: Routes.splash,
        ),
        Routes.auth,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: null,
          profileAsync: const AsyncValue.data(null),
          linksAsync: noLinks,
          location: Routes.auth,
        ),
        isNull,
      );
    });

    test('3. Session exists but profile or links loading stays on /splash', () {
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: const AsyncValue.loading(),
          linksAsync: noLinks,
          location: Routes.auth,
        ),
        Routes.splash,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          linksAsync: const AsyncValue.loading(),
          location: Routes.auth,
        ),
        Routes.splash,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          linksAsync: const AsyncValue.loading(),
          location: Routes.splash,
        ),
        isNull,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          linksAsync: const AsyncValue.loading(),
          location: Routes.linked,
        ),
        isNull,
      );
    });

    test('3b. Profile or links errored stays on /splash', () {
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.error('err', StackTrace.empty),
          linksAsync: noLinks,
          location: Routes.auth,
        ),
        Routes.splash,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: AsyncValue.error('err', StackTrace.empty),
          location: Routes.auth,
        ),
        Routes.splash,
      );
    });

    test('4. Parent user role redirects and is unrestricted by links', () {
      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: noLinks,
          location: Routes.splash,
        ),
        Routes.parentHome,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: noLinks,
          location: Routes.auth,
        ),
        Routes.parentHome,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: noLinks,
          location: Routes.parentPair,
        ),
        isNull,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: hasLinks,
          location: Routes.parentApps,
        ),
        isNull,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: hasLinks,
          location: Routes.childHome,
        ),
        Routes.parentHome,
      );

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(parentProfile),
          linksAsync: noLinks,
          location: Routes.childPair,
        ),
        Routes.parentHome,
      );
    });

    test(
      '5. Unlinked child goes to /child/pair and cannot open shell tabs',
      () {
        for (final loc in [
          Routes.splash,
          Routes.auth,
          Routes.childHome,
          Routes.childChat,
          Routes.childSettings,
          Routes.parentHome,
        ]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: noLinks,
              location: loc,
            ),
            Routes.childPair,
          );
        }

        for (final allowed in [
          Routes.childPair,
          Routes.childScan,
          Routes.linked,
        ]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: noLinks,
              location: allowed,
            ),
            isNull,
          );
        }
      },
    );

    test(
      '6. Linked child goes to /child/home and cannot open pairing or parent',
      () {
        for (final loc in [
          Routes.splash,
          Routes.auth,
          Routes.childPair,
          Routes.childScan,
          Routes.parentHome,
          Routes.parentPair,
        ]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: hasLinks,
              location: loc,
            ),
            Routes.childHome,
          );
        }

        for (final allowed in [
          Routes.childHome,
          Routes.childChat,
          Routes.childSettings,
          Routes.linked,
        ]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: hasLinks,
              location: allowed,
            ),
            isNull,
          );
        }
      },
    );
  });
}

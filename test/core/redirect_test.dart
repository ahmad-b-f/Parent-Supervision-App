import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/router/app_router.dart';
import 'package:safescreen/core/router/routes.dart';
import 'package:safescreen/features/auth/data/models/profile.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';
import 'package:safescreen/features/onboarding_permissions/domain/permission_state.dart';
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

    const incompletePerms = AsyncValue<PermissionState>.data(
      PermissionState.empty(),
    );
    final completePerms = AsyncValue<PermissionState>.data(
      const PermissionState.empty().copyWith(
        consentGiven: true,
        usageAccess: true,
        overlay: PermissionGrantStatus.granted,
        notification: PermissionGrantStatus.granted,
        wizardCompleted: true,
      ),
    );
    final revokedOverlayPerms = AsyncValue<PermissionState>.data(
      const PermissionState.empty().copyWith(
        consentGiven: true,
        usageAccess: true,
        overlay: PermissionGrantStatus.denied,
        notification: PermissionGrantStatus.granted,
        wizardCompleted: true,
      ),
    );

    test('1. Not configured redirects to /config-missing', () {
      expect(
        computeRedirect(
          isConfigured: false,
          session: null,
          profileAsync: const AsyncValue.data(null),
          linksAsync: noLinks,
          permissionAsync: incompletePerms,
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
          permissionAsync: incompletePerms,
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
          permissionAsync: incompletePerms,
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
          permissionAsync: incompletePerms,
          location: Routes.auth,
        ),
        isNull,
      );
    });

    test(
      '3. Loading profile, links, or child permissions stays on /splash',
      () {
        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: const AsyncValue.loading(),
            linksAsync: noLinks,
            permissionAsync: incompletePerms,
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
            permissionAsync: incompletePerms,
            location: Routes.auth,
          ),
          Routes.splash,
        );

        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(childProfile),
            linksAsync: hasLinks,
            permissionAsync: const AsyncValue.loading(),
            location: Routes.childHome,
          ),
          Routes.splash,
        );

        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(childProfile),
            linksAsync: hasLinks,
            permissionAsync: const AsyncValue.loading(),
            location: Routes.linked,
          ),
          isNull,
        );
      },
    );

    test(
      '4. Parent user role redirects and cannot open child or setup routes',
      () {
        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(parentProfile),
            linksAsync: noLinks,
            permissionAsync: incompletePerms,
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
            permissionAsync: incompletePerms,
            location: Routes.childSetup,
          ),
          Routes.parentHome,
        );

        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(parentProfile),
            linksAsync: noLinks,
            permissionAsync: incompletePerms,
            location: Routes.parentPair,
          ),
          isNull,
        );
      },
    );

    test(
      '5. Unlinked child goes to /child/pair and cannot open /child/setup',
      () {
        for (final loc in [
          Routes.splash,
          Routes.auth,
          Routes.childHome,
          Routes.childSetup,
          Routes.parentHome,
        ]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: noLinks,
              permissionAsync: incompletePerms,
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
              permissionAsync: incompletePerms,
              location: allowed,
            ),
            isNull,
          );
        }
      },
    );

    test(
      '6. Linked child without setup goes to /child/setup and cannot open tabs',
      () {
        for (final loc in [
          Routes.splash,
          Routes.auth,
          Routes.childPair,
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
              linksAsync: hasLinks,
              permissionAsync: incompletePerms,
              location: loc,
            ),
            Routes.childSetup,
          );
        }

        for (final allowed in [Routes.childSetup, Routes.linked]) {
          expect(
            computeRedirect(
              isConfigured: true,
              session: mockSession,
              profileAsync: AsyncValue.data(childProfile),
              linksAsync: hasLinks,
              permissionAsync: incompletePerms,
              location: allowed,
            ),
            isNull,
          );
        }
      },
    );

    test('7. Linked child with setup complete goes to /child/home', () {
      for (final loc in [
        Routes.splash,
        Routes.auth,
        Routes.childPair,
        Routes.childSetup,
        Routes.parentHome,
      ]) {
        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(childProfile),
            linksAsync: hasLinks,
            permissionAsync: completePerms,
            location: loc,
          ),
          Routes.childHome,
        );
      }

      for (final allowed in [
        Routes.childHome,
        Routes.childChat,
        Routes.childSettings,
        Routes.childSetupStepPath('battery'),
      ]) {
        expect(
          computeRedirect(
            isConfigured: true,
            session: mockSession,
            profileAsync: AsyncValue.data(childProfile),
            linksAsync: hasLinks,
            permissionAsync: completePerms,
            location: allowed,
          ),
          isNull,
        );
      }

      expect(
        computeRedirect(
          isConfigured: true,
          session: mockSession,
          profileAsync: AsyncValue.data(childProfile),
          linksAsync: hasLinks,
          permissionAsync: revokedOverlayPerms,
          location: Routes.childHome,
        ),
        Routes.childSetup,
      );
    });
  });
}

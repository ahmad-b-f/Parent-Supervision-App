import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/apps_limits/presentation/screens/apps_screen.dart';
import '../../features/apps_limits/presentation/screens/limit_editor_screen.dart';
import '../../features/auth/data/models/profile.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/child_home_screen.dart';
import '../../features/dashboard/presentation/screens/parent_home_screen.dart';
import '../../features/location/presentation/screens/location_history_screen.dart';
import '../../features/location/presentation/screens/location_screen.dart';
import '../../features/onboarding_permissions/domain/permission_state.dart';
import '../../features/onboarding_permissions/presentation/providers/permission_providers.dart';
import '../../features/onboarding_permissions/presentation/screens/setup_wizard_screen.dart';
import '../../features/pairing/data/models/link.dart';
import '../../features/pairing/presentation/providers/pairing_providers.dart';
import '../../features/pairing/presentation/screens/child_enter_code_screen.dart';
import '../../features/pairing/presentation/screens/linked_screen.dart';
import '../../features/pairing/presentation/screens/parent_pairing_screen.dart';
import '../../features/pairing/presentation/screens/qr_scan_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../constants/env.dart';
import '../constants/strings.dart';
import '../dev/theme_preview_screen.dart';
import '../widgets/empty_state.dart';
import 'child_shell.dart';
import 'config_missing_screen.dart';
import 'parent_shell.dart';
import 'routes.dart';

/// Pure redirect logic.
String? computeRedirect({
  required bool isConfigured,
  required Session? session,
  required AsyncValue<Profile?> profileAsync,
  required AsyncValue<List<Link>> linksAsync,
  required AsyncValue<PermissionState> permissionAsync,
  required String location,
}) {
  if (!isConfigured) {
    if (location == Routes.configMissing) return null;
    return Routes.configMissing;
  }

  if (kDebugMode && location == Routes.devTheme) {
    return null;
  }

  if (session == null) {
    if (location == Routes.auth) return null;
    return Routes.auth;
  }

  if (profileAsync.isLoading || profileAsync.hasError) {
    if (location == Routes.splash) return null;
    return Routes.splash;
  }

  final profile = profileAsync.asData?.value;
  if (profile == null) {
    if (location == Routes.splash) return null;
    return Routes.splash;
  }

  if (linksAsync.isLoading || linksAsync.hasError) {
    if (location == Routes.linked || location == Routes.splash) return null;
    return Routes.splash;
  }

  final hasLink = (linksAsync.asData?.value ?? const []).isNotEmpty;
  final role = profile.role;

  if (role == UserRole.parent) {
    if (location == Routes.splash ||
        location == Routes.auth ||
        location.startsWith('/child')) {
      return Routes.parentHome;
    }
    return null;
  }

  // Child role
  if (!hasLink) {
    if (location == Routes.childPair ||
        location == Routes.childScan ||
        location == Routes.linked) {
      return null;
    }
    return Routes.childPair;
  }

  if (permissionAsync.isLoading || permissionAsync.hasError) {
    if (location == Routes.linked || location == Routes.splash) return null;
    return Routes.splash;
  }

  final perm = permissionAsync.asData?.value ?? const PermissionState.empty();
  final setupComplete = perm.setupComplete;

  if (!setupComplete) {
    if (location == Routes.childSetup ||
        location.startsWith('${Routes.childSetup}/') ||
        location == Routes.linked) {
      return null;
    }
    return Routes.childSetup;
  }

  if (location == Routes.splash ||
      location == Routes.auth ||
      location == Routes.childPair ||
      location == Routes.childScan ||
      location == Routes.childSetup ||
      location.startsWith('/parent')) {
    return Routes.childHome;
  }

  return null;
}

Widget _placeholderTab(IconData icon, String title) {
  return Scaffold(
    appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
    body: EmptyState(
      icon: icon,
      title: title,
      message: Strings.sectionNotAvailableYet,
    ),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = ValueNotifier<int>(0);
  ref.onDispose(listenable.dispose);

  ref.listen(currentSessionProvider, (_, _) => listenable.value++);
  ref.listen(profileProvider, (_, _) => listenable.value++);
  ref.listen(linksProvider, (_, _) => listenable.value++);
  ref.listen(permissionStateProvider, (_, _) => listenable.value++);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: listenable,
    redirect: (context, state) => computeRedirect(
      isConfigured: Env.isConfigured,
      session: ref.read(currentSessionProvider),
      profileAsync: ref.read(profileProvider),
      linksAsync: ref.read(linksProvider),
      permissionAsync: ref.read(permissionStateProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        name: Routes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.configMissing,
        name: Routes.configMissingName,
        builder: (context, state) => const ConfigMissingScreen(),
      ),
      GoRoute(
        path: Routes.auth,
        name: Routes.authName,
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: Routes.parentPair,
        builder: (context, state) => const ParentPairingScreen(),
      ),
      GoRoute(
        path: Routes.parentAppLimit,
        builder: (context, state) =>
            LimitEditorScreen(args: state.extra! as LimitEditorArgs),
      ),
      GoRoute(
        path: Routes.parentLocationHistory,
        builder: (context, state) => const LocationHistoryScreen(),
      ),
      GoRoute(
        path: Routes.childPair,
        builder: (context, state) => const ChildEnterCodeScreen(),
      ),
      GoRoute(
        path: Routes.childScan,
        builder: (context, state) => const QrScanScreen(),
      ),
      GoRoute(
        path: Routes.childSetup,
        builder: (context, state) => const SetupWizardScreen(),
      ),
      GoRoute(
        path: Routes.childSetupStep,
        builder: (context, state) => SetupWizardScreen(
          initialStep: SetupStep.tryParse(state.pathParameters['step']),
        ),
      ),
      GoRoute(
        path: Routes.linked,
        builder: (context, state) =>
            LinkedScreen(name: state.uri.queryParameters['name'] ?? ''),
      ),
      if (kDebugMode)
        GoRoute(
          path: Routes.devTheme,
          name: Routes.devThemeName,
          builder: (context, state) => const ThemePreviewScreen(),
        ),

      // Parent shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ParentShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentHome,
                builder: (context, state) => const ParentHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentApps,
                builder: (context, state) => const AppsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentLocation,
                builder: (context, state) => const LocationScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentChat,
                builder: (context, state) =>
                    _placeholderTab(Icons.chat_bubble_outline, Strings.navChat),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentSettings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Child shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ChildShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.childHome,
                builder: (context, state) => const ChildHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.childChat,
                builder: (context, state) =>
                    _placeholderTab(Icons.chat_bubble_outline, Strings.navChat),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.childSettings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/models/profile.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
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
/// [isConfigured]: whether environment keys are present
/// [session]: current auth session (or null)
/// [profileAsync]: async state of the user's profile
/// [location]: current matched route path
String? computeRedirect({
  required bool isConfigured,
  required Session? session,
  required AsyncValue<Profile?> profileAsync,
  required String location,
}) {
  // 1. Not configured
  if (!isConfigured) {
    if (location == Routes.configMissing) return null;
    return Routes.configMissing;
  }

  // Debug theme preview bypass
  if (kDebugMode && location == Routes.devTheme) {
    return null;
  }

  // 2. No session (not logged in)
  if (session == null) {
    if (location == Routes.auth) return null;
    return Routes.auth;
  }

  // 3. Session exists but profile is still loading
  if (profileAsync.isLoading) {
    if (location == Routes.splash) return null;
    return Routes.splash;
  }

  // If profile has error, keep on splash where retry/sign out is displayed
  if (profileAsync.hasError) {
    if (location == Routes.splash) return null;
    return Routes.splash;
  }

  final profile = profileAsync.asData?.value;
  if (profile == null) {
    // Session exists but no profile yet (or still null)
    if (location == Routes.splash) return null;
    return Routes.splash;
  }

  final role = profile.role;

  // 4. Role-based routing
  if (role == UserRole.parent) {
    // Parent on splash, auth, or attempting child route
    if (location == Routes.splash ||
        location == Routes.auth ||
        location.startsWith('/child')) {
      return Routes.parentHome;
    }
  } else if (role == UserRole.child) {
    // Child on splash, auth, or attempting parent route
    if (location == Routes.splash ||
        location == Routes.auth ||
        location.startsWith('/parent')) {
      return Routes.childHome;
    }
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
  final session = ref.watch(currentSessionProvider);
  final profileAsync = ref.watch(profileProvider);

  // Helper notifier to refresh GoRouter on auth/profile changes
  final listenable = ValueNotifier<int>(0);
  ref.listen(currentSessionProvider, (_, _) => listenable.value++);
  ref.listen(profileProvider, (_, _) => listenable.value++);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: listenable,
    redirect: (context, state) => computeRedirect(
      isConfigured: Env.isConfigured,
      session: session,
      profileAsync: profileAsync,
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
                builder: (context, state) =>
                    _placeholderTab(Icons.home_outlined, Strings.navHome),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentApps,
                builder: (context, state) =>
                    _placeholderTab(Icons.apps_outlined, Strings.navApps),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.parentLocation,
                builder: (context, state) => _placeholderTab(
                  Icons.location_on_outlined,
                  Strings.navLocation,
                ),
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
                builder: (context, state) =>
                    _placeholderTab(Icons.home_outlined, Strings.navHome),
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

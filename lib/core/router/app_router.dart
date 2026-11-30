import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../constants/env.dart';
import '../dev/theme_preview_screen.dart';
import 'config_missing_screen.dart';
import 'routes.dart';

String? _redirect(GoRouterState state) {
  final at = state.matchedLocation;
  if (!Env.isConfigured && at == Routes.splash) return Routes.configMissing;
  if (!kDebugMode && at == Routes.devTheme) return Routes.splash;
  return null;
}

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) => _redirect(state),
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
      if (kDebugMode)
        GoRoute(
          path: Routes.devTheme,
          name: Routes.devThemeName,
          builder: (context, state) => const ThemePreviewScreen(),
        ),
    ],
  ),
);

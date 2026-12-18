import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/strings.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';

class SafeScreenApp extends ConsumerStatefulWidget {
  const SafeScreenApp({super.key});

  @override
  ConsumerState<SafeScreenApp> createState() => _SafeScreenAppState();
}

class _SafeScreenAppState extends ConsumerState<SafeScreenApp> {
  static const _deepLinkChannel = MethodChannel('safescreen/deep_links');

  @override
  void initState() {
    super.initState();
    _deepLinkChannel.setMethodCallHandler((call) async {
      if (call.method == 'onRoute' && call.arguments is String) {
        _openRoute(call.arguments as String);
      }
    });
    _consumeInitialRoute();
  }

  Future<void> _consumeInitialRoute() async {
    try {
      final route = await _deepLinkChannel.invokeMethod<String>(
        'consumeInitialRoute',
      );
      if (route != null && mounted) {
        _openRoute(route);
      }
    } catch (_) {}
  }

  void _openRoute(String route) {
    if (route == Routes.childChat) {
      ref.read(routerProvider).go(Routes.childChat);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: AppText.minScale,
        maxScaleFactor: AppText.maxScale,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

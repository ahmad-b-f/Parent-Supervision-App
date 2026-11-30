import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';

class SafeScreenApp extends ConsumerWidget {
  const SafeScreenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/shield_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ShieldLogo(size: AppSize.logoSplash),
                      const SizedBox(height: AppSpace.s22),
                      Text(
                        Strings.appName,
                        style: AppText.title.copyWith(color: AppColors.onDark),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (kDebugMode)
              TextButton(
                onPressed: () => context.push(Routes.devTheme),
                style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                child: const Text(Strings.devPreviewButton),
              ),
          ],
        ),
      ),
    );
  }
}

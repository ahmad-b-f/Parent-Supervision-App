import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/shield_logo.dart';
import '../providers/auth_providers.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: profileAsync.when(
                  data: (_) => _buildSplashBody(),
                  loading: () => _buildSplashBody(),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.all(AppSpace.s24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ShieldLogo(size: AppSize.logoAuth),
                        const SizedBox(height: AppSpace.s24),
                        ErrorView(
                          message: err.toString(),
                          onRetry: () => ref.refresh(profileProvider),
                        ),
                        const SizedBox(height: AppSpace.s12),
                        TextButton(
                          onPressed: () {
                            ref.read(authControllerProvider.notifier).signOut();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.onDarkSoft,
                          ),
                          child: const Text(Strings.signOut),
                        ),
                      ],
                    ),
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

  Widget _buildSplashBody() {
    return SingleChildScrollView(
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
    );
  }
}

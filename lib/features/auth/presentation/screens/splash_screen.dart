import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/shield_logo.dart';
import '../../../onboarding_permissions/presentation/providers/permission_providers.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../providers/auth_providers.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final linksAsync = ref.watch(linksProvider);
    final permAsync = ref.watch(permissionStateProvider);

    final error = profileAsync.error ?? linksAsync.error ?? permAsync.error;

    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: error != null
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpace.s24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ShieldLogo(size: AppSize.logoAuth),
                            const SizedBox(height: AppSpace.s24),
                            AppCard(
                              child: ErrorView(
                                message: error.toString(),
                                onRetry: () {
                                  ref.invalidate(profileProvider);
                                  ref.invalidate(linksProvider);
                                  ref.invalidate(permissionStateProvider);
                                },
                              ),
                            ),
                            const SizedBox(height: AppSpace.s12),
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(authControllerProvider.notifier)
                                    .signOut();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.onDarkSoft,
                              ),
                              child: const Text(Strings.signOut),
                            ),
                          ],
                        ),
                      )
                    : _buildSplashBody(),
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

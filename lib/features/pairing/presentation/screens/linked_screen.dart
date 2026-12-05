import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../onboarding_permissions/presentation/providers/permission_providers.dart';

class LinkedScreen extends ConsumerWidget {
  const LinkedScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(profileProvider).asData?.value?.role;
    final setupComplete =
        ref.watch(permissionStateProvider).asData?.value.setupComplete ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ContentWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSize.logoSplash,
                    height: AppSize.logoSplash,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: AppSize.iconSuccess,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s24),
                  Text(
                    Strings.linkedWith(name),
                    textAlign: TextAlign.center,
                    style: AppText.title,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Text(
                    Strings.linkedSubtitle,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpace.s32),
                  PrimaryButton(
                    label: Strings.btnContinue,
                    onPressed: () {
                      context.go(
                        role == UserRole.parent
                            ? Routes.parentHome
                            : (setupComplete
                                  ? Routes.childHome
                                  : Routes.childSetup),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';

class PermissionStep extends StatelessWidget {
  const PermissionStep({
    super.key,
    required this.stepNumber,
    required this.totalSteps,
    required this.icon,
    required this.title,
    required this.reason,
    required this.primaryLabel,
    required this.onPrimary,
    this.permanentlyDenied = false,
    this.onOpenSettings,
    this.onNotNow,
    this.extra,
  });

  final int stepNumber;
  final int totalSteps;
  final IconData icon;
  final String title;
  final String reason;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final bool permanentlyDenied;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onNotNow;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    Strings.stepOf(stepNumber, totalSteps),
                    textAlign: TextAlign.center,
                    style: AppText.label.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpace.s18),
                  Center(
                    child: Container(
                      width: AppSize.iconCircle,
                      height: AppSize.iconCircle,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: AppSize.iconCard,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s22),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppText.title,
                  ),
                  const SizedBox(height: AppSpace.s12),
                  Text(
                    reason,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                  if (extra != null) ...[
                    const SizedBox(height: AppSpace.s18),
                    extra!,
                  ],
                  if (permanentlyDenied) ...[
                    const SizedBox(height: AppSpace.s16),
                    Text(
                      Strings.permissionPermanentlyDenied,
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: AppSpace.s24),
                  PrimaryButton(
                    label: permanentlyDenied && onOpenSettings != null
                        ? Strings.openAppSettings
                        : primaryLabel,
                    onPressed: permanentlyDenied && onOpenSettings != null
                        ? onOpenSettings
                        : onPrimary,
                  ),
                  if (permanentlyDenied && onOpenSettings != null) ...[
                    const SizedBox(height: AppSpace.s12),
                    SecondaryButton(label: primaryLabel, onPressed: onPrimary),
                  ],
                  if (onNotNow != null) ...[
                    const SizedBox(height: AppSpace.s12),
                    Center(
                      child: TextButton(
                        onPressed: onNotNow,
                        child: const Text(Strings.notNow),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

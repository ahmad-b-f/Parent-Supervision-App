import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../widgets/permission_step.dart';

class BatteryScreen extends StatelessWidget {
  const BatteryScreen({
    super.key,
    required this.permanentlyDenied,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onNotNow,
  });

  final bool permanentlyDenied;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    return PermissionStep(
      stepNumber: 6,
      totalSteps: 6,
      icon: Icons.battery_saver_outlined,
      title: Strings.batteryTitle,
      reason: Strings.batteryBody,
      primaryLabel: Strings.batteryButton,
      onPrimary: onAllow,
      permanentlyDenied: permanentlyDenied,
      onOpenSettings: onOpenSettings,
      onNotNow: onNotNow,
      extra: AppCard(
        color: AppColors.primaryDeep,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline,
              size: AppSize.iconCard,
              color: AppColors.accent,
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Text(
                Strings.batteryAutostartNote,
                style: AppText.caption.copyWith(color: AppColors.onDarkSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

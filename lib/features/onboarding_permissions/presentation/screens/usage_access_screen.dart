import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../widgets/permission_step.dart';

class UsageAccessScreen extends StatelessWidget {
  const UsageAccessScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return PermissionStep(
      stepNumber: 2,
      totalSteps: 6,
      icon: Icons.bar_chart_outlined,
      title: Strings.usageAccessTitle,
      reason: Strings.usageAccessBody,
      primaryLabel: Strings.usageAccessButton,
      onPrimary: onOpenSettings,
    );
  }
}

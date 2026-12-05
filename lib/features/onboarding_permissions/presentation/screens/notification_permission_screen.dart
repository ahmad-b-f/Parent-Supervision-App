import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../widgets/permission_step.dart';

class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({
    super.key,
    required this.permanentlyDenied,
    required this.onAllow,
    required this.onOpenSettings,
  });

  final bool permanentlyDenied;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return PermissionStep(
      stepNumber: 5,
      totalSteps: 6,
      icon: Icons.notifications_outlined,
      title: Strings.notificationTitle,
      reason: Strings.notificationBody,
      primaryLabel: Strings.notificationButton,
      onPrimary: onAllow,
      permanentlyDenied: permanentlyDenied,
      onOpenSettings: onOpenSettings,
    );
  }
}

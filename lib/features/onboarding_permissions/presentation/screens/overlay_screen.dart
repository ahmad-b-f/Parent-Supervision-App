import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../widgets/permission_step.dart';

class OverlayScreen extends StatelessWidget {
  const OverlayScreen({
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
      stepNumber: 3,
      totalSteps: 6,
      icon: Icons.layers_outlined,
      title: Strings.overlayTitle,
      reason: Strings.overlayBody,
      primaryLabel: Strings.overlayButton,
      onPrimary: onAllow,
      permanentlyDenied: permanentlyDenied,
      onOpenSettings: onOpenSettings,
      onNotNow: onNotNow,
    );
  }
}

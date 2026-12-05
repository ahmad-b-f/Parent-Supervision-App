import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../widgets/permission_step.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({
    super.key,
    required this.whenInUseGranted,
    required this.permanentlyDenied,
    required this.onAllowWhenInUse,
    required this.onAllowAlways,
    required this.onOpenSettings,
    required this.onNotNow,
  });

  final bool whenInUseGranted;
  final bool permanentlyDenied;
  final VoidCallback onAllowWhenInUse;
  final VoidCallback onAllowAlways;
  final VoidCallback onOpenSettings;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    return PermissionStep(
      stepNumber: 4,
      totalSteps: 6,
      icon: Icons.location_on_outlined,
      title: Strings.locationTitle,
      reason: whenInUseGranted
          ? Strings.locationAlwaysBody
          : Strings.locationWhenInUseBody,
      primaryLabel: whenInUseGranted
          ? Strings.locationAlwaysButton
          : Strings.locationWhenInUseButton,
      onPrimary: whenInUseGranted ? onAllowAlways : onAllowWhenInUse,
      permanentlyDenied: permanentlyDenied,
      onOpenSettings: onOpenSettings,
      onNotNow: onNotNow,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/online_badge.dart';
import '../../../../core/widgets/primary_button.dart';

class IncompleteSetupBanner extends StatelessWidget {
  const IncompleteSetupBanner({
    super.key,
    required this.missingText,
    required this.onFix,
  });

  final String missingText;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.accent,
      radius: AppRadius.list,
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: AppSize.iconCard,
            color: AppColors.ink,
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(Strings.setupIncompleteTitle, style: AppText.label),
                const SizedBox(height: AppSpace.s4),
                Text(
                  Strings.setupIncompleteBody(missingText),
                  style: AppText.caption.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          TextButton(
            onPressed: onFix,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: const Text(Strings.fixNow),
          ),
        ],
      ),
    );
  }
}

class MonitoringStatusCard extends StatelessWidget {
  const MonitoringStatusCard({
    super.key,
    required this.running,
    required this.lastSyncAt,
    required this.onStart,
    this.locationSharingOn = false,
    this.onTurnOnLocation,
  });

  final bool running;
  final DateTime? lastSyncAt;
  final VoidCallback onStart;
  final bool locationSharingOn;
  final VoidCallback? onTurnOnLocation;

  @override
  Widget build(BuildContext context) {
    final syncText = lastSyncAt != null
        ? updatedAgo(lastSyncAt!)
        : Strings.monitoringNeverSynced;
    final turnOn = onTurnOnLocation;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(Strings.monitoringTitle, style: AppText.heading),
              ),
              if (running)
                const OnlineBadge(label: Strings.monitoringActive)
              else
                Text(
                  Strings.monitoringStopped,
                  style: AppText.captionBold.copyWith(color: AppColors.danger),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          Text(syncText, style: AppText.caption),
          const SizedBox(height: AppSpace.s8),
          Row(
            children: [
              Expanded(
                child: Text(
                  locationSharingOn
                      ? Strings.locationSharingOn
                      : Strings.locationSharingOff,
                  style: AppText.captionBold.copyWith(
                    color: locationSharingOn
                        ? AppColors.primaryDark
                        : AppColors.muted,
                  ),
                ),
              ),
              if (!locationSharingOn && turnOn != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSize.touch),
                  child: TextButton(
                    onPressed: turnOn,
                    child: const Text(Strings.locationTurnOn),
                  ),
                ),
            ],
          ),
          if (!running) ...[
            const SizedBox(height: AppSpace.s12),
            PrimaryButton(label: Strings.monitoringStart, onPressed: onStart),
          ],
        ],
      ),
    );
  }
}

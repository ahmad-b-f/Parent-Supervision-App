import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/online_badge.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.childName,
    required this.online,
    required this.lastSeen,
    required this.now,
    required this.onAddChild,
  });

  final String childName;
  final bool online;
  final DateTime? lastSeen;
  final DateTime now;
  final VoidCallback onAddChild;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(Strings.monitoringHeader, style: AppText.caption),
              const SizedBox(height: AppSpace.s4),
              Text(
                childName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.title,
              ),
              const SizedBox(height: AppSpace.s8),
              if (online)
                const OnlineBadge(label: Strings.online)
              else
                Text(
                  formatLastSeen(lastSeen, now: now),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.s12),
        IconButton(
          onPressed: onAddChild,
          tooltip: Strings.addChildTooltip,
          style: IconButton.styleFrom(
            minimumSize: const Size(AppSize.touch, AppSize.touch),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              side: const BorderSide(
                color: AppColors.line,
                width: AppSize.borderThin,
              ),
            ),
          ),
          icon: const Icon(Icons.person_add_outlined, size: AppSize.iconNav),
        ),
      ],
    );
  }
}

class DashboardOfflineBanner extends StatelessWidget {
  const DashboardOfflineBanner({
    super.key,
    required this.lastUpdated,
    required this.now,
  });

  final DateTime lastUpdated;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.tile,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s12,
        vertical: AppSpace.s8,
      ),
      borderColor: AppColors.line,
      borderWidth: AppSize.borderThin,
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: AppSize.iconSmall,
            color: AppColors.muted,
          ),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: Text(
              Strings.offlineBannerWithTime(updatedAgo(lastUpdated, now: now)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.captionBold,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardLoadingBody extends StatelessWidget {
  const DashboardLoadingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: AppSpace.s16),
              LoadingSkeleton(height: AppSize.buttonH, radius: AppRadius.tile),
              SizedBox(height: AppSpace.cardGap),
              DashboardSkeletons(),
            ],
          ),
        ),
      ],
    );
  }
}

class DashboardSkeletons extends StatelessWidget {
  const DashboardSkeletons({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeleton(height: AppSize.heroSkeletonH, radius: AppRadius.large),
        SizedBox(height: AppSpace.cardGap),
        LoadingSkeleton(height: AppSize.cardSkeletonH, radius: AppRadius.large),
        SizedBox(height: AppSpace.cardGap),
        LoadingSkeleton(height: AppSize.listSkeletonH, radius: AppRadius.list),
      ],
    );
  }
}

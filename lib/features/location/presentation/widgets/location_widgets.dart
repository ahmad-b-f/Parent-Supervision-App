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
import '../../data/models/location_point.dart';
import '../providers/location_providers.dart';

class LocationHeader extends StatelessWidget {
  const LocationHeader({
    super.key,
    required this.childName,
    required this.online,
    required this.lastSeen,
    required this.now,
  });

  final String childName;
  final bool online;
  final DateTime? lastSeen;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            childName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.title,
          ),
        ),
        const SizedBox(width: AppSpace.s8),
        if (online)
          const OnlineBadge(label: Strings.online)
        else
          Text(formatLastSeen(lastSeen, now: now), style: AppText.caption),
      ],
    );
  }
}

class LocationNoticeBanner extends StatelessWidget {
  const LocationNoticeBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    required this.foreground,
    this.borderColor,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color foreground;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      borderColor: borderColor,
      borderWidth: AppSize.borderThin,
      radius: AppRadius.tile,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s12,
        vertical: AppSpace.s12,
      ),
      child: Row(
        children: [
          Icon(icon, size: AppSize.iconSmall, color: foreground),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: Text(
              text,
              style: AppText.captionBold.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class LocationLoadingSkeletons extends StatelessWidget {
  const LocationLoadingSkeletons({super.key});

  @override
  Widget build(BuildContext context) {
    return const ContentWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppSpace.s16),
          LoadingSkeleton(height: AppSize.mapCardH, radius: AppRadius.large),
          SizedBox(height: AppSpace.cardGap),
          LoadingSkeleton(
            height: AppSize.cardSkeletonH,
            radius: AppRadius.large,
          ),
        ],
      ),
    );
  }
}

class LocationRangeChips extends StatelessWidget {
  const LocationRangeChips({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final HistoryRange selected;
  final ValueChanged<HistoryRange> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final range in HistoryRange.values)
          Semantics(
            button: true,
            selected: range == selected,
            label: range.label,
            child: Material(
              color: range == selected ? AppColors.primary : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.chip),
                side: range == selected
                    ? BorderSide.none
                    : const BorderSide(
                        color: AppColors.line,
                        width: AppSize.borderThin,
                      ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelect(range),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSize.touch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s16,
                      vertical: AppSpace.s12,
                    ),
                    child: Text(
                      range.label,
                      style: AppText.label.copyWith(
                        color: range == selected
                            ? AppColors.surface
                            : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class LocationHistoryRow extends StatelessWidget {
  const LocationHistoryRow({
    super.key,
    required this.point,
    required this.selected,
    required this.showDivider,
    required this.onTap,
  });

  final LocationPoint point;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final acc = point.accuracy;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSize.touch),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s16,
          vertical: AppSpace.s12,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : null,
          border: showDivider
              ? const Border(
                  bottom: BorderSide(
                    color: AppColors.line,
                    width: AppSize.borderThin,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.place_outlined,
              size: AppSize.iconNav,
              color: selected ? AppColors.primaryDark : AppColors.muted,
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatClock(point.recordedAt), style: AppText.bodyBold),
                  if (acc != null) ...[
                    const SizedBox(height: AppSpace.s4),
                    Text(
                      Strings.locationAccuracy(acc.round()),
                      style: AppText.caption,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/usage_bar.dart';
import '../../../dashboard/domain/week_summary.dart';
import '../../data/models/app_limit.dart';
import '../../domain/limit_rules.dart';

class ChildLimitsSection extends StatelessWidget {
  const ChildLimitsSection({
    super.key,
    required this.limits,
    required this.usedSecondsByPackage,
    required this.appNamesByPackage,
    required this.now,
  });

  final List<AppLimit> limits;
  final Map<String, int> usedSecondsByPackage;
  final Map<String, String> appNamesByPackage;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final activeOrScheduled = limits.where((l) => l.enabled).toList()
      ..sort((a, b) {
        final aToday = LimitRules.isActiveToday(a, now) ? 0 : 1;
        final bToday = LimitRules.isActiveToday(b, now) ? 0 : 1;
        if (aToday != bToday) return aToday.compareTo(bToday);
        final aName = appNamesByPackage[a.package] ?? a.package;
        final bName = appNamesByPackage[b.package] ?? b.package;
        return aName.toLowerCase().compareTo(bName.toLowerCase());
      });

    if (activeOrScheduled.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(Strings.yourLimitsTitle, style: AppText.heading),
        const SizedBox(height: AppSpace.s8),
        AppCard(
          radius: AppRadius.list,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < activeOrScheduled.length; i++)
                _ChildLimitRow(
                  limit: activeOrScheduled[i],
                  appName:
                      appNamesByPackage[activeOrScheduled[i].package] ??
                      readablePackageName(activeOrScheduled[i].package),
                  usedSeconds:
                      usedSecondsByPackage[activeOrScheduled[i].package] ?? 0,
                  activeToday: LimitRules.isActiveToday(
                    activeOrScheduled[i],
                    now,
                  ),
                  lockedToday: LimitRules.isLocked(
                    activeOrScheduled[i],
                    usedSecondsByPackage[activeOrScheduled[i].package] ?? 0,
                    now,
                  ),
                  showDivider: i < activeOrScheduled.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChildLimitRow extends StatelessWidget {
  const _ChildLimitRow({
    required this.limit,
    required this.appName,
    required this.usedSeconds,
    required this.activeToday,
    required this.lockedToday,
    required this.showDivider,
  });

  final AppLimit limit;
  final String appName;
  final int usedSeconds;
  final bool activeToday;
  final bool lockedToday;
  final bool showDivider;

  String _trailingText() {
    if (!activeToday) return '';
    if (lockedToday) return Strings.timesUpShort;
    if (limit.dailyMinutes <= 0) return Strings.blockedToday;
    return Strings.limitUsageOf(
      formatSeconds(usedSeconds),
      formatMinutes(limit.dailyMinutes),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSize.touch),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s16,
        vertical: AppSpace.s12,
      ),
      decoration: BoxDecoration(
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
          AppAvatar(name: appName, pkg: limit.package),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyBold,
                ),
                const SizedBox(height: AppSpace.s4),
                if (activeToday)
                  UsageBar(
                    fraction: LimitRules.usageFraction(limit, usedSeconds),
                    semanticLabel: appName,
                  )
                else
                  const Text(Strings.notActiveToday, style: AppText.caption),
              ],
            ),
          ),
          if (activeToday) ...[
            const SizedBox(width: AppSpace.s12),
            Text(
              _trailingText(),
              maxLines: 1,
              style: AppText.captionBold.copyWith(
                color: lockedToday ? AppColors.danger : AppColors.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

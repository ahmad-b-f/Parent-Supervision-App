import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_toggle.dart';
import '../../../../core/widgets/usage_bar.dart';
import '../../data/models/app_limit.dart';
import '../../domain/limit_rules.dart';

class LimitRowCard extends StatelessWidget {
  const LimitRowCard({
    super.key,
    required this.appName,
    required this.package,
    required this.usedSeconds,
    required this.limit,
    required this.showDivider,
    required this.onTap,
    required this.onToggle,
  });

  final String appName;
  final String package;
  final int usedSeconds;
  final AppLimit? limit;
  final bool showDivider;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  String _subtitle() {
    final usedText = formatSeconds(usedSeconds);
    final lim = limit;
    if (lim == null || !lim.enabled) {
      return Strings.appUsedNoLimit(usedText);
    }
    if (lim.dailyMinutes <= 0) {
      return Strings.appUsedBlocked(usedText);
    }
    return Strings.appUsedAndLimit(usedText, formatMinutes(lim.dailyMinutes));
  }

  @override
  Widget build(BuildContext context) {
    final lim = limit;
    final enabled = lim != null && lim.enabled;

    return InkWell(
      onTap: onTap,
      child: Container(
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
            AppAvatar(name: appName, pkg: package),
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
                  Text(
                    _subtitle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                  if (enabled) ...[
                    const SizedBox(height: AppSpace.s8),
                    UsageBar(
                      fraction: LimitRules.usageFraction(lim, usedSeconds),
                      semanticLabel: appName,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            AppToggle(
              value: enabled,
              onChanged: onToggle,
              label: Strings.toggleLimitFor(appName),
            ),
          ],
        ),
      ),
    );
  }
}

class LimitEditorHeaderCard extends StatelessWidget {
  const LimitEditorHeaderCard({
    super.key,
    required this.appName,
    required this.package,
    required this.usedSeconds,
    required this.limit,
    required this.onToggle,
  });

  final String appName;
  final String package;
  final int usedSeconds;
  final AppLimit limit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: appName, pkg: package, size: AppSize.avatarCard),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyL,
                    ),
                    const SizedBox(height: AppSpace.s4),
                    Text(
                      Strings.usedTodayLabel(formatSeconds(usedSeconds)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s8),
              AppToggle(
                value: limit.enabled,
                onChanged: onToggle,
                label: Strings.enableLimitLabel,
              ),
            ],
          ),
          if (limit.enabled) ...[
            const SizedBox(height: AppSpace.s12),
            UsageBar(
              fraction: LimitRules.usageFraction(limit, usedSeconds),
              semanticLabel: appName,
            ),
          ],
        ],
      ),
    );
  }
}

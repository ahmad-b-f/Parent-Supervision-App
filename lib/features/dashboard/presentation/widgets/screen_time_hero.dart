import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../domain/week_summary.dart';
import 'week_chart.dart';

class ScreenTimeHero extends StatelessWidget {
  const ScreenTimeHero({
    super.key,
    required this.totalSeconds,
    this.diffVsYesterdaySeconds,
    this.weekSummary,
    this.subtitle,
  });

  final int totalSeconds;
  final int? diffVsYesterdaySeconds;
  final WeekSummary? weekSummary;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final diff = diffVsYesterdaySeconds;
    final summary = weekSummary;
    final sub = subtitle;

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Strings.todaysScreenTime,
            style: AppText.caption.copyWith(color: AppColors.onDarkMuted),
          ),
          const SizedBox(height: AppSpace.s4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatSeconds(totalSeconds),
              maxLines: 1,
              style: AppText.display.copyWith(color: AppColors.onDark),
            ),
          ),
          if (diff != null) ...[
            const SizedBox(height: AppSpace.s4),
            Text(
              formatDiffMinutes(diff),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.captionBold.copyWith(color: AppColors.accent),
            ),
          ],
          if (sub != null && sub.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s4),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: AppColors.onDarkSoft),
            ),
          ],
          if (summary != null) ...[
            const SizedBox(height: AppSpace.s16),
            WeekChart(summary: summary),
          ],
        ],
      ),
    );
  }
}

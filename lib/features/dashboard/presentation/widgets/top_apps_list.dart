import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_list_row.dart';
import '../../domain/week_summary.dart';

class TopAppsList extends StatelessWidget {
  const TopAppsList({super.key, required this.rankedApps, this.onSeeAll});

  final List<RankedApp> rankedApps;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final seeAllCallback = onSeeAll;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                Strings.mostUsedToday,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.heading,
              ),
            ),
            if (seeAllCallback != null)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touch),
                child: TextButton(
                  onPressed: seeAllCallback,
                  child: const Text(Strings.seeAll),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s8),
        if (rankedApps.isEmpty)
          AppCard(
            radius: AppRadius.list,
            child: Text(
              Strings.noUsageYetToday,
              style: AppText.body.copyWith(color: AppColors.muted),
            ),
          )
        else
          AppCard(
            radius: AppRadius.list,
            child: Column(
              children: [
                for (var i = 0; i < rankedApps.length; i++)
                  AppListRow(
                    name: rankedApps[i].item.appName,
                    pkg: rankedApps[i].item.package,
                    trailing: formatSeconds(rankedApps[i].item.seconds),
                    fraction: rankedApps[i].share,
                    showDivider: i < rankedApps.length - 1,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

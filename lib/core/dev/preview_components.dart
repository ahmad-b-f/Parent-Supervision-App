import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import '../widgets/app_avatar.dart';
import '../widgets/app_card.dart';
import '../widgets/app_list_row.dart';
import '../widgets/app_toggle.dart';
import '../widgets/day_circles.dart';
import '../widgets/hero_card.dart';
import '../widgets/online_badge.dart';
import '../widgets/role_card.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/usage_bar.dart';
import 'theme_preview_screen.dart';

class PreviewControls extends StatefulWidget {
  const PreviewControls({super.key});

  @override
  State<PreviewControls> createState() => _PreviewControlsState();
}

class _PreviewControlsState extends State<PreviewControls> {
  bool _on = true;
  bool _off = false;
  int _seg = 0;
  int _role = 0;
  Set<int> _days = {1, 2, 3, 4, 5};

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devControls,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppToggle(
                value: _on,
                label: Strings.devToggleOn,
                onChanged: (v) => setState(() => _on = v),
              ),
              const Expanded(
                child: Text(Strings.devToggleOn, style: AppText.body),
              ),
              AppToggle(
                value: _off,
                label: Strings.devToggleOff,
                onChanged: (v) => setState(() => _off = v),
              ),
              const Expanded(
                child: Text(Strings.devToggleOff, style: AppText.body),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          DayCircles(
            selected: _days,
            onChanged: (v) => setState(() => _days = v),
          ),
          const SizedBox(height: AppSpace.s12),
          SegmentedTabs(
            labels: const [Strings.devSegA, Strings.devSegB],
            index: _seg,
            onChanged: (v) => setState(() => _seg = v),
          ),
          const SizedBox(height: AppSpace.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RoleCard(
                  icon: Icons.family_restroom_outlined,
                  title: Strings.devRoleParent,
                  description: Strings.devRoleParentInfo,
                  selected: _role == 0,
                  onTap: () => setState(() => _role = 0),
                ),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: RoleCard(
                  icon: Icons.child_care_outlined,
                  title: Strings.devRoleChild,
                  description: Strings.devRoleChildInfo,
                  selected: _role == 1,
                  onTap: () => setState(() => _role = 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PreviewCards extends StatelessWidget {
  const PreviewCards({super.key});

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devCards,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.devHeroLabel,
                  style: AppText.caption.copyWith(color: AppColors.onDarkMuted),
                ),
                Text(
                  Strings.devHeroValue,
                  style: AppText.display.copyWith(color: AppColors.onDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.cardGap),
          const AppCard(
            radius: AppRadius.list,
            child: Column(
              children: [
                AppListRow(
                  name: Strings.devAppName,
                  pkg: Strings.devAppPkg,
                  trailing: Strings.devTimeA,
                  fraction: 0.5,
                ),
                AppListRow(
                  name: Strings.devAppNameTwo,
                  pkg: Strings.devAppPkgTwo,
                  trailing: Strings.devTimeB,
                  fraction: 0.9,
                ),
                AppListRow(
                  name: Strings.devAppNameThree,
                  pkg: Strings.devAppPkgThree,
                  trailing: Strings.devTimeC,
                  fraction: 1,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.cardGap),
          const Wrap(
            spacing: AppSpace.s12,
            runSpacing: AppSpace.s12,
            children: [
              AppAvatar(
                name: Strings.devAppName,
                pkg: Strings.devAppPkg,
                size: AppSize.avatarCard,
              ),
              AppAvatar(
                name: Strings.devAppNameTwo,
                pkg: Strings.devAppPkgTwo,
                size: AppSize.avatarCard,
              ),
              AppAvatar(
                name: Strings.devAppNameThree,
                pkg: Strings.devAppPkgThree,
                size: AppSize.avatarCard,
              ),
              AppAvatar(
                name: Strings.devAppNameFour,
                pkg: Strings.devAppPkgFour,
                size: AppSize.avatarCard,
              ),
              AppAvatar(
                name: Strings.devAppNameFive,
                pkg: Strings.devAppPkgFive,
                size: AppSize.avatarCard,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.cardGap),
          const Text(Strings.devUsage50, style: AppText.caption),
          const SizedBox(height: AppSpace.s4),
          const UsageBar(fraction: 0.5),
          const SizedBox(height: AppSpace.s12),
          const Text(Strings.devUsage90, style: AppText.caption),
          const SizedBox(height: AppSpace.s4),
          const UsageBar(fraction: 0.9),
          const SizedBox(height: AppSpace.s12),
          const Text(Strings.devUsage100, style: AppText.caption),
          const SizedBox(height: AppSpace.s4),
          const UsageBar(fraction: 1),
          const SizedBox(height: AppSpace.cardGap),
          const OnlineBadge(label: Strings.online),
        ],
      ),
    );
  }
}

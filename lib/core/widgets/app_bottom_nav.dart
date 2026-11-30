import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class NavItem {
  const NavItem({required this.icon, required this.label, this.badge = 0});

  final IconData icon;
  final String label;
  final int badge;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSize.navH,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.line, width: AppSize.borderThin),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(child: _tab(items[i], i == index, i)),
        ],
      ),
    );
  }

  Widget _tab(NavItem item, bool active, int i) {
    final color = active ? AppColors.primary : AppColors.muted;
    final badge = item.badge;
    return Semantics(
      button: true,
      selected: active,
      label: badge > 0 ? '${item.label}, $badge ${Strings.unread}' : item.label,
      child: InkWell(
        onTap: () => onTap(i),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(item.icon, size: AppSize.iconNav, color: color),
                    if (badge > 0)
                      Positioned(
                        right: -AppSpace.s12,
                        top: -AppSpace.s4,
                        child: _Badge(count: badge),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: AppText.tiny.copyWith(
                      color: color,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  static const _cap = 99;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSize.badgeMin,
        minHeight: AppSize.badgeMin,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        count > _cap ? '$_cap+' : '$count',
        textScaler: TextScaler.noScaling,
        style: AppText.badge,
      ),
    );
  }
}

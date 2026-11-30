import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppSize.anim,
          curve: Curves.easeInOut,
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpace.s14),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryTint : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.list),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.lineStrong,
              width: AppSize.borderBold,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: AppSize.iconCard,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(height: AppSpace.s8),
              Text(title, style: AppText.heading),
              const SizedBox(height: AppSpace.s4),
              Text(description, style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}

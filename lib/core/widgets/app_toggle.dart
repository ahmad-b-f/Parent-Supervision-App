import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';

class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  static const _pad = (AppSize.toggleH - AppSize.knob) / 2;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      toggled: value,
      enabled: onChanged != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: AppSize.touch,
          height: AppSize.touch,
          child: Center(
            child: AnimatedContainer(
              duration: AppSize.anim,
              curve: Curves.easeInOut,
              width: AppSize.toggleW,
              height: AppSize.toggleH,
              padding: const EdgeInsets.all(_pad),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? AppColors.primary : AppColors.off,
                borderRadius: BorderRadius.circular(AppSize.toggleH),
              ),
              child: Container(
                width: AppSize.knob,
                height: AppSize.knob,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

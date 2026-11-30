import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';

class UsageBar extends StatelessWidget {
  const UsageBar({super.key, required this.fraction, this.semanticLabel});

  final double fraction;
  final String? semanticLabel;

  static Color colorFor(double fraction) {
    if (fraction >= 1) return AppColors.danger;
    if (fraction >= 0.9) return AppColors.accent;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final fill = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(fraction * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Container(
            height: AppSize.barH,
            color: AppColors.line,
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: AppSize.anim,
              curve: Curves.easeInOut,
              widthFactor: fill,
              heightFactor: 1,
              child: ColoredBox(color: colorFor(fraction)),
            ),
          ),
        ),
      ),
    );
  }
}

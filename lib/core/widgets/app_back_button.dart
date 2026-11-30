import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: Strings.back,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: AppSize.touch,
          height: AppSize.touch,
          child: Center(
            child: Container(
              width: AppSize.backCircle,
              height: AppSize.backCircle,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                size: AppSize.iconNav,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

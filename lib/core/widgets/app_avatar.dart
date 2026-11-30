import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import '../utils/extensions.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    required this.pkg,
    this.size = AppSize.avatarList,
  });

  final String name;
  final String pkg;
  final double size;

  Color get _color {
    final sum = pkg.codeUnits.fold<int>(0, (a, b) => a + b);
    return AppColors.avatars[sum % AppColors.avatars.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: ExcludeSemantics(
        child: Text(
          name.initial,
          textScaler: TextScaler.noScaling,
          style: AppText.label.copyWith(color: AppColors.surface),
        ),
      ),
    );
  }
}

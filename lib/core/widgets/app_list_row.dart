import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import 'app_avatar.dart';
import 'usage_bar.dart';

class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.name,
    required this.pkg,
    required this.trailing,
    this.fraction,
    this.showDivider = true,
    this.onTap,
  });

  final String name;
  final String pkg;
  final String trailing;
  final double? fraction;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final frac = fraction;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSize.touch),
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s12),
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
            AppAvatar(name: name, pkg: pkg),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyBold.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (frac != null) ...[
                    const SizedBox(height: AppSpace.s8),
                    UsageBar(fraction: frac, semanticLabel: name),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s12),
            Text(
              trailing,
              maxLines: 1,
              style: AppText.bodyBold.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

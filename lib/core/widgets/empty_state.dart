import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSize.iconEmpty, color: AppColors.off),
            const SizedBox(height: AppSpace.s16),
            Text(title, textAlign: TextAlign.center, style: AppText.heading),
            const SizedBox(height: AppSpace.s8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.muted),
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpace.s24),
              PrimaryButton(label: label, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

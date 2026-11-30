import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.message = Strings.genericError,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: AppSize.iconEmpty,
              color: AppColors.danger,
            ),
            const SizedBox(height: AppSpace.s16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.inkSoft),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpace.s24),
              PrimaryButton(label: Strings.retry, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

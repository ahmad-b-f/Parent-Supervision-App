import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSize.buttonH,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          textStyle: const WidgetStatePropertyAll(AppText.button),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (loading) return AppColors.primary;
            if (states.contains(WidgetState.disabled)) return AppColors.off;
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryDark;
            }
            return AppColors.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) && !loading
                ? AppColors.muted
                : AppColors.surface,
          ),
        ),
        child: loading
            ? const SizedBox(
                width: AppSize.spinner,
                height: AppSize.spinner,
                child: CircularProgressIndicator(
                  strokeWidth: AppSize.spinnerStroke,
                  color: AppColors.surface,
                ),
              )
            : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

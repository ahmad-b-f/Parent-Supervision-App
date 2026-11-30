import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.maxLength,
    this.suffixIcon,
    this.autofillHints,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final int? maxLength;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.input),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: AppSpace.s8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          maxLength: maxLength,
          autofillHints: autofillHints,
          style: AppText.body,
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            hintText: hint,
            hintStyle: AppText.body.copyWith(color: AppColors.muted),
            errorText: errorText,
            errorStyle: AppText.caption.copyWith(color: AppColors.danger),
            filled: true,
            fillColor: AppColors.surface,
            suffixIcon: suffixIcon,
            constraints: const BoxConstraints(minHeight: AppSize.inputH),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s16,
              vertical: AppSpace.s14,
            ),
            enabledBorder: _border(AppColors.lineStrong, AppSize.border),
            focusedBorder: _border(AppColors.primary, AppSize.borderBold),
            errorBorder: _border(AppColors.danger, AppSize.border),
            focusedErrorBorder: _border(AppColors.danger, AppSize.borderBold),
          ),
        ),
      ],
    );
  }
}

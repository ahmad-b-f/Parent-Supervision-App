import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import '../widgets/app_field.dart';
import '../widgets/danger_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import 'theme_preview_screen.dart';

class PreviewColors extends StatelessWidget {
  const PreviewColors({super.key});

  static const _swatches = <(String, Color)>[
    ('primary', AppColors.primary),
    ('primaryDeep', AppColors.primaryDeep),
    ('primaryDark', AppColors.primaryDark),
    ('primaryTint', AppColors.primaryTint),
    ('chartMuted', AppColors.chartMuted),
    ('accent', AppColors.accent),
    ('danger', AppColors.danger),
    ('background', AppColors.background),
    ('backdrop', AppColors.backdrop),
    ('surface', AppColors.surface),
    ('ink', AppColors.ink),
    ('inkSoft', AppColors.inkSoft),
    ('muted', AppColors.muted),
    ('line', AppColors.line),
    ('lineStrong', AppColors.lineStrong),
    ('off', AppColors.off),
    ('onDark', AppColors.onDark),
    ('onDarkSoft', AppColors.onDarkSoft),
    ('onDarkMuted', AppColors.onDarkMuted),
  ];

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devColors,
      child: Wrap(
        spacing: AppSpace.s12,
        runSpacing: AppSpace.s12,
        children: [
          for (final s in _swatches) _Swatch(name: s.$1, color: s.$2),
          for (var i = 0; i < AppColors.avatars.length; i++)
            _Swatch(name: 'avatar$i', color: AppColors.avatars[i]),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSize.swatch + AppSpace.s32,
      child: Column(
        children: [
          Container(
            height: AppSize.swatch,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(
                color: AppColors.lineStrong,
                width: AppSize.borderThin,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.tiny,
          ),
        ],
      ),
    );
  }
}

class PreviewTypography extends StatelessWidget {
  const PreviewTypography({super.key});

  static const _styles = <(String, TextStyle)>[
    ('display', AppText.display),
    ('title', AppText.title),
    ('titleSmall', AppText.titleSmall),
    ('heading', AppText.heading),
    ('button', AppText.button),
    ('bodyL', AppText.bodyL),
    ('body', AppText.body),
    ('bodyBold', AppText.bodyBold),
    ('label', AppText.label),
    ('caption', AppText.caption),
    ('captionBold', AppText.captionBold),
    ('tiny', AppText.tiny),
  ];

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devTypography,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in _styles) ...[
            Text(s.$1, style: AppText.tiny),
            Text(Strings.devSample, style: s.$2),
            const SizedBox(height: AppSpace.s8),
          ],
        ],
      ),
    );
  }
}

class PreviewButtons extends StatelessWidget {
  const PreviewButtons({super.key});

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return PreviewSection(
      title: Strings.devButtons,
      child: Column(
        children: [
          PrimaryButton(label: Strings.devPrimary, onPressed: noop),
          const SizedBox(height: AppSpace.s12),
          const PrimaryButton(label: Strings.devDisabled, onPressed: null),
          const SizedBox(height: AppSpace.s12),
          PrimaryButton(
            label: Strings.devLoading,
            onPressed: noop,
            loading: true,
          ),
          const SizedBox(height: AppSpace.s12),
          SecondaryButton(label: Strings.devSecondary, onPressed: noop),
          const SizedBox(height: AppSpace.s12),
          DangerButton(label: Strings.devDanger, onPressed: noop),
          const SizedBox(height: AppSpace.s12),
          TextButton(onPressed: noop, child: const Text(Strings.devTextButton)),
        ],
      ),
    );
  }
}

class PreviewFields extends StatelessWidget {
  const PreviewFields({super.key});

  @override
  Widget build(BuildContext context) {
    return const PreviewSection(
      title: Strings.devFields,
      child: Column(
        children: [
          AppField(label: Strings.devNormal, hint: Strings.devHint),
          SizedBox(height: AppSpace.s14),
          AppField(label: Strings.devFocused, hint: Strings.devHint),
          SizedBox(height: AppSpace.s14),
          AppField(
            label: Strings.devError,
            hint: Strings.devHint,
            errorText: Strings.devErrorText,
          ),
        ],
      ),
    );
  }
}

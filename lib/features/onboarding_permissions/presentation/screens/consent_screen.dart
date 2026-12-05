import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/primary_button.dart';

class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key, required this.onAgreed, this.onSignOut});

  final VoidCallback onAgreed;
  final VoidCallback? onSignOut;

  static const _canSee = [
    Strings.consentCanSee1,
    Strings.consentCanSee2,
    Strings.consentCanSee3,
    Strings.consentCanSee4,
  ];

  static const _cannotSee = [
    Strings.consentCannotSee1,
    Strings.consentCannotSee2,
    Strings.consentCannotSee3,
    Strings.consentCannotSee4,
    Strings.consentCannotSee5,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    Strings.stepOf(1, 6),
                    textAlign: TextAlign.center,
                    style: AppText.label.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpace.s12),
                  const Text(
                    Strings.consentTitle,
                    textAlign: TextAlign.center,
                    style: AppText.title,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Text(
                    Strings.consentSubtitle,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpace.s18),
                  _SectionCard(
                    title: Strings.consentCanSeeTitle,
                    items: _canSee,
                    icon: Icons.visibility_outlined,
                    iconColor: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpace.cardGap),
                  _SectionCard(
                    title: Strings.consentCannotSeeTitle,
                    items: _cannotSee,
                    icon: Icons.lock_outline,
                    iconColor: AppColors.muted,
                  ),
                  const SizedBox(height: AppSpace.s24),
                  PrimaryButton(
                    label: Strings.consentAgreeButton,
                    onPressed: onAgreed,
                  ),
                  if (onSignOut != null) ...[
                    const SizedBox(height: AppSpace.s12),
                    Center(
                      child: TextButton(
                        onPressed: onSignOut,
                        child: const Text(Strings.signOut),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.items,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final List<String> items;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.heading),
          const SizedBox(height: AppSpace.s12),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.s8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: AppSize.iconNav, color: iconColor),
                const SizedBox(width: AppSpace.s12),
                Expanded(child: Text(items[i], style: AppText.body)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

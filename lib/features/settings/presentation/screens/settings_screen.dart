import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Temporary minimal Settings screen for both parent and child roles.
/// Will be replaced with the full settings feature in M10.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.navSettings),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile?.fullName ?? '', style: AppText.heading),
                    const SizedBox(height: AppSpace.s4),
                    Text(
                      profile?.role.label ?? '',
                      style: AppText.caption.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SecondaryButton(
                label: Strings.signOut,
                onPressed: () {
                  ref.read(authControllerProvider.notifier).signOut();
                },
              ),
              const SizedBox(height: AppSpace.s24),
            ],
          ),
        ),
      ),
    );
  }
}

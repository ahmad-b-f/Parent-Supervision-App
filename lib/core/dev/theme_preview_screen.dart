import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import '../widgets/app_back_button.dart';
import '../widgets/content_width.dart';
import 'preview_basics.dart';
import 'preview_components.dart';
import 'preview_states.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppSize.touch + AppSpace.s8,
        title: const Text(Strings.devTitle),
      ),
      body: SafeArea(
        child: ListView(
          children: const [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PreviewColors(),
                  PreviewTypography(),
                  PreviewButtons(),
                  PreviewFields(),
                  PreviewControls(),
                  PreviewCards(),
                  PreviewChat(),
                  PreviewStates(),
                  PreviewNav(),
                  SizedBox(height: AppSpace.s32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PreviewSection extends StatelessWidget {
  const PreviewSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.heading.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpace.s12),
          child,
        ],
      ),
    );
  }
}

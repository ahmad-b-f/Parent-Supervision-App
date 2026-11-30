import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/strings.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/content_width.dart';
import '../widgets/shield_logo.dart';
import 'routes.dart';

class ConfigMissingScreen extends StatelessWidget {
  const ConfigMissingScreen({super.key});

  static const _steps = [
    Strings.configStep1,
    Strings.configStep2,
    Strings.configStep3,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ContentWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ShieldLogo(size: AppSize.logoAuth),
                  const SizedBox(height: AppSpace.s24),
                  const Text(
                    Strings.configTitle,
                    textAlign: TextAlign.center,
                    style: AppText.title,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  const Text(
                    Strings.configBody,
                    textAlign: TextAlign.center,
                    style: AppText.body,
                  ),
                  const SizedBox(height: AppSpace.s24),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpace.s12),
                          Text('${i + 1}. ${_steps[i]}', style: AppText.body),
                        ],
                      ],
                    ),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: AppSpace.s16),
                    TextButton(
                      onPressed: () => context.push(Routes.devTheme),
                      child: const Text(Strings.devPreviewButton),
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

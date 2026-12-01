import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';

/// Temporary child home screen for M2. Replaced in M4.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linksAsync = ref.watch(linksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.navHome),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: linksAsync.when(
          loading: () => const ContentWidth(
            child: Column(
              children: [
                SizedBox(height: AppSpace.s16),
                LoadingSkeleton(
                  height: AppSize.buttonH,
                  radius: AppRadius.list,
                ),
              ],
            ),
          ),
          error: (err, _) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(linksProvider),
          ),
          data: (links) {
            final link = links.isNotEmpty ? links.first : null;
            final parentName = link?.parentName ?? '';

            return SingleChildScrollView(
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpace.s16),
                    AppCard(
                      child: Row(
                        children: [
                          AppAvatar(
                            name: parentName,
                            pkg: link?.parentId ?? '',
                            size: AppSize.avatarCard,
                          ),
                          const SizedBox(width: AppSpace.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Strings.linkedWith(parentName),
                                  style: AppText.heading,
                                ),
                                const SizedBox(height: AppSpace.s4),
                                Text(
                                  Strings.childHomeSubtitle,
                                  style: AppText.caption.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

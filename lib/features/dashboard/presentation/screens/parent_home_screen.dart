import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';

/// Temporary parent home screen for M2. Replaced in M4.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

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
                SizedBox(height: AppSpace.s12),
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
            if (links.isEmpty) {
              return EmptyState(
                icon: Icons.family_restroom_outlined,
                title: Strings.parentEmptyTitle,
                message: Strings.parentEmptyBody,
                actionLabel: Strings.parentAddChild,
                onAction: () => context.push(Routes.parentPair),
              );
            }

            return ListView(
              children: [
                ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpace.s8),
                      const Text(
                        Strings.parentLinkedChildren,
                        style: AppText.heading,
                      ),
                      const SizedBox(height: AppSpace.s12),
                      for (final link in links) ...[
                        AppCard(
                          radius: AppRadius.list,
                          child: Row(
                            children: [
                              AppAvatar(
                                name: link.childName,
                                pkg: link.childId,
                                size: AppSize.avatarCard,
                              ),
                              const SizedBox(width: AppSpace.s12),
                              Expanded(
                                child: Text(
                                  link.childName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.bodyL,
                                ),
                              ),
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: AppSize.iconNav,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpace.cardGap),
                      ],
                      const SizedBox(height: AppSpace.s8),
                      SecondaryButton(
                        label: Strings.parentAddAnotherChild,
                        onPressed: () => context.push(Routes.parentPair),
                      ),
                      const SizedBox(height: AppSpace.s24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_space.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import 'theme_preview_screen.dart';

class PreviewChat extends StatelessWidget {
  const PreviewChat({super.key});

  @override
  Widget build(BuildContext context) {
    return const PreviewSection(
      title: Strings.devChat,
      child: Column(
        children: [
          ChatBubble(
            text: Strings.devBubbleOther,
            time: Strings.devBubbleTime,
            own: false,
          ),
          ChatBubble(
            text: Strings.devBubbleOwn,
            time: Strings.devBubbleTime,
            own: true,
            seen: true,
            topGap: AppSpace.s12,
          ),
        ],
      ),
    );
  }
}

class PreviewStates extends StatelessWidget {
  const PreviewStates({super.key});

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devStates,
      child: Column(
        children: [
          EmptyState(
            icon: Icons.inbox_outlined,
            title: Strings.devEmptyTitle,
            message: Strings.devEmptyMessage,
            actionLabel: Strings.devEmptyAction,
            onAction: () {},
          ),
          ErrorView(onRetry: () {}),
          const SizedBox(height: AppSpace.s16),
          const LoadingSkeleton(
            height: AppSize.buttonH,
            radius: AppRadius.button,
          ),
          const SizedBox(height: AppSpace.s12),
          const LoadingSkeleton(height: AppSpace.s18, width: AppSize.touch * 3),
        ],
      ),
    );
  }
}

class PreviewNav extends StatefulWidget {
  const PreviewNav({super.key});

  @override
  State<PreviewNav> createState() => _PreviewNavState();
}

class _PreviewNavState extends State<PreviewNav> {
  int _index = 0;

  static const _items = [
    NavItem(icon: Icons.home_outlined, label: Strings.navHome),
    NavItem(icon: Icons.apps_outlined, label: Strings.navApps),
    NavItem(icon: Icons.location_on_outlined, label: Strings.navLocation),
    NavItem(icon: Icons.chat_bubble_outline, label: Strings.navChat, badge: 3),
    NavItem(icon: Icons.settings_outlined, label: Strings.navSettings),
  ];

  @override
  Widget build(BuildContext context) {
    return PreviewSection(
      title: Strings.devNav,
      child: AppBottomNav(
        items: _items,
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

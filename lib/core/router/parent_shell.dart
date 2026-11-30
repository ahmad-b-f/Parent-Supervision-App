import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/strings.dart';
import '../widgets/app_bottom_nav.dart';

class ParentShell extends StatelessWidget {
  const ParentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    NavItem(icon: Icons.home_outlined, label: Strings.navHome),
    NavItem(icon: Icons.apps_outlined, label: Strings.navApps),
    NavItem(icon: Icons.location_on_outlined, label: Strings.navLocation),
    NavItem(icon: Icons.chat_bubble_outline, label: Strings.navChat),
    NavItem(icon: Icons.settings_outlined, label: Strings.navSettings),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        items: _items,
        index: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

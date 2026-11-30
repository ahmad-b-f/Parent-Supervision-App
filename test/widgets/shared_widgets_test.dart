import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/dev/theme_preview_screen.dart';
import 'package:safescreen/core/router/config_missing_screen.dart';
import 'package:safescreen/core/theme/app_colors.dart';
import 'package:safescreen/core/theme/app_theme.dart';
import 'package:safescreen/core/widgets/app_avatar.dart';
import 'package:safescreen/core/widgets/app_back_button.dart';
import 'package:safescreen/core/widgets/app_bottom_nav.dart';
import 'package:safescreen/core/widgets/app_card.dart';
import 'package:safescreen/core/widgets/app_field.dart';
import 'package:safescreen/core/widgets/app_list_row.dart';
import 'package:safescreen/core/widgets/app_toggle.dart';
import 'package:safescreen/core/widgets/chat_bubble.dart';
import 'package:safescreen/core/widgets/danger_button.dart';
import 'package:safescreen/core/widgets/day_circles.dart';
import 'package:safescreen/core/widgets/empty_state.dart';
import 'package:safescreen/core/widgets/error_view.dart';
import 'package:safescreen/core/widgets/hero_card.dart';
import 'package:safescreen/core/widgets/loading_skeleton.dart';
import 'package:safescreen/core/widgets/online_badge.dart';
import 'package:safescreen/core/widgets/primary_button.dart';
import 'package:safescreen/core/widgets/role_card.dart';
import 'package:safescreen/core/widgets/secondary_button.dart';
import 'package:safescreen/core/widgets/segmented_tabs.dart';
import 'package:safescreen/core/widgets/shield_logo.dart';
import 'package:safescreen/core/widgets/usage_bar.dart';
import 'package:safescreen/features/auth/presentation/screens/splash_screen.dart';

const _longName = 'A very long application name that must not overflow';

final _cases = <String, Widget Function()>{
  'PrimaryButton': () => PrimaryButton(label: _longName, onPressed: () {}),
  'PrimaryButton loading': () =>
      PrimaryButton(label: 'x', onPressed: () {}, loading: true),
  'SecondaryButton': () => SecondaryButton(label: _longName, onPressed: () {}),
  'DangerButton': () => DangerButton(label: _longName, onPressed: () {}),
  'AppField': () => const AppField(label: 'Email', errorText: 'Required'),
  'AppCard': () => const AppCard(child: Text(_longName)),
  'HeroCard': () => const HeroCard(child: Text(_longName)),
  'AppListRow': () => const AppListRow(
    name: _longName,
    pkg: 'a.b',
    trailing: '12h 59m',
    fraction: 0.9,
  ),
  'AppToggle': () => AppToggle(value: true, onChanged: (_) {}, label: 'x'),
  'DayCircles': () => DayCircles(selected: const {1, 3, 7}, onChanged: (_) {}),
  'OnlineBadge': () => const OnlineBadge(label: _longName),
  'AppBottomNav': () => AppBottomNav(
    index: 0,
    onTap: (_) {},
    items: const [
      NavItem(icon: Icons.home_outlined, label: 'Home'),
      NavItem(icon: Icons.apps_outlined, label: 'Apps'),
      NavItem(icon: Icons.location_on_outlined, label: 'Location'),
      NavItem(icon: Icons.chat_bubble_outline, label: 'Chat', badge: 120),
      NavItem(icon: Icons.settings_outlined, label: 'Settings'),
    ],
  ),
  'AppBackButton': () => const AppBackButton(),
  'AppAvatar': () => const AppAvatar(name: 'Maps', pkg: 'a.b'),
  'UsageBar 50': () => const UsageBar(fraction: 0.5),
  'UsageBar 90': () => const UsageBar(fraction: 0.9),
  'UsageBar 100': () => const UsageBar(fraction: 1),
  'SegmentedTabs': () => SegmentedTabs(
    labels: const ['Sign up', 'Log in'],
    index: 0,
    onChanged: (_) {},
  ),
  'RoleCard': () => RoleCard(
    icon: Icons.person_outline,
    title: 'Parent',
    description: _longName,
    selected: true,
    onTap: () {},
  ),
  'ShieldLogo': () => const ShieldLogo(size: 112),
  'EmptyState': () => EmptyState(
    icon: Icons.inbox_outlined,
    title: _longName,
    message: _longName,
    actionLabel: 'Go',
    onAction: () {},
  ),
  'ErrorView': () => ErrorView(onRetry: () {}),
  'LoadingSkeleton': () => const LoadingSkeleton(height: 20),
  'ChatBubble other': () =>
      const ChatBubble(text: _longName, time: '9:41 AM', own: false),
  'ChatBubble own': () =>
      const ChatBubble(text: _longName, time: '9:41 AM', own: true, seen: true),
};

Future<void> _pump(WidgetTester t, Widget child, double width) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: const TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.all(18), child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pump();
}

void main() {
  for (final width in [320.0, 411.0]) {
    for (final entry in _cases.entries) {
      testWidgets('${entry.key} renders at $width', (t) async {
        await _pump(t, entry.value(), width);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('screens render at $width', (t) async {
      for (final screen in const [
        ThemePreviewScreen(),
        ConfigMissingScreen(),
        SplashScreen(),
      ]) {
        await _pump(t, SizedBox(height: 2000, child: screen), width);
        expect(t.takeException(), isNull);
      }
    });
  }

  test('usage bar color changes at 90 and 100 percent', () {
    expect(UsageBar.colorFor(0.89), AppColors.primary);
    expect(UsageBar.colorFor(0.9), AppColors.accent);
    expect(UsageBar.colorFor(1), AppColors.danger);
  });
}

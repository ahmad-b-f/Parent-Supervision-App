import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../location/presentation/widgets/home_location_card.dart';
import '../../../pairing/data/models/link.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../../data/models/daily_total.dart';
import '../../data/models/device_status.dart';
import '../../data/models/usage_item.dart';
import '../../domain/week_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/child_switcher.dart';
import '../widgets/current_app_card.dart';
import '../widgets/dashboard_sections.dart';
import '../widgets/screen_time_hero.dart';
import '../widgets/top_apps_list.dart';

class ParentHomeScreen extends ConsumerStatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  ConsumerState<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends ConsumerState<ParentHomeScreen>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;
  DateTime _lastLoadedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    _stopTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshActiveChild(includeStatus: true);
      _startTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _stopTimer();
    }
  }

  void _startTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      _refreshActiveChild(includeStatus: false);
    });
  }

  void _stopTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  void _refreshActiveChild({required bool includeStatus}) {
    final child = ref.read(effectiveSelectedChildProvider);
    if (child == null) return;
    ref.invalidate(todayUsageProvider(child.childId));
    ref.invalidate(weekTotalsProvider(child.childId));
    if (includeStatus) ref.invalidate(deviceStatusProvider(child.childId));
    if (mounted) setState(() => _lastLoadedAt = ref.read(clockProvider)());
  }

  Future<void> _onPullRefresh(String? childId) async {
    ref.invalidate(linksProvider);
    if (childId != null) {
      ref.invalidate(deviceStatusProvider(childId));
      ref.invalidate(todayUsageProvider(childId));
      ref.invalidate(weekTotalsProvider(childId));
      await Future.wait([
        ref
            .read(todayUsageProvider(childId).future)
            .catchError((_) => const <UsageItem>[]),
        ref
            .read(weekTotalsProvider(childId).future)
            .catchError((_) => const <DailyTotal>[]),
      ]);
    }
    if (mounted) setState(() => _lastLoadedAt = ref.read(clockProvider)());
  }

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(linksProvider);
    final selected = ref.watch(effectiveSelectedChildProvider);

    return Scaffold(
      body: SafeArea(child: _buildBody(context, linksAsync, selected)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncValue<List<Link>> linksAsync,
    Link? selected,
  ) {
    final links = linksAsync.hasValue ? linksAsync.value : null;
    if (linksAsync.isLoading && links == null) {
      return const DashboardLoadingBody();
    }
    if (linksAsync.hasError && links == null) {
      return ErrorView(
        message: AppError.from(linksAsync.error!).message,
        onRetry: () => ref.invalidate(linksProvider),
      );
    }
    if (links == null || links.isEmpty || selected == null) {
      return EmptyState(
        icon: Icons.family_restroom_outlined,
        title: Strings.parentEmptyTitle,
        message: Strings.parentEmptyBody,
        actionLabel: Strings.parentAddChild,
        onAction: () => context.push(Routes.parentPair),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _onPullRefresh(selected.childId),
      child: _ChildDashboardView(
        links: links,
        child: selected,
        lastLoadedAt: _lastLoadedAt,
        onRetry: () => _refreshActiveChild(includeStatus: true),
      ),
    );
  }
}

class _ChildDashboardView extends ConsumerWidget {
  const _ChildDashboardView({
    required this.links,
    required this.child,
    required this.lastLoadedAt,
    required this.onRetry,
  });

  final List<Link> links;
  final Link child;
  final DateTime lastLoadedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final statusAsync = ref.watch(deviceStatusProvider(child.childId));
    final usageAsync = ref.watch(todayUsageProvider(child.childId));
    final weekAsync = ref.watch(weekTotalsProvider(child.childId));

    final status = statusAsync.hasValue ? statusAsync.value : null;
    final usage = usageAsync.hasValue ? usageAsync.value : null;
    final week = weekAsync.hasValue ? weekAsync.value : null;

    final hasData =
        status != null ||
        (usage != null && usage.isNotEmpty) ||
        (week != null && week.isNotEmpty);
    final anyLoading =
        statusAsync.isLoading || usageAsync.isLoading || weekAsync.isLoading;
    final firstError = statusAsync.error ?? usageAsync.error ?? weekAsync.error;
    final online = isDeviceOnline(status?.lastSeen, now: now);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s12),
              DashboardHeader(
                childName: child.childName,
                online: online,
                lastSeen: status?.lastSeen,
                now: now,
                onAddChild: () => context.push(Routes.parentPair),
              ),
              if (links.length > 1) ...[
                const SizedBox(height: AppSpace.s12),
                ChildSwitcher(
                  links: links,
                  selectedChildId: child.childId,
                  onSelect: (id) =>
                      ref.read(selectedChildIdProvider.notifier).select(id),
                ),
              ],
              const SizedBox(height: AppSpace.cardGap),
              if (firstError != null && hasData) ...[
                DashboardOfflineBanner(
                  lastUpdated: status?.lastSeen ?? lastLoadedAt,
                  now: now,
                ),
                const SizedBox(height: AppSpace.cardGap),
              ],
              ..._buildContent(
                context: context,
                now: now,
                status: status,
                usage: usage,
                week: week,
                online: online,
                anyLoading: anyLoading,
                hasData: hasData,
                firstError: firstError,
              ),
              const SizedBox(height: AppSpace.s24),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildContent({
    required BuildContext context,
    required DateTime now,
    required DeviceStatus? status,
    required List<UsageItem>? usage,
    required List<DailyTotal>? week,
    required bool online,
    required bool anyLoading,
    required bool hasData,
    required Object? firstError,
  }) {
    if (!hasData && anyLoading) {
      return const [DashboardSkeletons()];
    }
    if (!hasData && firstError != null) {
      return [
        ErrorView(message: AppError.from(firstError).message, onRetry: onRetry),
      ];
    }
    if (!hasData) {
      return [
        EmptyState(
          icon: Icons.phone_android_outlined,
          title: Strings.waitingFirstReportTitle,
          message: Strings.waitingFirstReportBody(child.childName),
        ),
      ];
    }

    final usageList = usage ?? const <UsageItem>[];
    final weekList = week ?? const <DailyTotal>[];
    final todayHasRow = weekList.any((t) => isSameDay(t.day, now));
    final usageSum = usageList.fold<int>(0, (s, item) => s + item.seconds);
    final summary = buildWeekSummary(
      totals: weekList,
      today: now,
      todaySecondsOverride: todayHasRow
          ? null
          : (usageSum > 0 ? usageSum : null),
    );

    return [
      ScreenTimeHero(
        totalSeconds: summary.todaySeconds,
        diffVsYesterdaySeconds: summary.diffVsYesterdaySeconds,
        weekSummary: summary,
      ),
      if (status != null) ...[
        const SizedBox(height: AppSpace.cardGap),
        CurrentAppCard(status: status, isOnline: online, now: now),
        const SizedBox(height: AppSpace.cardGap),
        HomeLocationCard(
          status: status,
          now: now,
          onTap: () => context.go(Routes.parentLocation),
        ),
      ],
      const SizedBox(height: AppSpace.cardGap),
      TopAppsList(
        rankedApps: topAppsWithShare(usageList, limit: 3),
        onSeeAll: () => context.go(Routes.parentApps),
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../apps_limits/data/models/app_limit.dart';
import '../../../apps_limits/presentation/providers/apps_providers.dart';
import '../../../apps_limits/presentation/widgets/child_limits_section.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../lock/data/limits_cache.dart';
import '../../../monitoring/data/upload_queue.dart';
import '../../../monitoring/domain/sync_policy.dart';
import '../../../monitoring/domain/usage_calc.dart';
import '../../../monitoring/service/background_service.dart';
import '../../../monitoring/service/service_loop.dart';
import '../../../onboarding_permissions/domain/permission_state.dart';
import '../../../onboarding_permissions/presentation/providers/permission_providers.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../../data/models/usage_item.dart';
import '../../domain/week_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/child_monitoring_cards.dart';
import '../widgets/screen_time_hero.dart';
import '../widgets/top_apps_list.dart';

class ChildHomeScreen extends ConsumerStatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  ConsumerState<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends ConsumerState<ChildHomeScreen>
    with WidgetsBindingObserver {
  bool _loadingLocal = true;
  bool _serviceRunning = false;
  DateTime? _lastSyncAt;
  int _totalSeconds = 0;
  List<UsageItem> _topApps = const [];
  Map<String, int> _usedByPkg = const {};
  Map<String, String> _appNamesByPkg = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshAll(autoStart: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAll(autoStart: true);
    }
  }

  Future<void> _refreshAll({required bool autoStart}) async {
    try {
      final perm = await ref.read(permissionStateProvider.notifier).refresh();
      final controller = ref.read(backgroundServiceControllerProvider);
      final childId = ref.read(currentSessionProvider)?.user.id;
      if (autoStart && perm.setupComplete && childId != null) {
        await controller.ensureStarted(childId);
      }

      final running = await controller.isRunning();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final syncIso = prefs.getString(lastSyncAtKey);
      final lastSync = syncIso != null ? DateTime.tryParse(syncIso) : null;

      var totalSecs = 0;
      var top = <UsageItem>[];
      var usedMap = <String, int>{};
      var namesMap = <String, String>{};

      if (perm.usageAccess) {
        final native = ref.read(nativeApiProvider);
        String? launcher;
        try {
          launcher = await native.getDefaultLauncher();
        } catch (_) {}
        final excluded = SyncPolicy.excludedPackages(launcherPackage: launcher);
        final installed = await native.getInstalledApps();
        namesMap = {for (final a in installed) a.package: a.appName};

        final now = ref.read(clockProvider)();
        final dayStart = startOfDay(now);
        final events = await native.getUsageEvents(
          startMs: dayStart.millisecondsSinceEpoch,
          endMs: now.millisecondsSinceEpoch,
        );
        final usage = calculateDailyUsage(
          events: events,
          dayStartMs: dayStart.millisecondsSinceEpoch,
          nowMs: now.millisecondsSinceEpoch,
          excludedPackages: excluded,
        );
        totalSecs = usage.totalSeconds;
        usedMap = {
          for (final entry in usage.apps.entries)
            entry.key: entry.value.seconds,
        };

        final sorted = usage.apps.entries.toList()
          ..sort((a, b) => b.value.seconds.compareTo(a.value.seconds));
        top = sorted
            .take(5)
            .where((e) => e.value.seconds > 0)
            .map(
              (e) => UsageItem(
                package: e.key,
                appName: namesMap[e.key] ?? readablePackageName(e.key),
                seconds: e.value.seconds,
                opens: e.value.opens,
              ),
            )
            .toList();
      }

      if (childId != null) {
        ref.invalidate(weekTotalsProvider(childId));
        ref.invalidate(childCachedLimitsProvider(childId));
      }

      if (!mounted) return;
      setState(() {
        _serviceRunning = running;
        _lastSyncAt = lastSync;
        _totalSeconds = totalSecs;
        _topApps = top;
        _usedByPkg = usedMap;
        _appNamesByPkg = namesMap;
        _loadingLocal = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingLocal = false);
    }
  }

  Future<void> _startMonitoring() async {
    final childId = ref.read(currentSessionProvider)?.user.id;
    if (childId == null) return;
    await ref.read(backgroundServiceControllerProvider).ensureStarted(childId);
    await _refreshAll(autoStart: false);
  }

  String _missingLabel(List<SetupStep> missing) {
    return missing
        .map(
          (s) => switch (s) {
            SetupStep.overlay => Strings.missingOverlay,
            SetupStep.location => Strings.missingLocation,
            SetupStep.battery => Strings.missingBattery,
            _ => s.name,
          },
        )
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(linksProvider);
    final permAsync = ref.watch(permissionStateProvider);
    final perm = permAsync.hasValue
        ? permAsync.value!
        : const PermissionState.empty();
    final childId = ref.watch(currentSessionProvider)?.user.id;
    final weekAsync = childId != null
        ? ref.watch(weekTotalsProvider(childId))
        : null;
    final limitsAsync = childId != null
        ? ref.watch(appLimitsProvider(childId))
        : null;
    final cachedLimitsAsync = childId != null
        ? ref.watch(childCachedLimitsProvider(childId))
        : null;
    if (childId != null) {
      ref.listen<AsyncValue<List<AppLimit>>>(appLimitsProvider(childId), (
        _,
        next,
      ) {
        if (next.hasValue && !next.hasError) {
          SharedPreferences.getInstance().then(
            (p) =>
                LimitsCache(PrefsKeyValueStore(p)).save(childId, next.value!),
          );
        }
      });
    }
    final List<AppLimit> effectiveLimits =
        limitsAsync != null && !limitsAsync.hasError && limitsAsync.hasValue
        ? limitsAsync.value!
        : (cachedLimitsAsync != null && cachedLimitsAsync.hasValue
              ? cachedLimitsAsync.value!
              : const []);
    final weekTotals =
        weekAsync != null && !weekAsync.hasError && weekAsync.hasValue
        ? weekAsync.value
        : null;
    final now = ref.watch(clockProvider)();

    final weekSummary = weekTotals != null
        ? buildWeekSummary(
            totals: weekTotals,
            today: now,
            todaySecondsOverride: _totalSeconds,
          )
        : null;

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
                  height: AppSize.heroSkeletonH,
                  radius: AppRadius.large,
                ),
              ],
            ),
          ),
          error: (err, _) => ErrorView(
            message: AppError.from(err).message,
            onRetry: () => ref.invalidate(linksProvider),
          ),
          data: (links) {
            final link = links.isNotEmpty ? links.first : null;
            final parentName = link?.parentName ?? '';
            final missing = perm.missingOptionalSteps;

            return RefreshIndicator(
              onRefresh: () => _refreshAll(autoStart: false),
              child: ListView(
                children: [
                  ContentWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (missing.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.s8),
                          IncompleteSetupBanner(
                            missingText: _missingLabel(missing),
                            onFix: () => context.push(
                              Routes.childSetupStepPath(missing.first.name),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpace.cardGap),
                        ScreenTimeHero(
                          totalSeconds: _totalSeconds,
                          diffVsYesterdaySeconds:
                              weekSummary?.diffVsYesterdaySeconds,
                          weekSummary: weekSummary,
                          subtitle: parentName.isNotEmpty
                              ? Strings.linkedWith(parentName)
                              : null,
                        ),
                        const SizedBox(height: AppSpace.cardGap),
                        MonitoringStatusCard(
                          running: _serviceRunning,
                          lastSyncAt: _lastSyncAt,
                          onStart: _startMonitoring,
                          locationSharingOn:
                              perm.isLocationGranted ||
                              perm.isLocationWhenInUseGranted,
                          onTurnOnLocation: () => context.push(
                            Routes.childSetupStepPath(SetupStep.location.name),
                          ),
                        ),
                        const SizedBox(height: AppSpace.cardGap),
                        if (_loadingLocal)
                          const LoadingSkeleton(
                            height: AppSize.listSkeletonH,
                            radius: AppRadius.list,
                          )
                        else
                          TopAppsList(
                            rankedApps: topAppsWithShare(_topApps, limit: 5),
                          ),
                        if (effectiveLimits.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.cardGap),
                          ChildLimitsSection(
                            limits: effectiveLimits,
                            usedSecondsByPackage: _usedByPkg,
                            appNamesByPackage: _appNamesByPkg,
                            now: now,
                          ),
                        ],
                        const SizedBox(height: AppSpace.s24),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

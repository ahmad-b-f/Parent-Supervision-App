import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_list_row.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/online_badge.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../monitoring/domain/sync_policy.dart';
import '../../../monitoring/domain/usage_calc.dart';
import '../../../monitoring/service/background_service.dart';
import '../../../monitoring/service/service_loop.dart';
import '../../../onboarding_permissions/domain/permission_state.dart';
import '../../../onboarding_permissions/presentation/providers/permission_providers.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';

class _LocalAppStat {
  const _LocalAppStat({
    required this.package,
    required this.name,
    required this.seconds,
  });

  final String package;
  final String name;
  final int seconds;
}

/// Temporary child home screen for M3. Replaced in M4.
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
  List<_LocalAppStat> _topApps = const [];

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
      var top = <_LocalAppStat>[];

      if (perm.usageAccess) {
        final native = ref.read(nativeApiProvider);
        String? launcher;
        try {
          launcher = await native.getDefaultLauncher();
        } catch (_) {}
        final excluded = SyncPolicy.excludedPackages(launcherPackage: launcher);
        final installed = await native.getInstalledApps();
        final nameMap = {for (final a in installed) a.package: a.appName};

        final now = DateTime.now();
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

        final sorted = usage.apps.entries.toList()
          ..sort((a, b) => b.value.seconds.compareTo(a.value.seconds));
        top = sorted
            .take(5)
            .where((e) => e.value.seconds > 0)
            .map(
              (e) => _LocalAppStat(
                package: e.key,
                name: nameMap[e.key] ?? e.key,
                seconds: e.value.seconds,
              ),
            )
            .toList();
      }

      if (!mounted) return;
      setState(() {
        _serviceRunning = running;
        _lastSyncAt = lastSync;
        _totalSeconds = totalSecs;
        _topApps = top;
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
    final perm =
        ref.watch(permissionStateProvider).asData?.value ??
        const PermissionState.empty();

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
                          _IncompleteBanner(
                            missingText: _missingLabel(missing),
                            onFix: () => context.push(
                              Routes.childSetupStepPath(missing.first.name),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpace.cardGap),
                        HeroCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Strings.todaysScreenTime,
                                style: AppText.caption.copyWith(
                                  color: AppColors.onDarkMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpace.s4),
                              Text(
                                formatSeconds(_totalSeconds),
                                style: AppText.display.copyWith(
                                  color: AppColors.onDark,
                                ),
                              ),
                              const SizedBox(height: AppSpace.s8),
                              Text(
                                Strings.linkedWith(parentName),
                                style: AppText.caption.copyWith(
                                  color: AppColors.onDarkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpace.cardGap),
                        _MonitoringCard(
                          running: _serviceRunning,
                          lastSyncAt: _lastSyncAt,
                          onStart: _startMonitoring,
                        ),
                        const SizedBox(height: AppSpace.cardGap),
                        const Text(
                          Strings.mostUsedToday,
                          style: AppText.heading,
                        ),
                        const SizedBox(height: AppSpace.s12),
                        _buildTopAppsCard(),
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

  Widget _buildTopAppsCard() {
    if (_loadingLocal) {
      return const LoadingSkeleton(
        height: AppSize.buttonH * 2,
        radius: AppRadius.list,
      );
    }

    if (_topApps.isEmpty) {
      return AppCard(
        radius: AppRadius.list,
        child: Text(
          Strings.noUsageRecorded,
          style: AppText.body.copyWith(color: AppColors.muted),
        ),
      );
    }

    final maxSecs = _topApps.first.seconds;
    return AppCard(
      radius: AppRadius.list,
      child: Column(
        children: [
          for (var i = 0; i < _topApps.length; i++)
            AppListRow(
              name: _topApps[i].name,
              pkg: _topApps[i].package,
              trailing: formatSeconds(_topApps[i].seconds),
              fraction: maxSecs > 0 ? _topApps[i].seconds / maxSecs : 0,
              showDivider: i < _topApps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _IncompleteBanner extends StatelessWidget {
  const _IncompleteBanner({required this.missingText, required this.onFix});

  final String missingText;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.accent,
      radius: AppRadius.list,
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: AppSize.iconCard,
            color: AppColors.ink,
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(Strings.setupIncompleteTitle, style: AppText.label),
                const SizedBox(height: AppSpace.s4),
                Text(
                  Strings.setupIncompleteBody(missingText),
                  style: AppText.caption.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          TextButton(
            onPressed: onFix,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: const Text(Strings.fixNow),
          ),
        ],
      ),
    );
  }
}

class _MonitoringCard extends StatelessWidget {
  const _MonitoringCard({
    required this.running,
    required this.lastSyncAt,
    required this.onStart,
  });

  final bool running;
  final DateTime? lastSyncAt;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final syncText = lastSyncAt != null
        ? updatedAgo(lastSyncAt!)
        : Strings.monitoringNeverSynced;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(Strings.monitoringTitle, style: AppText.heading),
              ),
              if (running)
                const OnlineBadge(label: Strings.monitoringActive)
              else
                Text(
                  Strings.monitoringStopped,
                  style: AppText.captionBold.copyWith(color: AppColors.danger),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          Text(syncText, style: AppText.caption),
          if (!running) ...[
            const SizedBox(height: AppSpace.s14),
            PrimaryButton(label: Strings.monitoringStart, onPressed: onStart),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../monitoring/service/background_service.dart';
import '../../domain/permission_state.dart';
import '../providers/permission_providers.dart';
import 'battery_screen.dart';
import 'consent_screen.dart';
import 'location_permission_screen.dart';
import 'notification_permission_screen.dart';
import 'overlay_screen.dart';
import 'usage_access_screen.dart';

class SetupWizardScreen extends ConsumerStatefulWidget {
  const SetupWizardScreen({super.key, this.initialStep});

  final SetupStep? initialStep;

  @override
  ConsumerState<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends ConsumerState<SetupWizardScreen>
    with WidgetsBindingObserver {
  final Set<SetupStep> _skipped = {};
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAndCheck();
    }
  }

  Future<void> _refreshAndCheck() async {
    final next = await ref.read(permissionStateProvider.notifier).refresh();
    if (!mounted) return;
    if (widget.initialStep != null &&
        _isStepSatisfied(widget.initialStep!, next)) {
      context.go(Routes.childHome);
      return;
    }
    if (widget.initialStep == null && _nextStep(next) == null) {
      await _finishWizard();
    }
  }

  bool _isStepSatisfied(SetupStep step, PermissionState s) {
    return switch (step) {
      SetupStep.consent => s.consentGiven,
      SetupStep.usageAccess => s.usageAccess,
      SetupStep.overlay => s.isOverlayGranted,
      SetupStep.location => s.isLocationGranted,
      SetupStep.notification => s.isNotificationGranted,
      SetupStep.battery => s.isBatteryGranted,
    };
  }

  SetupStep? _nextStep(PermissionState s) {
    if (!s.consentGiven) return SetupStep.consent;
    if (!s.usageAccess) return SetupStep.usageAccess;
    if (!s.isOverlayGranted && !_skipped.contains(SetupStep.overlay)) {
      return SetupStep.overlay;
    }
    if (!s.isLocationGranted && !_skipped.contains(SetupStep.location)) {
      return SetupStep.location;
    }
    if (!s.isNotificationGranted) return SetupStep.notification;
    if (!s.isBatteryGranted && !_skipped.contains(SetupStep.battery)) {
      return SetupStep.battery;
    }
    return null;
  }

  Future<void> _skipStep(SetupStep step) async {
    if (widget.initialStep != null) {
      context.go(Routes.childHome);
      return;
    }
    setState(() => _skipped.add(step));
    final current =
        ref.read(permissionStateProvider).asData?.value ??
        const PermissionState.empty();
    if (_nextStep(current) == null) {
      await _finishWizard();
    }
  }

  Future<void> _finishWizard() async {
    if (_finishing) return;
    _finishing = true;
    try {
      await ref.read(permissionStateProvider.notifier).markWizardFinished();
      final childId = ref.read(currentSessionProvider)?.user.id;
      if (childId != null) {
        try {
          await ref
              .read(backgroundServiceControllerProvider)
              .ensureStarted(childId);
        } catch (_) {}
      }
      if (mounted) {
        context.go(Routes.childHome);
      }
    } finally {
      _finishing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final permAsync = ref.watch(permissionStateProvider);

    return Scaffold(
      body: permAsync.when(
        loading: () => const SafeArea(
          child: Center(
            child: ContentWidth(
              child: LoadingSkeleton(
                height: AppSize.buttonH * 2,
                radius: AppRadius.large,
              ),
            ),
          ),
        ),
        error: (err, _) => ErrorView(
          onRetry: () => ref.read(permissionStateProvider.notifier).refresh(),
        ),
        data: (perm) {
          final step = widget.initialStep ?? _nextStep(perm);
          if (step == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _finishWizard();
            });
            return const SizedBox.shrink();
          }

          return _buildStep(step, perm);
        },
      ),
    );
  }

  Widget _buildStep(SetupStep step, PermissionState perm) {
    final notifier = ref.read(permissionStateProvider.notifier);

    return switch (step) {
      SetupStep.consent => ConsentScreen(
        onAgreed: () async {
          await notifier.acceptConsent();
          await _refreshAndCheck();
        },
        onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
      ),
      SetupStep.usageAccess => UsageAccessScreen(
        onOpenSettings: () => notifier.openUsageAccessSettings(),
      ),
      SetupStep.overlay => OverlayScreen(
        permanentlyDenied:
            perm.overlay == PermissionGrantStatus.permanentlyDenied,
        onAllow: () async {
          await notifier.requestOverlay();
          await _refreshAndCheck();
        },
        onOpenSettings: () => notifier.openAppSettings(),
        onNotNow: () => _skipStep(SetupStep.overlay),
      ),
      SetupStep.location => LocationPermissionScreen(
        whenInUseGranted: perm.isLocationWhenInUseGranted,
        permanentlyDenied:
            perm.locationWhenInUse == PermissionGrantStatus.permanentlyDenied ||
            perm.locationAlways == PermissionGrantStatus.permanentlyDenied,
        onAllowWhenInUse: () async {
          await notifier.requestLocationWhenInUse();
          await _refreshAndCheck();
        },
        onAllowAlways: () async {
          await notifier.requestLocationAlways();
          await _refreshAndCheck();
        },
        onOpenSettings: () => notifier.openAppSettings(),
        onNotNow: () => _skipStep(SetupStep.location),
      ),
      SetupStep.notification => NotificationPermissionScreen(
        permanentlyDenied:
            perm.notification == PermissionGrantStatus.permanentlyDenied,
        onAllow: () async {
          await notifier.requestNotification();
          await _refreshAndCheck();
        },
        onOpenSettings: () => notifier.openAppSettings(),
      ),
      SetupStep.battery => BatteryScreen(
        permanentlyDenied:
            perm.batteryExemption == PermissionGrantStatus.permanentlyDenied,
        onAllow: () async {
          await notifier.requestBattery();
          await _refreshAndCheck();
        },
        onOpenSettings: () => notifier.openAppSettings(),
        onNotNow: () => _skipStep(SetupStep.battery),
      ),
    };
  }
}

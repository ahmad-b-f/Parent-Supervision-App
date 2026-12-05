import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safescreen_native/safescreen_native.dart';

import '../../../../core/services/supabase_client.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/permission_repository.dart';
import '../../domain/permission_state.dart';

final nativeApiProvider = Provider<NativeApi>((ref) => const NativeApi());

final permissionRepositoryProvider = Provider<PermissionRepository>((ref) {
  return DevicePermissionRepository(
    nativeApi: ref.watch(nativeApiProvider),
    supabase: ref.watch(supabaseProvider),
  );
});

class PermissionStateNotifier extends AsyncNotifier<PermissionState> {
  @override
  Future<PermissionState> build() async {
    final session = ref.watch(currentSessionProvider);
    if (session == null) return const PermissionState.empty();
    return ref.read(permissionRepositoryProvider).loadState(session.user.id);
  }

  Future<PermissionState> refresh() async {
    final session = ref.read(currentSessionProvider);
    if (session == null) {
      const empty = PermissionState.empty();
      state = const AsyncData(empty);
      return empty;
    }
    final next = await ref
        .read(permissionRepositoryProvider)
        .loadState(session.user.id);
    state = AsyncData(next);
    return next;
  }

  Future<void> acceptConsent() async {
    final session = ref.read(currentSessionProvider);
    if (session == null) return;
    final now = DateTime.now().toUtc();
    await ref
        .read(permissionRepositoryProvider)
        .saveConsent(session.user.id, now);
    final curr = state.asData?.value ?? const PermissionState.empty();
    state = AsyncData(curr.copyWith(consentGiven: true, consentAt: now));
  }

  Future<void> markWizardFinished() async {
    final session = ref.read(currentSessionProvider);
    if (session == null) return;
    await ref
        .read(permissionRepositoryProvider)
        .markWizardCompleted(session.user.id);
    final curr = state.asData?.value ?? const PermissionState.empty();
    state = AsyncData(curr.copyWith(wizardCompleted: true));
  }

  Future<void> openUsageAccessSettings() async {
    await ref.read(permissionRepositoryProvider).openUsageAccessSettings();
  }

  Future<PermissionGrantStatus> requestOverlay() async {
    final status = await ref
        .read(permissionRepositoryProvider)
        .requestOverlay();
    await refresh();
    return status;
  }

  Future<PermissionGrantStatus> requestLocationWhenInUse() async {
    final status = await ref
        .read(permissionRepositoryProvider)
        .requestLocationWhenInUse();
    await refresh();
    return status;
  }

  Future<PermissionGrantStatus> requestLocationAlways() async {
    final status = await ref
        .read(permissionRepositoryProvider)
        .requestLocationAlways();
    await refresh();
    return status;
  }

  Future<PermissionGrantStatus> requestNotification() async {
    final status = await ref
        .read(permissionRepositoryProvider)
        .requestNotification();
    await refresh();
    return status;
  }

  Future<PermissionGrantStatus> requestBattery() async {
    final status = await ref
        .read(permissionRepositoryProvider)
        .requestBatteryExemption();
    await refresh();
    return status;
  }

  Future<void> openAppSettings() =>
      ref.read(permissionRepositoryProvider).openAppSettings();
}

final permissionStateProvider =
    AsyncNotifierProvider<PermissionStateNotifier, PermissionState>(
      PermissionStateNotifier.new,
    );

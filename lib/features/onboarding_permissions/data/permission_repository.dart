import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:safescreen_native/safescreen_native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/permission_state.dart';

abstract class PermissionRepository {
  Future<PermissionState> loadState(String childId);
  Future<void> saveConsent(String childId, DateTime at);
  Future<void> markWizardCompleted(String childId);
  Future<void> openUsageAccessSettings();
  Future<PermissionGrantStatus> requestOverlay();
  Future<PermissionGrantStatus> requestLocationWhenInUse();
  Future<PermissionGrantStatus> requestLocationAlways();
  Future<PermissionGrantStatus> requestNotification();
  Future<PermissionGrantStatus> requestBatteryExemption();
  Future<bool> openAppSettings();
}

class DevicePermissionRepository implements PermissionRepository {
  const DevicePermissionRepository({required this.nativeApi, this.supabase});

  final NativeApi nativeApi;
  final SupabaseClient? supabase;

  static String consentKey(String childId) => 'consent_at_$childId';
  static String wizardDoneKey(String childId) => 'setup_wizard_done_$childId';

  PermissionGrantStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return PermissionGrantStatus.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionGrantStatus.permanentlyDenied;
    }
    return PermissionGrantStatus.denied;
  }

  @override
  Future<PermissionState> loadState(String childId) async {
    final prefs = await SharedPreferences.getInstance();
    final consentIso = prefs.getString(consentKey(childId));
    final consentAt = consentIso != null ? DateTime.tryParse(consentIso) : null;
    final wizardDone = prefs.getBool(wizardDoneKey(childId)) ?? false;

    final usage = await nativeApi.hasUsageAccess();
    final overlay = _mapStatus(await ph.Permission.systemAlertWindow.status);
    final locInUse = _mapStatus(await ph.Permission.locationWhenInUse.status);
    final locAlways = _mapStatus(await ph.Permission.locationAlways.status);
    final notif = _mapStatus(await ph.Permission.notification.status);
    final battery = _mapStatus(
      await ph.Permission.ignoreBatteryOptimizations.status,
    );

    return PermissionState(
      consentGiven: consentAt != null,
      consentAt: consentAt,
      usageAccess: usage,
      overlay: overlay,
      locationWhenInUse: locInUse,
      locationAlways: locAlways,
      notification: notif,
      batteryExemption: battery,
      wizardCompleted: wizardDone,
    );
  }

  @override
  Future<void> saveConsent(String childId, DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(consentKey(childId), at.toUtc().toIso8601String());

    final client = supabase;
    if (client != null) {
      try {
        await client.from('child_devices').upsert({
          'child_id': childId,
          'consent_at': at.toUtc().toIso8601String(),
        });
      } catch (_) {
        // Offline consent still persists locally and syncs in background service.
      }
    }
  }

  @override
  Future<void> markWizardCompleted(String childId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(wizardDoneKey(childId), true);
  }

  @override
  Future<void> openUsageAccessSettings() => nativeApi.openUsageAccessSettings();

  @override
  Future<PermissionGrantStatus> requestOverlay() async =>
      _mapStatus(await ph.Permission.systemAlertWindow.request());

  @override
  Future<PermissionGrantStatus> requestLocationWhenInUse() async =>
      _mapStatus(await ph.Permission.locationWhenInUse.request());

  @override
  Future<PermissionGrantStatus> requestLocationAlways() async =>
      _mapStatus(await ph.Permission.locationAlways.request());

  @override
  Future<PermissionGrantStatus> requestNotification() async =>
      _mapStatus(await ph.Permission.notification.request());

  @override
  Future<PermissionGrantStatus> requestBatteryExemption() async =>
      _mapStatus(await ph.Permission.ignoreBatteryOptimizations.request());

  @override
  Future<bool> openAppSettings() => ph.openAppSettings();
}

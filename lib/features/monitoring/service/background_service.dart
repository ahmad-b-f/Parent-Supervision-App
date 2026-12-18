import 'dart:async';
import 'dart:ui';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:safescreen_native/safescreen_native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/env.dart';
import '../../../core/constants/strings.dart';
import 'service_loop.dart';
import 'service_notification.dart';

@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool(monitoringEnabledKey) ?? false)) {
    await service.stopSelf();
    return;
  }

  SupabaseClient? supabase;
  if (Env.isConfigured) {
    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabaseAnonKey,
      );
    } catch (_) {}
    try {
      supabase = Supabase.instance.client;
    } catch (_) {}
  }

  final loop = ServiceLoop(
    nativeApi: const NativeApi(),
    prefs: prefs,
    supabase: supabase,
  );

  service.on('stopService').listen((_) async {
    loop.stop();
    await service.stopSelf();
  });

  loop.start();
}

abstract class BackgroundServiceController {
  Future<void> ensureStarted(String childId);
  Future<void> stop();
  Future<bool> isRunning();
}

class FlutterBackgroundServiceController
    implements BackgroundServiceController {
  FlutterBackgroundServiceController({NativeApi? nativeApi})
    : _native = nativeApi ?? const NativeApi();

  final NativeApi _native;
  static bool _configured = false;
  static bool _configuredWithLocation = false;

  Future<bool> _hasLocationPermission() async {
    try {
      final always = await ph.Permission.locationAlways.isGranted;
      if (always) return true;
      return await ph.Permission.locationWhenInUse.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<void> _configure({required bool includeLocation}) async {
    if (_configured && _configuredWithLocation == includeLocation) return;
    await ServiceNotification.ensureChannel(_native);
    final service = FlutterBackgroundService();
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        autoStartOnBoot: true,
        isForegroundMode: true,
        notificationChannelId: ServiceNotification.channelId,
        initialNotificationTitle: Strings.serviceNotifTitle,
        initialNotificationContent: Strings.serviceNotifBody,
        foregroundServiceNotificationId: ServiceNotification.notificationId,
        foregroundServiceTypes: [
          AndroidForegroundType.specialUse,
          if (includeLocation) AndroidForegroundType.location,
        ],
      ),
      iosConfiguration: IosConfiguration(autoStart: false),
    );
    _configured = true;
    _configuredWithLocation = includeLocation;
  }

  @override
  Future<void> ensureStarted(String childId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(monitoringEnabledKey, true);
    await prefs.setString(monitoringChildIdKey, childId);

    final includeLocation = await _hasLocationPermission();
    final upgradedLocation =
        _configured && !_configuredWithLocation && includeLocation;
    await _configure(includeLocation: includeLocation);

    final service = FlutterBackgroundService();
    final running = await service.isRunning();
    if (upgradedLocation && running) {
      service.invoke('stopService');
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    if (!(await service.isRunning())) {
      await service.startService();
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _native.hideLock();
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(monitoringEnabledKey, false);
      await prefs.remove(monitoringChildIdKey);
    } catch (_) {}

    try {
      final service = FlutterBackgroundService();
      if (await service.isRunning()) {
        service.invoke('stopService');
      }
    } catch (_) {}
  }

  @override
  Future<bool> isRunning() async {
    try {
      return await FlutterBackgroundService().isRunning();
    } catch (_) {
      return false;
    }
  }
}

final backgroundServiceControllerProvider =
    Provider<BackgroundServiceController>(
      (ref) => FlutterBackgroundServiceController(),
    );

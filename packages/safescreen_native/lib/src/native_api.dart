import 'package:flutter/services.dart';

import 'models/native_app.dart';
import 'models/native_usage.dart';

class NativeApi {
  const NativeApi([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('safescreen/native');

  final MethodChannel _channel;

  Future<List<NativeApp>> getInstalledApps() async {
    final list = await _channel.invokeListMethod<dynamic>('getInstalledApps');
    if (list == null) return const [];
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map(NativeApp.fromMap)
        .toList();
  }

  Future<String?> getDefaultLauncher() =>
      _channel.invokeMethod<String>('getDefaultLauncher');

  Future<NativeSystemPackages> getSystemPackages() async {
    final map = await _channel.invokeMapMethod<dynamic, dynamic>(
      'getSystemPackages',
    );
    if (map == null) return const NativeSystemPackages();
    return NativeSystemPackages.fromMap(map);
  }

  Future<List<NativeUsageEvent>> getUsageEvents({
    required int startMs,
    required int endMs,
  }) async {
    final list = await _channel.invokeListMethod<dynamic>('getUsageEvents', {
      'startMs': startMs,
      'endMs': endMs,
    });
    if (list == null) return const [];
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map(NativeUsageEvent.fromMap)
        .toList();
  }

  Future<String?> getForegroundApp() =>
      _channel.invokeMethod<String>('getForegroundApp');

  Future<bool> hasUsageAccess() async =>
      (await _channel.invokeMethod<bool>('hasUsageAccess')) ?? false;

  Future<void> openUsageAccessSettings() =>
      _channel.invokeMethod<void>('openUsageAccessSettings');

  Future<int?> getBatteryLevel() =>
      _channel.invokeMethod<int>('getBatteryLevel');

  Future<NativeDeviceInfo> getDeviceInfo() async {
    final map = await _channel.invokeMapMethod<dynamic, dynamic>(
      'getDeviceInfo',
    );
    if (map == null) {
      return const NativeDeviceInfo(
        manufacturer: '',
        model: '',
        deviceName: '',
        androidVersion: '',
      );
    }
    return NativeDeviceInfo.fromMap(map);
  }

  Future<void> ensureServiceChannel({
    required String id,
    required String name,
    required String description,
  }) => _channel.invokeMethod<void>('ensureServiceChannel', {
    'id': id,
    'name': name,
    'description': description,
  });

  Future<bool> hasOverlayPermission() async =>
      (await _channel.invokeMethod<bool>('hasOverlayPermission')) ?? false;

  Future<bool> showLock({
    required String package,
    required String title,
    required String message,
    required String okLabel,
    required String askLabel,
  }) async =>
      (await _channel.invokeMethod<bool>('showLock', {
        'package': package,
        'title': title,
        'message': message,
        'okLabel': okLabel,
        'askLabel': askLabel,
      })) ??
      false;

  Future<void> hideLock() => _channel.invokeMethod<void>('hideLock');

  Future<bool> isLockShowing() async =>
      (await _channel.invokeMethod<bool>('isLockShowing')) ?? false;

  Future<void> showAlertNotification({
    required String channelId,
    required String channelName,
    required String channelDesc,
    required int notificationId,
    required String title,
    required String body,
  }) => _channel.invokeMethod<void>('showAlertNotification', {
    'channelId': channelId,
    'channelName': channelName,
    'channelDesc': channelDesc,
    'notificationId': notificationId,
    'title': title,
    'body': body,
  });
}

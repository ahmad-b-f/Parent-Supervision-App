import 'package:safescreen_native/safescreen_native.dart';

import '../../../../core/constants/strings.dart';

class ServiceNotification {
  static const channelId = 'safescreen_monitoring';
  static const notificationId = 888;

  static Future<void> ensureChannel(NativeApi nativeApi) async {
    try {
      await nativeApi.ensureServiceChannel(
        id: channelId,
        name: Strings.serviceChannelName,
        description: Strings.serviceChannelDesc,
      );
    } catch (_) {
      // Safe fallback if called in environments without Android notification channel.
    }
  }
}

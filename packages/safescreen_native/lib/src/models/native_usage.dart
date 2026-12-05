enum UsageEventType {
  resumed,
  paused,
  stopped,
  screenOff,
  keyguardHidden,
  shutdown,
  unknown;

  static UsageEventType fromWire(String? raw) {
    return switch (raw) {
      'resumed' => UsageEventType.resumed,
      'paused' => UsageEventType.paused,
      'stopped' => UsageEventType.stopped,
      'screen_off' => UsageEventType.screenOff,
      'keyguard_hidden' => UsageEventType.keyguardHidden,
      'shutdown' => UsageEventType.shutdown,
      _ => UsageEventType.unknown,
    };
  }
}

class NativeUsageEvent {
  const NativeUsageEvent({
    required this.package,
    required this.type,
    required this.timestampMs,
  });

  final String package;
  final UsageEventType type;
  final int timestampMs;

  factory NativeUsageEvent.fromMap(Map<dynamic, dynamic> map) {
    return NativeUsageEvent(
      package: (map['package'] as String?) ?? '',
      type: UsageEventType.fromWire(map['type'] as String?),
      timestampMs: (map['timestampMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class NativeDeviceInfo {
  const NativeDeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.deviceName,
    required this.androidVersion,
  });

  final String manufacturer;
  final String model;
  final String deviceName;
  final String androidVersion;

  factory NativeDeviceInfo.fromMap(Map<dynamic, dynamic> map) {
    return NativeDeviceInfo(
      manufacturer: (map['manufacturer'] as String?) ?? '',
      model: (map['model'] as String?) ?? '',
      deviceName: (map['deviceName'] as String?) ?? '',
      androidVersion: (map['androidVersion'] as String?) ?? '',
    );
  }
}

class DeviceStatus {
  const DeviceStatus({
    required this.childId,
    this.deviceName,
    this.androidVersion,
    this.battery,
    this.lastSeen,
    this.currentPackage,
    this.currentAppName,
    this.currentAppSince,
  });

  final String childId;
  final String? deviceName;
  final String? androidVersion;
  final int? battery;
  final DateTime? lastSeen;
  final String? currentPackage;
  final String? currentAppName;
  final DateTime? currentAppSince;

  factory DeviceStatus.fromMap(Map<String, dynamic> map) {
    final lastSeenRaw = map['last_seen'] as String?;
    final sinceRaw = map['current_app_since'] as String?;
    return DeviceStatus(
      childId: map['child_id'] as String,
      deviceName: map['device_name'] as String?,
      androidVersion: map['android_version'] as String?,
      battery: (map['battery'] as num?)?.toInt(),
      lastSeen: lastSeenRaw != null
          ? DateTime.tryParse(lastSeenRaw)?.toLocal()
          : null,
      currentPackage: map['current_package'] as String?,
      currentAppName: map['current_app_name'] as String?,
      currentAppSince: sinceRaw != null
          ? DateTime.tryParse(sinceRaw)?.toLocal()
          : null,
    );
  }
}

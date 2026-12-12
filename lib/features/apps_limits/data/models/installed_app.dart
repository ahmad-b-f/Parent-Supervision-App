class InstalledApp {
  const InstalledApp({
    required this.childId,
    required this.package,
    required this.appName,
    required this.isSystem,
    this.updatedAt,
  });

  final String childId;
  final String package;
  final String appName;
  final bool isSystem;
  final DateTime? updatedAt;

  factory InstalledApp.fromMap(Map<String, dynamic> map) {
    final updatedRaw = map['updated_at'] as String?;
    final rawName = (map['app_name'] as String?)?.trim() ?? '';
    final pkg = map['package'] as String;
    return InstalledApp(
      childId: map['child_id'] as String,
      package: pkg,
      appName: rawName.isEmpty ? pkg : rawName,
      isSystem: (map['is_system'] as bool?) ?? false,
      updatedAt: updatedRaw != null
          ? DateTime.tryParse(updatedRaw)?.toLocal()
          : null,
    );
  }
}

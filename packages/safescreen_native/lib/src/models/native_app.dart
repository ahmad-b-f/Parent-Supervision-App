class NativeApp {
  const NativeApp({
    required this.package,
    required this.appName,
    required this.isSystem,
  });

  final String package;
  final String appName;
  final bool isSystem;

  factory NativeApp.fromMap(Map<dynamic, dynamic> map) {
    return NativeApp(
      package: (map['package'] as String?) ?? '',
      appName: (map['appName'] as String?) ?? '',
      isSystem: (map['isSystem'] as bool?) ?? false,
    );
  }
}

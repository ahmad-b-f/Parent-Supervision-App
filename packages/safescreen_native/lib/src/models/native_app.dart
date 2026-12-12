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

class NativeSystemPackages {
  const NativeSystemPackages({this.selfPackage, this.launcher, this.dialer});

  final String? selfPackage;
  final String? launcher;
  final String? dialer;

  factory NativeSystemPackages.fromMap(Map<dynamic, dynamic> map) {
    return NativeSystemPackages(
      selfPackage: map['self'] as String?,
      launcher: map['launcher'] as String?,
      dialer: map['dialer'] as String?,
    );
  }
}

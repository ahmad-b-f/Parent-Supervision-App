class ExemptApps {
  static const String selfPackage = 'com.safescreen.safescreen';

  static const Set<String> fixedExemptPackages = {
    selfPackage,
    'com.android.systemui',
    'com.android.settings',
    'com.android.emergency',
    'com.google.android.apps.safetyhub',
    'com.android.phone',
    'com.android.server.telecom',
    'com.android.dialer',
    'com.google.android.dialer',
    'com.samsung.android.dialer',
    'com.android.incallui',
    'com.samsung.android.incallui',
    'com.android.launcher',
    'com.android.launcher2',
    'com.android.launcher3',
    'com.google.android.apps.nexuslauncher',
    'com.sec.android.app.launcher',
    'com.miui.home',
    'com.oppo.launcher',
    'com.bbk.launcher2',
    'com.huawei.android.launcher',
    'com.oneplus.launcher',
  };

  static bool isExempt(
    String package, {
    String? launcherPackage,
    String? dialerPackage,
    Iterable<String> extraExempt = const [],
  }) {
    final normalized = package.trim();
    if (normalized.isEmpty) return true;
    if (fixedExemptPackages.contains(normalized)) return true;
    if (launcherPackage != null && normalized == launcherPackage.trim()) {
      return true;
    }
    if (dialerPackage != null && normalized == dialerPackage.trim()) {
      return true;
    }
    for (final pkg in extraExempt) {
      if (normalized == pkg.trim()) return true;
    }
    return false;
  }
}

import 'usage_calc.dart';

class SyncPolicy {
  static const fastLoopInterval = Duration(seconds: 3);
  static const syncLoopInterval = Duration(seconds: 30);
  static const installedAppsRefreshInterval = Duration(hours: 6);
  static const systemUiPackage = 'com.android.systemui';
  static const selfPackage = 'com.safescreen.safescreen';

  static Set<String> excludedPackages({String? launcherPackage}) {
    final set = <String>{systemUiPackage, selfPackage};
    if (launcherPackage != null && launcherPackage.isNotEmpty) {
      set.add(launcherPackage);
    }
    return set;
  }

  static bool shouldSyncInstalledApps({
    required DateTime? lastSyncedAt,
    required int? lastPackageCount,
    required int currentPackageCount,
    required DateTime now,
  }) {
    if (lastSyncedAt == null || lastPackageCount == null) return true;
    if (lastPackageCount != currentPackageCount) return true;
    return now.difference(lastSyncedAt) >= installedAppsRefreshInterval;
  }

  static Map<String, AppUsageStat> diffChangedUsage(
    Map<String, AppUsageStat> previous,
    Map<String, AppUsageStat> current,
  ) {
    final changed = <String, AppUsageStat>{};
    for (final entry in current.entries) {
      if (previous[entry.key] != entry.value) {
        changed[entry.key] = entry.value;
      }
    }
    return changed;
  }
}

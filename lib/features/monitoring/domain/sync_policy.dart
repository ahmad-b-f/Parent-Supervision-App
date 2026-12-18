import '../../apps_limits/data/models/app_limit.dart';
import '../../apps_limits/domain/limit_rules.dart';
import '../../lock/domain/exempt_apps.dart';
import 'usage_calc.dart';

class SyncPolicy {
  static const fastLoopInterval = Duration(seconds: 3);
  static const adaptiveFastLoopInterval = Duration(seconds: 1);
  static const nearLimitWindowSeconds = 600;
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

  static Duration fastLoopIntervalFor({
    required String? foregroundPackage,
    required DateTime nowLocal,
    required Map<String, AppLimit> limits,
    required Map<String, int> usedSecondsByPackage,
    required Set<String> exemptPackages,
  }) {
    for (final entry in limits.entries) {
      if (ExemptApps.isExempt(entry.key, extraExempt: exemptPackages)) {
        continue;
      }
      final limit = entry.value;
      if (!LimitRules.isActiveToday(limit, nowLocal)) continue;
      final used = usedSecondsByPackage[entry.key] ?? 0;
      if (LimitRules.isLocked(limit, used, nowLocal)) {
        return adaptiveFastLoopInterval;
      }
    }

    if (foregroundPackage != null &&
        !ExemptApps.isExempt(foregroundPackage, extraExempt: exemptPackages)) {
      final fgLimit = limits[foregroundPackage];
      if (fgLimit != null && LimitRules.isActiveToday(fgLimit, nowLocal)) {
        final used = usedSecondsByPackage[foregroundPackage] ?? 0;
        if (LimitRules.remainingSeconds(fgLimit, used) <
            nearLimitWindowSeconds) {
          return adaptiveFastLoopInterval;
        }
      }
    }

    return fastLoopInterval;
  }
}

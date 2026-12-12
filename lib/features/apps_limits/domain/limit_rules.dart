import '../data/models/app_limit.dart';

enum UsageLevel { ok, near, over }

class LimitRules {
  static const int minStepMinutes = 15;
  static const int maxLimitMinutes = 720;
  static const int stepMinutes = 15;
  static const List<int> quickPresets = [30, 60, 120];
  static const Set<int> allDays = {1, 2, 3, 4, 5, 6, 7};

  static bool isActiveToday(AppLimit limit, DateTime now) {
    if (!limit.enabled) return false;
    return limit.days.contains(now.weekday);
  }

  static int remainingSeconds(AppLimit limit, int usedSeconds) {
    final cap = limit.dailyMinutes <= 0 ? 0 : limit.dailyMinutes * 60;
    final used = usedSeconds < 0 ? 0 : usedSeconds;
    final left = cap - used;
    return left > 0 ? left : 0;
  }

  static bool isLocked(AppLimit limit, int usedSeconds, DateTime now) {
    if (!isActiveToday(limit, now)) return false;
    if (limit.dailyMinutes <= 0) return true;
    final used = usedSeconds < 0 ? 0 : usedSeconds;
    return used >= limit.dailyMinutes * 60;
  }

  static UsageLevel usageLevel(AppLimit limit, int usedSeconds) {
    if (limit.dailyMinutes <= 0) return UsageLevel.over;
    final cap = limit.dailyMinutes * 60;
    final used = usedSeconds < 0 ? 0 : usedSeconds;
    if (used >= cap) return UsageLevel.over;
    if (used * 100 >= cap * 90) return UsageLevel.near;
    return UsageLevel.ok;
  }

  static double usageFraction(AppLimit limit, int usedSeconds) {
    if (limit.dailyMinutes <= 0) return 1.0;
    final cap = limit.dailyMinutes * 60;
    final used = usedSeconds < 0 ? 0 : usedSeconds;
    return (used / cap).clamp(0.0, 1.0);
  }
}

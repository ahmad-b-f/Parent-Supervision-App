import '../../apps_limits/data/models/app_limit.dart';
import '../../apps_limits/domain/limit_rules.dart';
import 'exempt_apps.dart';

enum LockReason { limitReached, blockedAllDay }

class LockDecision {
  const LockDecision._({
    required this.shouldLock,
    this.package,
    this.reason,
    this.limit,
  });

  const LockDecision.none() : this._(shouldLock: false);

  const LockDecision.lock({
    required String package,
    required LockReason reason,
    required AppLimit limit,
  }) : this._(shouldLock: true, package: package, reason: reason, limit: limit);

  final bool shouldLock;
  final String? package;
  final LockReason? reason;
  final AppLimit? limit;

  static LockDecision decide({
    required String? foregroundPackage,
    required DateTime nowLocal,
    required Map<String, AppLimit> limits,
    required int usedSecondsToday,
    required Set<String> exemptPackages,
  }) {
    if (foregroundPackage == null || foregroundPackage.isEmpty) {
      return const LockDecision.none();
    }
    if (ExemptApps.isExempt(foregroundPackage, extraExempt: exemptPackages)) {
      return const LockDecision.none();
    }

    final limit = limits[foregroundPackage];
    if (limit == null || !LimitRules.isActiveToday(limit, nowLocal)) {
      return const LockDecision.none();
    }

    if (!LimitRules.isLocked(limit, usedSecondsToday, nowLocal)) {
      return const LockDecision.none();
    }

    final reason = limit.dailyMinutes <= 0
        ? LockReason.blockedAllDay
        : LockReason.limitReached;
    return LockDecision.lock(
      package: foregroundPackage,
      reason: reason,
      limit: limit,
    );
  }
}

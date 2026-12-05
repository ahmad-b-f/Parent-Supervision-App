import 'package:safescreen_native/safescreen_native.dart';

class AppUsageStat {
  const AppUsageStat({required this.seconds, required this.opens});

  final int seconds;
  final int opens;

  @override
  bool operator ==(Object other) =>
      other is AppUsageStat && other.seconds == seconds && other.opens == opens;

  @override
  int get hashCode => Object.hash(seconds, opens);
}

class DailyUsageResult {
  const DailyUsageResult({
    required this.apps,
    required this.totalSeconds,
    required this.unlocks,
    this.currentPackage,
    this.currentAppSince,
  });

  final Map<String, AppUsageStat> apps;
  final int totalSeconds;
  final int unlocks;
  final String? currentPackage;
  final DateTime? currentAppSince;
}

const _reResumeWindowMs = 3000;
const _maxDaySeconds = 86400;
const _maxDayMs = _maxDaySeconds * 1000;

DailyUsageResult calculateDailyUsage({
  required List<NativeUsageEvent> events,
  required int dayStartMs,
  required int nowMs,
  Set<String> excludedPackages = const {},
}) {
  if (nowMs <= dayStartMs) {
    return const DailyUsageResult(apps: {}, totalSeconds: 0, unlocks: 0);
  }

  final sorted = [...events]
    ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));

  String? activePkg;
  int? activeStartMs;
  String? lastPausedPkg;
  int? lastPausedAtMs;
  final seenPackages = <String>{};
  final msMap = <String, int>{};
  final opensMap = <String, int>{};
  var unlocks = 0;

  void addMs(String pkg, int deltaMs) {
    if (deltaMs <= 0) return;
    msMap[pkg] = ((msMap[pkg] ?? 0) + deltaMs).clamp(0, _maxDayMs);
  }

  void closeActive(int atMs) {
    final pkg = activePkg;
    final start = activeStartMs;
    if (pkg == null || start == null) return;
    addMs(pkg, atMs - start);
    lastPausedPkg = pkg;
    lastPausedAtMs = atMs;
    activePkg = null;
    activeStartMs = null;
  }

  for (final event in sorted) {
    final ts = event.timestampMs;
    if (ts < dayStartMs || ts > nowMs) continue;

    switch (event.type) {
      case UsageEventType.keyguardHidden:
        unlocks++;
      case UsageEventType.resumed:
        final pkg = event.package;
        if (pkg.isEmpty) break;
        if (activePkg != null && activePkg != pkg) {
          closeActive(ts);
        }
        if (activePkg == null) {
          activePkg = pkg;
          activeStartMs = ts;
          final pausedAt = lastPausedAtMs;
          final isQuickReResume =
              lastPausedPkg == pkg &&
              pausedAt != null &&
              (ts - pausedAt) <= _reResumeWindowMs;
          if (!isQuickReResume) {
            opensMap[pkg] = (opensMap[pkg] ?? 0) + 1;
          }
        }
        seenPackages.add(pkg);
      case UsageEventType.paused:
      case UsageEventType.stopped:
        final pkg = event.package;
        if (pkg.isEmpty) break;
        if (activePkg == pkg) {
          closeActive(ts);
        } else if (activePkg == null && !seenPackages.contains(pkg)) {
          addMs(pkg, ts - dayStartMs);
          opensMap[pkg] = (opensMap[pkg] ?? 0) + 1;
          lastPausedPkg = pkg;
          lastPausedAtMs = ts;
        }
        seenPackages.add(pkg);
      case UsageEventType.screenOff:
      case UsageEventType.shutdown:
        closeActive(ts);
      case UsageEventType.unknown:
        break;
    }
  }

  final openPkg = activePkg;
  final openSinceMs = activeStartMs;
  if (openPkg != null) {
    closeActive(nowMs);
  }

  final apps = <String, AppUsageStat>{};
  var totalSeconds = 0;
  final allPkgs = {...msMap.keys, ...opensMap.keys};
  for (final pkg in allPkgs) {
    if (excludedPackages.contains(pkg)) continue;
    final secs = ((msMap[pkg] ?? 0) ~/ 1000).clamp(0, _maxDaySeconds);
    final opens = opensMap[pkg] ?? 0;
    if (secs == 0 && opens == 0) continue;
    apps[pkg] = AppUsageStat(seconds: secs, opens: opens);
    totalSeconds += secs;
  }

  final visibleCurrent = openPkg != null && !excludedPackages.contains(openPkg)
      ? openPkg
      : null;

  return DailyUsageResult(
    apps: apps,
    totalSeconds: totalSeconds.clamp(0, _maxDaySeconds),
    unlocks: unlocks,
    currentPackage: visibleCurrent,
    currentAppSince: visibleCurrent != null && openSinceMs != null
        ? DateTime.fromMillisecondsSinceEpoch(openSinceMs)
        : null,
  );
}

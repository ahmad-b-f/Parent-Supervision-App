import 'package:safescreen_native/safescreen_native.dart';

import '../../../core/utils/date_utils.dart';
import '../../monitoring/domain/usage_calc.dart';

typedef UsageEventsLoader = Future<List<NativeUsageEvent>> Function(
  int startMs,
  int endMs,
);

class UsageTracker {
  UsageTracker({DateTime Function()? now, required this.loadEvents})
    : _now = now ?? DateTime.now;

  static const Duration recomputeInterval = Duration(seconds: 30);

  final DateTime Function() _now;
  final UsageEventsLoader loadEvents;

  DateTime? _lastRecomputeAt;
  DateTime? _lastAccumulatedAt;
  String? _lastDayKey;
  String? _lastForegroundPkg;
  int _remainderMs = 0;
  Map<String, int> _secondsByPkg = {};

  Map<String, int> get snapshotSeconds => Map.unmodifiable(_secondsByPkg);

  Future<int> secondsUsedToday({
    required String? foregroundPackage,
    required Set<String> excludedPackages,
  }) async {
    final current = _now();
    final dayKey = formatIsoDate(current);
    final elapsedSinceRecompute = _lastRecomputeAt == null
        ? null
        : current.difference(_lastRecomputeAt!);

    final shouldRecompute =
        _lastRecomputeAt == null ||
        _lastDayKey != dayKey ||
        foregroundPackage != _lastForegroundPkg ||
        elapsedSinceRecompute == null ||
        elapsedSinceRecompute < Duration.zero ||
        elapsedSinceRecompute >= recomputeInterval;

    if (shouldRecompute) {
      final dayStart = startOfDay(current);
      final events = await loadEvents(
        dayStart.millisecondsSinceEpoch,
        current.millisecondsSinceEpoch,
      );
      final daily = calculateDailyUsage(
        events: events,
        dayStartMs: dayStart.millisecondsSinceEpoch,
        nowMs: current.millisecondsSinceEpoch,
        excludedPackages: excludedPackages,
      );
      _secondsByPkg = {
        for (final entry in daily.apps.entries) entry.key: entry.value.seconds,
      };
      _lastRecomputeAt = current;
      _lastAccumulatedAt = current;
      _lastDayKey = dayKey;
      _lastForegroundPkg = foregroundPackage;
      _remainderMs = 0;
    } else {
      final elapsedMs = _lastAccumulatedAt == null
          ? 0
          : current.difference(_lastAccumulatedAt!).inMilliseconds;
      if (elapsedMs > 0 &&
          foregroundPackage != null &&
          foregroundPackage.isNotEmpty &&
          !excludedPackages.contains(foregroundPackage)) {
        final totalMs = _remainderMs + elapsedMs;
        final addSecs = totalMs ~/ 1000;
        _remainderMs = totalMs % 1000;
        if (addSecs > 0) {
          _secondsByPkg[foregroundPackage] =
              (_secondsByPkg[foregroundPackage] ?? 0) + addSecs;
        }
      }
      _lastAccumulatedAt = current;
    }

    if (foregroundPackage == null || foregroundPackage.isEmpty) return 0;
    return _secondsByPkg[foregroundPackage] ?? 0;
  }
}

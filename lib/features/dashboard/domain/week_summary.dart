import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/time_format.dart';
import '../data/models/daily_total.dart';
import '../data/models/usage_item.dart';

const int onlineThresholdSeconds = 90;

class WeekDayBar {
  const WeekDayBar({
    required this.day,
    required this.totalSeconds,
    required this.isToday,
    required this.hasData,
  });

  final DateTime day;
  final int totalSeconds;
  final bool isToday;
  final bool hasData;
}

class WeekSummary {
  const WeekSummary({
    required this.days,
    required this.todaySeconds,
    required this.diffVsYesterdaySeconds,
    required this.maxSeconds,
  });

  final List<WeekDayBar> days;
  final int todaySeconds;
  final int? diffVsYesterdaySeconds;
  final int maxSeconds;
}

class RankedApp {
  const RankedApp({required this.item, required this.share});

  final UsageItem item;
  final double share;
}

WeekSummary buildWeekSummary({
  required List<DailyTotal> totals,
  required DateTime today,
  int? todaySecondsOverride,
}) {
  final dates = lastDays(7, from: today);
  final byKey = <String, DailyTotal>{
    for (final total in totals) formatIsoDate(total.day): total,
  };

  final bars = <WeekDayBar>[];
  for (var i = 0; i < dates.length; i++) {
    final day = dates[i];
    final isToday = i == dates.length - 1;
    final match = byKey[formatIsoDate(day)];
    var secs = match?.totalSeconds ?? 0;
    var hasData = match != null;
    if (isToday && todaySecondsOverride != null) {
      secs = todaySecondsOverride;
      hasData = true;
    }
    bars.add(
      WeekDayBar(
        day: day,
        totalSeconds: secs < 0 ? 0 : secs,
        isToday: isToday,
        hasData: hasData,
      ),
    );
  }

  final todayBar = bars.last;
  final yesterdayBar = bars[bars.length - 2];
  final diff = yesterdayBar.hasData
      ? todayBar.totalSeconds - yesterdayBar.totalSeconds
      : null;
  final maxSecs = bars.fold<int>(
    0,
    (max, b) => b.totalSeconds > max ? b.totalSeconds : max,
  );

  return WeekSummary(
    days: bars,
    todaySeconds: todayBar.totalSeconds,
    diffVsYesterdaySeconds: diff,
    maxSeconds: maxSecs,
  );
}

List<RankedApp> topAppsWithShare(List<UsageItem> items, {int limit = 3}) {
  final positive = items.where((e) => e.seconds > 0).toList()
    ..sort((a, b) {
      final cmp = b.seconds.compareTo(a.seconds);
      if (cmp != 0) return cmp;
      return a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
    });

  if (positive.isEmpty) return const [];
  final top = positive.take(limit).toList();
  final maxSecs = top.first.seconds;

  return [
    for (final item in top)
      RankedApp(
        item: item,
        share: maxSecs > 0 ? (item.seconds / maxSecs).clamp(0.0, 1.0) : 0.0,
      ),
  ];
}

bool isDeviceOnline(DateTime? lastSeen, {DateTime? now}) {
  if (lastSeen == null) return false;
  final current = now ?? DateTime.now();
  return current.difference(lastSeen).inSeconds <= onlineThresholdSeconds;
}

String readablePackageName(String pkg) {
  final trimmed = pkg.trim();
  if (trimmed.isEmpty) return pkg;
  final lastSegment = trimmed.split('.').last;
  final words = lastSegment
      .split(RegExp(r'[_-]+'))
      .where((w) => w.isNotEmpty)
      .map(
        (w) => w.length == 1
            ? w.toUpperCase()
            : '${w[0].toUpperCase()}${w.substring(1)}',
      )
      .toList();
  if (words.isEmpty) return trimmed;
  return words.join(' ');
}

String weekSummarySemantics(WeekSummary summary) {
  final parts = [
    for (final bar in summary.days)
      '${shortWeekday(bar.day)} ${formatSeconds(bar.totalSeconds)}',
  ];
  return Strings.weekChartSemantics(parts.join(', '));
}

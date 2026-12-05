import 'package:intl/intl.dart';

import '../constants/strings.dart';

String formatSeconds(int seconds) => formatMinutes(seconds ~/ 60);

String formatMinutes(int minutes) {
  final m = minutes < 0 ? 0 : minutes;
  final h = m ~/ 60;
  final rest = m % 60;
  if (h == 0) return '${rest}m';
  return '${h}h ${rest}m';
}

String updatedAgo(DateTime then, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(then);
  if (diff.inMinutes < 1) return Strings.updatedJustNow;
  if (diff.inMinutes < 60) return Strings.updatedMinutes(diff.inMinutes);
  if (diff.inHours < 24) return Strings.updatedHours(diff.inHours);
  return Strings.updatedDays(diff.inDays);
}

String formatClock(DateTime time) => DateFormat.jm().format(time);

String formatDiffMinutes(int diffSeconds) {
  final mins = (diffSeconds / 60).round();
  if (mins == 0) return Strings.diffSameAsYesterday;
  if (mins > 0) return Strings.diffMoreYesterday(mins);
  return Strings.diffLessYesterday(mins.abs());
}

String formatLastSeen(DateTime? lastSeen, {DateTime? now}) {
  if (lastSeen == null) return Strings.neverSeen;
  final diff = (now ?? DateTime.now()).difference(lastSeen);
  if (diff.inMinutes < 1) return Strings.lastSeenJustNow;
  if (diff.inMinutes < 60) return Strings.lastSeenMinutes(diff.inMinutes);
  if (diff.inHours < 24) return Strings.lastSeenHours(diff.inHours);
  return Strings.lastSeenDays(diff.inDays);
}

String formatOpenFor(DateTime since, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(since);
  final mins = diff.inMinutes;
  if (mins < 1) return Strings.openForLessThanMin;
  if (mins < 60) return Strings.openForMinutes(mins);
  return Strings.openForDuration(formatMinutes(mins));
}

String shortWeekday(DateTime day) => DateFormat.E().format(day);

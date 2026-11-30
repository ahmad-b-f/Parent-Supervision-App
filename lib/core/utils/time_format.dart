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

DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime endOfDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int weekdayNumber(DateTime d) => d.weekday;

List<DateTime> lastDays(int count, {DateTime? from}) {
  final today = startOfDay(from ?? DateTime.now());
  return List.generate(
    count,
    (i) => DateTime(today.year, today.month, today.day - (count - 1 - i)),
  );
}

String formatIsoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-');
  if (parts.length == 3) {
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y != null && m != null && d != null) {
      return DateTime(y, m, d);
    }
  }
  final parsed = DateTime.parse(iso).toLocal();
  return DateTime(parsed.year, parsed.month, parsed.day);
}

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

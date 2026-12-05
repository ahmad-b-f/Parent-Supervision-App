import '../../../../core/utils/date_utils.dart';

class DailyTotal {
  const DailyTotal({
    required this.day,
    required this.totalSeconds,
    required this.unlocks,
  });

  final DateTime day;
  final int totalSeconds;
  final int unlocks;

  factory DailyTotal.fromMap(Map<String, dynamic> map) {
    return DailyTotal(
      day: parseIsoDate(map['day'] as String),
      totalSeconds: (map['total_seconds'] as num?)?.toInt() ?? 0,
      unlocks: (map['unlocks'] as num?)?.toInt() ?? 0,
    );
  }
}

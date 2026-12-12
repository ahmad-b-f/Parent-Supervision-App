class AppLimit {
  const AppLimit({
    required this.childId,
    required this.package,
    required this.dailyMinutes,
    required this.days,
    required this.enabled,
    this.updatedAt,
  });

  final String childId;
  final String package;
  final int dailyMinutes;
  final Set<int> days;
  final bool enabled;
  final DateTime? updatedAt;

  AppLimit copyWith({
    int? dailyMinutes,
    Set<int>? days,
    bool? enabled,
    DateTime? updatedAt,
  }) {
    return AppLimit(
      childId: childId,
      package: package,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  List<int> get sortedDays {
    final list = days.where((d) => d >= 1 && d <= 7).toSet().toList()..sort();
    return list;
  }

  Map<String, dynamic> toMap() => {
    'child_id': childId,
    'package': package,
    'daily_minutes': dailyMinutes,
    'days': sortedDays,
    'enabled': enabled,
  };

  Map<String, dynamic> toJson() => {
    ...toMap(),
    if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
  };

  factory AppLimit.fromMap(Map<String, dynamic> map) {
    final rawDays = (map['days'] as List?) ?? const [];
    final parsedDays = <int>{};
    for (final d in rawDays) {
      final val = (d as num?)?.toInt();
      if (val != null && val >= 1 && val <= 7) {
        parsedDays.add(val);
      }
    }
    final updatedRaw = map['updated_at'] as String?;
    return AppLimit(
      childId: map['child_id'] as String,
      package: map['package'] as String,
      dailyMinutes: (map['daily_minutes'] as num).toInt(),
      days: parsedDays,
      enabled: (map['enabled'] as bool?) ?? true,
      updatedAt: updatedRaw != null
          ? DateTime.tryParse(updatedRaw)?.toLocal()
          : null,
    );
  }
}

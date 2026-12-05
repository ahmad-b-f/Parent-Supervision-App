class UsageItem {
  const UsageItem({
    required this.package,
    required this.appName,
    required this.seconds,
    required this.opens,
  });

  final String package;
  final String appName;
  final int seconds;
  final int opens;

  factory UsageItem.fromMap(
    Map<String, dynamic> map, {
    required String appName,
  }) {
    return UsageItem(
      package: map['package'] as String,
      appName: appName,
      seconds: (map['seconds'] as num?)?.toInt() ?? 0,
      opens: (map['opens'] as num?)?.toInt() ?? 0,
    );
  }
}

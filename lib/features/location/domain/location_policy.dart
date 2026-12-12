import 'dart:math' as math;

class LocationPolicy {
  static const double maxAccuracyMeters = 200;
  static const Duration minHistoryInterval = Duration(minutes: 2);
  static const Duration maxHistoryInterval = Duration(minutes: 10);
  static const double minHistoryDistanceMeters = 50;
  static const Duration staleThreshold = Duration(minutes: 15);
  static const int maxHistoryPoints = 300;
  static const int maxQueuedPoints = 500;
  static const double _earthRadiusMeters = 6371000;

  static double haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double _toRad(double deg) => deg * (math.pi / 180);

  static bool isAccuracyAcceptable(double? accuracyMeters) {
    if (accuracyMeters == null) return true;
    return accuracyMeters >= 0 && accuracyMeters <= maxAccuracyMeters;
  }

  static bool shouldRecordHistory({
    required double lat,
    required double lng,
    required DateTime recordedAt,
    double? lastLat,
    double? lastLng,
    DateTime? lastRecordedAt,
  }) {
    if (lastRecordedAt == null || lastLat == null || lastLng == null) {
      return true;
    }
    final elapsed = recordedAt.difference(lastRecordedAt);
    if (elapsed < minHistoryInterval) return false;
    if (elapsed >= maxHistoryInterval) return true;
    return haversineMeters(lastLat, lastLng, lat, lng) >=
        minHistoryDistanceMeters;
  }

  static bool isLocationStale({
    required DateTime? locAt,
    required bool deviceOnline,
    required DateTime now,
  }) {
    if (!deviceOnline || locAt == null) return false;
    return now.difference(locAt) >= staleThreshold;
  }

  static List<T> thinPoints<T>(
    List<T> points, {
    int maxCount = maxHistoryPoints,
  }) {
    if (points.length <= maxCount) return List<T>.from(points);
    if (maxCount <= 0) return const [];
    if (maxCount == 1) return [points.first];

    final out = <T>[];
    final lastIndex = points.length - 1;
    for (var i = 0; i < maxCount; i++) {
      final idx = ((i * lastIndex) / (maxCount - 1)).round();
      out.add(points[idx]);
    }
    return out;
  }
}

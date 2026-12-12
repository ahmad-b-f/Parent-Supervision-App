class LocationPoint {
  const LocationPoint({
    this.id,
    required this.childId,
    required this.lat,
    required this.lng,
    this.accuracy,
    required this.recordedAt,
  });

  final int? id;
  final String childId;
  final double lat;
  final double lng;
  final double? accuracy;
  final DateTime recordedAt;

  Map<String, dynamic> toInsertMap() => {
    'child_id': childId,
    'lat': lat,
    'lng': lng,
    'accuracy': accuracy,
    'recorded_at': recordedAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'child_id': childId,
    'lat': lat,
    'lng': lng,
    'accuracy': accuracy,
    'recorded_at': recordedAt.toUtc().toIso8601String(),
  };

  factory LocationPoint.fromMap(Map<String, dynamic> map) {
    return LocationPoint(
      id: (map['id'] as num?)?.toInt(),
      childId: map['child_id'] as String,
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
      recordedAt: DateTime.parse(map['recorded_at'] as String).toLocal(),
    );
  }
}

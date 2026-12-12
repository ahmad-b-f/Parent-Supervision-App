import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/location/domain/location_policy.dart';

void main() {
  final baseTime = DateTime(2026, 6, 1, 12, 0, 0);

  group('isAccuracyAcceptable', () {
    test('accepts up to 200 m and rejects above 200 m', () {
      expect(LocationPolicy.isAccuracyAcceptable(199), isTrue);
      expect(LocationPolicy.isAccuracyAcceptable(200), isTrue);
      expect(LocationPolicy.isAccuracyAcceptable(201), isFalse);
      expect(LocationPolicy.isAccuracyAcceptable(-1), isFalse);
      expect(LocationPolicy.isAccuracyAcceptable(null), isTrue);
    });
  });

  group('haversineMeters', () {
    test('returns 0 for identical points and known distances for shifts', () {
      expect(
        LocationPolicy.haversineMeters(31.5204, 74.3587, 31.5204, 74.3587),
        0,
      );

      final oneDegLat = LocationPolicy.haversineMeters(0, 0, 1, 0);
      expect(oneDegLat, closeTo(111195, 250));

      final shortMove = LocationPolicy.haversineMeters(
        31.5204,
        74.3587,
        31.5209,
        74.3587,
      );
      expect(shortMove, closeTo(55.6, 2));
    });
  });

  group('shouldRecordHistory', () {
    const lat1 = 31.5204;
    const lng1 = 74.3587;
    const latMoved60m = 31.52095;
    const latMoved15m = 31.52052;

    test('always records first point when no prior point exists', () {
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: lat1,
          lng: lng1,
          recordedAt: baseTime,
        ),
        isTrue,
      );
    });

    test('skips when under 2 minutes even if moved > 50 m', () {
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: latMoved60m,
          lng: lng1,
          recordedAt: baseTime.add(const Duration(seconds: 119)),
          lastLat: lat1,
          lastLng: lng1,
          lastRecordedAt: baseTime,
        ),
        isFalse,
      );
    });

    test('records when at least 2 minutes and moved >= 50 m', () {
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: latMoved60m,
          lng: lng1,
          recordedAt: baseTime.add(const Duration(minutes: 2)),
          lastLat: lat1,
          lastLng: lng1,
          lastRecordedAt: baseTime,
        ),
        isTrue,
      );
    });

    test('skips between 2 and 10 minutes when stationary (< 50 m)', () {
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: latMoved15m,
          lng: lng1,
          recordedAt: baseTime.add(const Duration(minutes: 5)),
          lastLat: lat1,
          lastLng: lng1,
          lastRecordedAt: baseTime,
        ),
        isFalse,
      );
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: lat1,
          lng: lng1,
          recordedAt: baseTime.add(const Duration(minutes: 9, seconds: 59)),
          lastLat: lat1,
          lastLng: lng1,
          lastRecordedAt: baseTime,
        ),
        isFalse,
      );
    });

    test('records after 10 minutes even when stationary', () {
      expect(
        LocationPolicy.shouldRecordHistory(
          lat: lat1,
          lng: lng1,
          recordedAt: baseTime.add(const Duration(minutes: 10)),
          lastLat: lat1,
          lastLng: lng1,
          lastRecordedAt: baseTime,
        ),
        isTrue,
      );
    });
  });

  group('isLocationStale', () {
    test('checks 14, 15, and 16 minutes only while device is online', () {
      final locAt = baseTime;

      expect(
        LocationPolicy.isLocationStale(
          locAt: locAt,
          deviceOnline: true,
          now: locAt.add(const Duration(minutes: 14)),
        ),
        isFalse,
      );
      expect(
        LocationPolicy.isLocationStale(
          locAt: locAt,
          deviceOnline: true,
          now: locAt.add(const Duration(minutes: 15)),
        ),
        isTrue,
      );
      expect(
        LocationPolicy.isLocationStale(
          locAt: locAt,
          deviceOnline: true,
          now: locAt.add(const Duration(minutes: 16)),
        ),
        isTrue,
      );
      expect(
        LocationPolicy.isLocationStale(
          locAt: locAt,
          deviceOnline: false,
          now: locAt.add(const Duration(minutes: 20)),
        ),
        isFalse,
      );
      expect(
        LocationPolicy.isLocationStale(
          locAt: null,
          deviceOnline: true,
          now: baseTime,
        ),
        isFalse,
      );
    });
  });
}

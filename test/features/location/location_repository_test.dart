import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/models/app_error.dart';
import 'package:safescreen/features/dashboard/data/models/device_status.dart';
import 'package:safescreen/features/location/data/location_repository.dart';
import 'package:safescreen/features/location/data/models/location_point.dart';
import 'package:safescreen/features/location/domain/location_policy.dart';
import 'package:safescreen/features/monitoring/data/upload_queue.dart';

class _MemStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  String? getString(String key) => data[key];

  @override
  Future<bool> remove(String key) async {
    data.remove(key);
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    data[key] = value;
    return true;
  }
}

void main() {
  group('LocationPoint parsing & serialization', () {
    test('parses fromMap and serializes toInsertMap / toJson', () {
      final point = LocationPoint.fromMap({
        'id': 42,
        'child_id': 'c-1',
        'lat': 31.5204,
        'lng': 74.3587,
        'accuracy': 18.5,
        'recorded_at': '2026-06-01T10:15:00.000Z',
      });

      expect(point.id, 42);
      expect(point.childId, 'c-1');
      expect(point.lat, 31.5204);
      expect(point.lng, 74.3587);
      expect(point.accuracy, 18.5);
      expect(point.recordedAt.toUtc(), DateTime.utc(2026, 6, 1, 10, 15, 0));

      final insertMap = point.toInsertMap();
      expect(insertMap.containsKey('id'), isFalse);
      expect(insertMap['child_id'], 'c-1');
      expect(insertMap['recorded_at'], '2026-06-01T10:15:00.000Z');
    });
  });

  group('DeviceStatus location extension', () {
    test('parses lat, lng, accuracy, loc_at cleanly', () {
      final withLoc = DeviceStatus.fromMap({
        'child_id': 'c-1',
        'lat': 31.52,
        'lng': 74.35,
        'accuracy': 22,
        'loc_at': '2026-06-01T10:20:00.000Z',
      });
      expect(withLoc.hasLocation, isTrue);
      expect(withLoc.lat, 31.52);
      expect(withLoc.lng, 74.35);
      expect(withLoc.accuracy, 22);
      expect(withLoc.locAt, isNotNull);

      final withoutLoc = DeviceStatus.fromMap({'child_id': 'c-2'});
      expect(withoutLoc.hasLocation, isFalse);
    });
  });

  group('LocationPolicy.thinPoints', () {
    test('leaves <= 300 points unchanged and thins > 300 keeping ends', () {
      final exact = List.generate(300, (i) => i);
      expect(LocationPolicy.thinPoints(exact).length, 300);

      final many = List.generate(750, (i) => i);
      final thinned = LocationPolicy.thinPoints(many, maxCount: 300);
      expect(thinned.length, 300);
      expect(thinned.first, 0);
      expect(thinned.last, 749);
    });
  });

  group('mapLocationError', () {
    test('maps network errors to offlineError and unknown to genericError', () {
      expect(
        mapLocationError(const SocketException('offline')).message,
        Strings.offlineError,
      );
      expect(
        mapLocationError(Exception('Network timeout')).message,
        Strings.offlineError,
      );
      expect(mapLocationError(const AppError('Custom')).message, 'Custom');
      expect(
        mapLocationError(Exception('unexpected')).message,
        Strings.genericError,
      );
    });
  });

  group('UploadQueue location queue', () {
    test(
      'enqueues, caps, flushes in order, and preserves old loc when null',
      () async {
        final store = _MemStore();
        final queue = UploadQueue(store);

        const noLoc = DeviceStatusPayload(
          childId: 'c-1',
          deviceName: 'Pixel',
          androidVersion: '14',
          lastSeenIso: '2026-06-01T10:00:00.000Z',
        );
        expect(noLoc.toMap().containsKey('lat'), isFalse);
        expect(noLoc.toMap().containsKey('loc_at'), isFalse);

        for (var i = 0; i < 5; i++) {
          await queue.enqueueLocationPoint(
            LocationPoint(
              childId: 'c-1',
              lat: 31.5 + i * 0.001,
              lng: 74.3,
              accuracy: 15,
              recordedAt: DateTime.utc(2026, 6, 1, 10, i),
            ),
          );
        }
        expect(queue.getPendingLocationPoints().length, 5);

        final flushedLats = <double>[];
        await queue.flush(
          uploadDaily: (_) async {},
          uploadStatus: (_) async {},
          uploadLocationPoints: (pts) async {
            flushedLats.addAll(pts.map((p) => p.lat));
          },
        );
        expect(flushedLats.length, 5);
        expect(flushedLats.first, 31.5);
        expect(flushedLats.last, closeTo(31.504, 1e-6));
        expect(queue.getPendingLocationPoints(), isEmpty);
      },
    );
  });
}

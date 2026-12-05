import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/monitoring/data/upload_queue.dart';

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  String? getString(String key) => _data[key];

  @override
  Future<bool> remove(String key) async {
    _data.remove(key);
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _data[key] = value;
    return true;
  }
}

void main() {
  late InMemoryKeyValueStore store;
  late UploadQueue queue;

  setUp(() {
    store = InMemoryKeyValueStore();
    queue = UploadQueue(store);
  });

  test('keeps only the latest status and latest snapshot per day', () async {
    await queue.enqueueStatus(
      const DeviceStatusPayload(
        childId: 'c1',
        deviceName: 'Pixel',
        androidVersion: '14',
        battery: 80,
        lastSeenIso: '2026-12-01T10:00:00Z',
      ),
    );
    await queue.enqueueStatus(
      const DeviceStatusPayload(
        childId: 'c1',
        deviceName: 'Pixel',
        androidVersion: '14',
        battery: 75,
        lastSeenIso: '2026-12-01T10:01:00Z',
      ),
    );

    expect(queue.getPendingStatus()?.battery, 75);

    await queue.enqueueDaily(
      const DailySnapshotPayload(
        childId: 'c1',
        day: '2026-12-01',
        totalSeconds: 100,
        unlocks: 2,
        apps: [],
      ),
    );
    await queue.enqueueDaily(
      const DailySnapshotPayload(
        childId: 'c1',
        day: '2026-12-01',
        totalSeconds: 250,
        unlocks: 4,
        apps: [],
      ),
    );

    final pending = queue.getPendingDaily();
    expect(pending.length, 1);
    expect(pending['2026-12-01']?.totalSeconds, 250);
  });

  test('caps queued days to maxDays keeping newest', () async {
    for (var d = 1; d <= 10; d++) {
      final day = '2026-12-${d.toString().padLeft(2, '0')}';
      await queue.enqueueDaily(
        DailySnapshotPayload(
          childId: 'c1',
          day: day,
          totalSeconds: d * 10,
          unlocks: 1,
          apps: const [],
        ),
      );
    }

    final pending = queue.getPendingDaily();
    expect(pending.length, UploadQueue.maxDays);
    expect(pending.containsKey('2026-12-01'), isFalse);
    expect(pending.containsKey('2026-12-04'), isTrue);
    expect(pending.containsKey('2026-12-10'), isTrue);
  });

  test(
    'flushes oldest daily snapshot first, then status, and stops on error',
    () async {
      await queue.enqueueDaily(
        const DailySnapshotPayload(
          childId: 'c1',
          day: '2026-12-02',
          totalSeconds: 20,
          unlocks: 1,
          apps: [],
        ),
      );
      await queue.enqueueDaily(
        const DailySnapshotPayload(
          childId: 'c1',
          day: '2026-12-01',
          totalSeconds: 10,
          unlocks: 1,
          apps: [],
        ),
      );
      await queue.enqueueStatus(
        const DeviceStatusPayload(
          childId: 'c1',
          deviceName: 'Pixel',
          androidVersion: '14',
          lastSeenIso: '2026-12-02T10:00:00Z',
        ),
      );

      final order = <String>[];
      await expectLater(
        queue.flush(
          uploadDaily: (d) async {
            if (d.day == '2026-12-02') throw Exception('offline');
            order.add('daily:${d.day}');
          },
          uploadStatus: (s) async {
            order.add('status:${s.lastSeenIso}');
          },
        ),
        throwsException,
      );

      expect(order, ['daily:2026-12-01']);
      expect(queue.getPendingDaily().keys, ['2026-12-02']);
      expect(queue.getPendingStatus(), isNotNull);

      await queue.flush(
        uploadDaily: (d) async => order.add('daily:${d.day}'),
        uploadStatus: (s) async => order.add('status'),
      );

      expect(order, ['daily:2026-12-01', 'daily:2026-12-02', 'status']);
      expect(queue.getPendingDaily(), isEmpty);
      expect(queue.getPendingStatus(), isNull);
    },
  );
}

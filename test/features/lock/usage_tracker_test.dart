import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/lock/service/usage_tracker.dart';
import 'package:safescreen_native/safescreen_native.dart';

void main() {
  test('recomputes on package change, accumulates between recomputes, refreshes every 30s, rolls at midnight', () async {
    var now = DateTime(2026, 6, 1, 10, 0, 0);
    var loads = 0;
    List<NativeUsageEvent> eventsForLoad = const [];

    final tracker = UsageTracker(
      now: () => now,
      loadEvents: (startMs, endMs) async {
        loads++;
        return eventsForLoad;
      },
    );

    const yt = 'com.google.android.youtube';
    const chrome = 'com.android.chrome';

    eventsForLoad = [
      NativeUsageEvent(
        package: yt,
        type: UsageEventType.resumed,
        timestampMs: DateTime(2026, 6, 1, 9, 59, 0).millisecondsSinceEpoch,
      ),
    ];

    // First call recomputes from events -> 60s
    expect(
      await tracker.secondsUsedToday(
        foregroundPackage: yt,
        excludedPackages: const {},
      ),
      60,
    );
    expect(loads, 1);

    // 10 seconds later on same app -> accumulates without recomputing events
    now = now.add(const Duration(seconds: 10));
    expect(
      await tracker.secondsUsedToday(
        foregroundPackage: yt,
        excludedPackages: const {},
      ),
      70,
    );
    expect(loads, 1);

    // At +30s since initial recompute -> refreshes from events
    now = now.add(const Duration(seconds: 20));
    expect(
      await tracker.secondsUsedToday(
        foregroundPackage: yt,
        excludedPackages: const {},
      ),
      90,
    );
    expect(loads, 2);

    // Foreground package changes -> recomputes right away
    eventsForLoad = [
      ...eventsForLoad,
      NativeUsageEvent(
        package: chrome,
        type: UsageEventType.resumed,
        timestampMs: DateTime(2026, 6, 1, 10, 0, 30).millisecondsSinceEpoch,
      ),
    ];
    now = now.add(const Duration(seconds: 5));
    expect(
      await tracker.secondsUsedToday(
        foregroundPackage: chrome,
        excludedPackages: const {},
      ),
      5,
    );
    expect(loads, 3);

    // Midnight rollover -> resets day range and recomputes
    now = DateTime(2026, 6, 2, 0, 0, 5);
    eventsForLoad = [
      NativeUsageEvent(
        package: chrome,
        type: UsageEventType.resumed,
        timestampMs: DateTime(2026, 6, 2, 0, 0, 0).millisecondsSinceEpoch,
      ),
    ];
    expect(
      await tracker.secondsUsedToday(
        foregroundPackage: chrome,
        excludedPackages: const {},
      ),
      5,
    );
    expect(loads, 4);
  });
}

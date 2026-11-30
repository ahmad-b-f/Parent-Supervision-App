import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/utils/time_format.dart';

void main() {
  group('formatMinutes', () {
    test('minutes only', () => expect(formatMinutes(38), '38m'));
    test('hours and minutes', () => expect(formatMinutes(106), '1h 46m'));
    test('exact hour', () => expect(formatMinutes(120), '2h 0m'));
    test('zero', () => expect(formatMinutes(0), '0m'));
    test('negative is clamped', () => expect(formatMinutes(-5), '0m'));
  });

  test('formatSeconds drops leftover seconds', () {
    expect(formatSeconds(3 * 60 + 59), '3m');
    expect(formatSeconds(6360), '1h 46m');
  });

  group('updatedAgo', () {
    final now = DateTime(2026, 1, 10, 12);

    test('under a minute', () {
      final t = now.subtract(const Duration(seconds: 20));
      expect(updatedAgo(t, now: now), Strings.updatedJustNow);
    });

    test('minutes', () {
      final t = now.subtract(const Duration(minutes: 2));
      expect(updatedAgo(t, now: now), 'Updated 2 min ago');
    });

    test('hours', () {
      final t = now.subtract(const Duration(hours: 3, minutes: 10));
      expect(updatedAgo(t, now: now), 'Updated 3 h ago');
    });

    test('days', () {
      final t = now.subtract(const Duration(days: 2));
      expect(updatedAgo(t, now: now), 'Updated 2 d ago');
    });
  });
}

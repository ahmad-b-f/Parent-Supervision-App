import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/usage_calc.dart';
import 'upload_queue.dart';

class UsageRepository {
  const UsageRepository(this._client);

  final SupabaseClient _client;

  Future<void> upsertSnapshot(
    DailySnapshotPayload snapshot, {
    Map<String, AppUsageStat>? changedOnly,
  }) async {
    final rows = changedOnly != null
        ? [
            for (final entry in changedOnly.entries)
              {
                'child_id': snapshot.childId,
                'day': snapshot.day,
                'package': entry.key,
                'seconds': entry.value.seconds,
                'opens': entry.value.opens,
              },
          ]
        : [
            for (final app in snapshot.apps)
              {
                'child_id': snapshot.childId,
                'day': snapshot.day,
                'package': app.package,
                'seconds': app.seconds,
                'opens': app.opens,
              },
          ];

    if (rows.isNotEmpty) {
      await _client
          .from('usage_daily')
          .upsert(rows, onConflict: 'child_id,day,package');
    }

    await _client.from('screen_stats_daily').upsert({
      'child_id': snapshot.childId,
      'day': snapshot.day,
      'total_seconds': snapshot.totalSeconds,
      'unlocks': snapshot.unlocks,
    }, onConflict: 'child_id,day');
  }
}

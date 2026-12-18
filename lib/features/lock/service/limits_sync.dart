import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../apps_limits/data/limits_repository.dart';
import '../../monitoring/data/upload_queue.dart';
import '../data/limits_cache.dart';

class LimitsSync {
  LimitsSync({
    required SharedPreferences prefs,
    SupabaseClient? client,
    LimitsRepository? repository,
    this.onLimitsChanged,
  }) : _cache = LimitsCache(PrefsKeyValueStore(prefs)),
       _client = client,
       _repo =
           repository ??
           (client != null ? SupabaseLimitsRepository(client) : null);

  static const Duration fallbackRefreshInterval = Duration(minutes: 2);

  final LimitsCache _cache;
  final SupabaseClient? _client;
  final LimitsRepository? _repo;
  final void Function()? onLimitsChanged;

  Timer? _timer;
  RealtimeChannel? _channel;
  String? _activeChildId;
  bool _refreshing = false;

  Future<void> ensureStarted(String childId) async {
    if (_activeChildId == childId && _timer != null) return;
    await stop();
    if (_repo == null) return;

    _activeChildId = childId;
    unawaited(refreshNow(childId));

    final client = _client;
    if (client != null) {
      try {
        _channel = client
            .channel(
              'child_limits_${childId}_${DateTime.now().microsecondsSinceEpoch}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'app_limits',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'child_id',
                value: childId,
              ),
              callback: (_) => unawaited(refreshNow(childId)),
            )
            .subscribe();
      } catch (_) {}
    }

    _timer = Timer.periodic(
      fallbackRefreshInterval,
      (_) => unawaited(refreshNow(childId)),
    );
  }

  Future<void> refreshNow(String childId) async {
    final repo = _repo;
    if (repo == null || _refreshing) return;
    _refreshing = true;
    try {
      final limits = await repo.getLimits(childId);
      await _cache.save(childId, limits);
      onLimitsChanged?.call();
    } catch (_) {
      // Keep cached limits intact when offline or on transient errors.
    } finally {
      _refreshing = false;
    }
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    _activeChildId = null;

    final ch = _channel;
    _channel = null;
    final client = _client;
    if (ch != null && client != null) {
      try {
        await client.removeChannel(ch);
      } catch (_) {}
    }
  }
}

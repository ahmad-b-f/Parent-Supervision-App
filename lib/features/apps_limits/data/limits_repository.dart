import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../../lock/domain/exempt_apps.dart';
import 'apps_repository.dart';
import 'models/app_limit.dart';

abstract class LimitsRepository {
  Future<List<AppLimit>> getLimits(String childId);
  Stream<List<AppLimit>> watchLimits(String childId);
  Future<AppLimit> upsertLimit(AppLimit limit);
  Future<void> setEnabled({
    required String childId,
    required String package,
    required bool enabled,
  });
  Future<void> deleteLimit({required String childId, required String package});
}

class SupabaseLimitsRepository implements LimitsRepository {
  const SupabaseLimitsRepository(this._client);

  final SupabaseClient _client;

  static const _columns =
      'child_id, package, daily_minutes, days, enabled, updated_at';

  @override
  Future<List<AppLimit>> getLimits(String childId) async {
    try {
      final res = await _client
          .from('app_limits')
          .select(_columns)
          .eq('child_id', childId)
          .order('package', ascending: true);

      return (res as List)
          .map((e) => AppLimit.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw mapAppsLimitsError(e);
    }
  }

  @override
  Stream<List<AppLimit>> watchLimits(String childId) {
    late final StreamController<List<AppLimit>> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> refresh() async {
      if (closed) return;
      try {
        final limits = await getLimits(childId);
        if (!closed) controller.add(limits);
      } catch (e, st) {
        if (!closed) controller.addError(mapAppsLimitsError(e), st);
      }
    }

    controller = StreamController<List<AppLimit>>(
      onListen: () {
        refresh();
        channel = _client
            .channel(
              'app_limits_${childId}_${DateTime.now().microsecondsSinceEpoch}',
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
              callback: (_) => refresh(),
            )
            .subscribe();
      },
      onCancel: () async {
        closed = true;
        final ch = channel;
        channel = null;
        if (ch != null) {
          await _client.removeChannel(ch);
        }
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Future<AppLimit> upsertLimit(AppLimit limit) async {
    if (ExemptApps.isExempt(limit.package)) {
      throw const AppError(Strings.exemptAppLimitError);
    }
    if (limit.dailyMinutes < 0 ||
        limit.dailyMinutes > 1440 ||
        limit.sortedDays.isEmpty) {
      throw const AppError(Strings.invalidLimitError);
    }

    try {
      final res = await _client
          .from('app_limits')
          .upsert(limit.toMap(), onConflict: 'child_id,package')
          .select(_columns)
          .single();
      return AppLimit.fromMap(Map<String, dynamic>.from(res));
    } catch (e) {
      throw mapAppsLimitsError(e);
    }
  }

  @override
  Future<void> setEnabled({
    required String childId,
    required String package,
    required bool enabled,
  }) async {
    try {
      await _client
          .from('app_limits')
          .update({'enabled': enabled})
          .eq('child_id', childId)
          .eq('package', package);
    } catch (e) {
      throw mapAppsLimitsError(e);
    }
  }

  @override
  Future<void> deleteLimit({
    required String childId,
    required String package,
  }) async {
    try {
      await _client
          .from('app_limits')
          .delete()
          .eq('child_id', childId)
          .eq('package', package);
    } catch (e) {
      throw mapAppsLimitsError(e);
    }
  }
}

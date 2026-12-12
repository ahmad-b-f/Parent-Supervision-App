import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/week_summary.dart';
import 'models/daily_total.dart';
import 'models/device_status.dart';
import 'models/usage_item.dart';

AppError mapDashboardError(Object error) {
  if (error is AppError) return error;
  if (error is SocketException) return const AppError(Strings.offlineError);
  final msg = error.toString().toLowerCase();
  if (msg.contains('socket') ||
      msg.contains('network') ||
      msg.contains('connection') ||
      msg.contains('failed host lookup')) {
    return const AppError(Strings.offlineError);
  }
  return const AppError(Strings.genericError);
}

List<UsageItem> joinUsageWithApps({
  required List<Map<String, dynamic>> usageRows,
  required List<Map<String, dynamic>> appRows,
}) {
  final appNames = <String, String>{};
  for (final row in appRows) {
    final pkg = row['package'] as String?;
    final name = (row['app_name'] as String?)?.trim() ?? '';
    if (pkg != null && name.isNotEmpty) {
      appNames[pkg] = name;
    }
  }

  final items = <UsageItem>[
    for (final row in usageRows)
      UsageItem.fromMap(
        row,
        appName:
            appNames[row['package'] as String] ??
            readablePackageName(row['package'] as String),
      ),
  ];

  items.sort((a, b) {
    final cmp = b.seconds.compareTo(a.seconds);
    if (cmp != 0) return cmp;
    return a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
  });
  return items;
}

abstract class DashboardRepository {
  Future<DeviceStatus?> getDeviceStatus(String childId);
  Stream<DeviceStatus?> watchDeviceStatus(String childId);
  Future<List<UsageItem>> getTodayUsage(String childId, DateTime today);
  Future<List<DailyTotal>> getWeekTotals(String childId, DateTime today);
}

class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  static const _deviceColumns =
      'child_id, device_name, android_version, battery, last_seen, '
      'current_package, current_app_name, current_app_since, '
      'lat, lng, accuracy, loc_at';

  @override
  Future<DeviceStatus?> getDeviceStatus(String childId) async {
    try {
      final res = await _client
          .from('child_devices')
          .select(_deviceColumns)
          .eq('child_id', childId)
          .maybeSingle();
      if (res == null) return null;
      return DeviceStatus.fromMap(Map<String, dynamic>.from(res));
    } catch (e) {
      throw mapDashboardError(e);
    }
  }

  @override
  Stream<DeviceStatus?> watchDeviceStatus(String childId) {
    late final StreamController<DeviceStatus?> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> refresh() async {
      if (closed) return;
      try {
        final status = await getDeviceStatus(childId);
        if (!closed) controller.add(status);
      } catch (e, st) {
        if (!closed) controller.addError(mapDashboardError(e), st);
      }
    }

    controller = StreamController<DeviceStatus?>(
      onListen: () {
        refresh();
        channel = _client
            .channel(
              'child_device_${childId}_${DateTime.now().microsecondsSinceEpoch}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'child_devices',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'child_id',
                value: childId,
              ),
              callback: (payload) {
                if (closed) return;
                if (payload.eventType == PostgresChangeEvent.delete) {
                  controller.add(null);
                  return;
                }
                final record = payload.newRecord;
                if (record.isEmpty) {
                  refresh();
                  return;
                }
                try {
                  controller.add(
                    DeviceStatus.fromMap(Map<String, dynamic>.from(record)),
                  );
                } catch (_) {
                  refresh();
                }
              },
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
  Future<List<UsageItem>> getTodayUsage(String childId, DateTime today) async {
    try {
      final dayIso = formatIsoDate(today);
      final results = await Future.wait([
        _client
            .from('usage_daily')
            .select('package, seconds, opens')
            .eq('child_id', childId)
            .eq('day', dayIso),
        _client
            .from('installed_apps')
            .select('package, app_name')
            .eq('child_id', childId),
      ]);

      final usageRows = (results[0] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final appRows = (results[1] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      return joinUsageWithApps(usageRows: usageRows, appRows: appRows);
    } catch (e) {
      throw mapDashboardError(e);
    }
  }

  @override
  Future<List<DailyTotal>> getWeekTotals(String childId, DateTime today) async {
    try {
      final startDay = lastDays(7, from: today).first;
      final res = await _client
          .from('screen_stats_daily')
          .select('day, total_seconds, unlocks')
          .eq('child_id', childId)
          .gte('day', formatIsoDate(startDay))
          .lte('day', formatIsoDate(today))
          .order('day', ascending: true);

      return (res as List)
          .map((e) => DailyTotal.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw mapDashboardError(e);
    }
  }
}

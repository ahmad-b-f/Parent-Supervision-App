import 'package:safescreen_native/safescreen_native.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InstalledAppsRepository {
  const InstalledAppsRepository(this._client);

  final SupabaseClient _client;

  Future<void> syncInstalledApps(String childId, List<NativeApp> apps) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final rows = [
      for (final app in apps)
        {
          'child_id': childId,
          'package': app.package,
          'app_name': app.appName,
          'is_system': app.isSystem,
          'updated_at': nowIso,
        },
    ];

    if (rows.isNotEmpty) {
      await _client
          .from('installed_apps')
          .upsert(rows, onConflict: 'child_id,package');
    }

    final existing = await _client
        .from('installed_apps')
        .select('package')
        .eq('child_id', childId);

    final currentSet = apps.map((e) => e.package).toSet();
    final removed = <String>[];
    for (final row in (existing as List)) {
      final pkg = (row as Map)['package'] as String?;
      if (pkg != null && !currentSet.contains(pkg)) {
        removed.add(pkg);
      }
    }

    if (removed.isNotEmpty) {
      await _client
          .from('installed_apps')
          .delete()
          .eq('child_id', childId)
          .inFilter('package', removed);
    }
  }
}

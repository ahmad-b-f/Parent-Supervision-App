import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_client.dart';
import '../../../dashboard/data/models/usage_item.dart';
import '../../../lock/data/limits_cache.dart';
import '../../../lock/domain/exempt_apps.dart';
import '../../data/apps_repository.dart';
import '../../data/limits_repository.dart';
import '../../data/models/app_limit.dart';
import '../../data/models/installed_app.dart';

enum AppsFilter { all, withLimits }

class AppLimitEntry {
  const AppLimitEntry({
    required this.app,
    required this.usedSeconds,
    this.limit,
  });

  final InstalledApp app;
  final int usedSeconds;
  final AppLimit? limit;
}

final appsRepositoryProvider = Provider<AppsRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseAppsRepository(client);
});

final limitsRepositoryProvider = Provider<LimitsRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseLimitsRepository(client);
});

final installedAppsProvider = FutureProvider.family<List<InstalledApp>, String>(
  (ref, childId) async {
    final repo = ref.watch(appsRepositoryProvider);
    if (repo == null) return const [];
    return repo.getInstalledApps(childId);
  },
  retry: (_, _) => null,
);

final appLimitsProvider = StreamProvider.family<List<AppLimit>, String>((
  ref,
  childId,
) {
  final repo = ref.watch(limitsRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchLimits(childId);
}, retry: (_, _) => null);

final childCachedLimitsProvider = FutureProvider.family<List<AppLimit>, String>(
  (ref, childId) async {
    final cached = await LimitsCache.reloadAndRead(childId);
    return cached.limits.values.toList();
  },
  retry: (_, _) => null,
);

List<AppLimitEntry> buildAppEntries({
  required List<InstalledApp> apps,
  required List<UsageItem> usage,
  required List<AppLimit> limits,
  required String query,
  required AppsFilter filter,
  required bool showSystemApps,
}) {
  final usedByPkg = <String, int>{
    for (final item in usage) item.package: item.seconds,
  };
  final limitsByPkg = <String, AppLimit>{
    for (final limit in limits) limit.package: limit,
  };
  final normalizedQuery = query.trim().toLowerCase();

  final entries = <AppLimitEntry>[];
  for (final app in apps) {
    if (ExemptApps.isExempt(app.package)) continue;
    final limit = limitsByPkg[app.package];
    if (!showSystemApps && app.isSystem && limit == null) continue;
    if (filter == AppsFilter.withLimits && limit == null) continue;
    if (normalizedQuery.isNotEmpty) {
      final matchesName = app.appName.toLowerCase().contains(normalizedQuery);
      final matchesPkg = app.package.toLowerCase().contains(normalizedQuery);
      if (!matchesName && !matchesPkg) continue;
    }

    entries.add(
      AppLimitEntry(
        app: app,
        usedSeconds: usedByPkg[app.package] ?? 0,
        limit: limit,
      ),
    );
  }

  entries.sort((a, b) {
    final aUsed = a.usedSeconds > 0 ? 1 : 0;
    final bUsed = b.usedSeconds > 0 ? 1 : 0;
    if (aUsed != bUsed) return bUsed.compareTo(aUsed);
    if (a.usedSeconds != b.usedSeconds) {
      return b.usedSeconds.compareTo(a.usedSeconds);
    }
    return a.app.appName.toLowerCase().compareTo(b.app.appName.toLowerCase());
  });

  return entries;
}

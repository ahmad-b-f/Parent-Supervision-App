import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/prefs.dart';
import '../../../../core/services/supabase_client.dart';
import '../../../pairing/data/models/link.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../../data/dashboard_repository.dart';
import '../../data/models/daily_total.dart';
import '../../data/models/device_status.dart';
import '../../data/models/usage_item.dart';

const String selectedChildPrefKey = 'selected_child_id_v1';

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

final dashboardRepositoryProvider = Provider<DashboardRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseDashboardRepository(client);
});

class SelectedChildNotifier extends Notifier<String?> {
  bool _userSelected = false;

  @override
  String? build() {
    ref.listen<AsyncValue<Prefs>>(prefsProvider, (_, next) {
      if (_userSelected) return;
      final saved = next.asData?.value.getString(selectedChildPrefKey);
      if (saved != null && saved.isNotEmpty) {
        state = saved;
      }
    });
    final prefs = ref.watch(prefsProvider).asData?.value;
    return prefs?.getString(selectedChildPrefKey);
  }

  Future<void> select(String childId) async {
    _userSelected = true;
    state = childId;
    final prefs = await ref.read(prefsProvider.future);
    await prefs.setString(selectedChildPrefKey, childId);
  }
}

final selectedChildIdProvider =
    NotifierProvider<SelectedChildNotifier, String?>(SelectedChildNotifier.new);

final effectiveSelectedChildProvider = Provider<Link?>((ref) {
  final linksAsync = ref.watch(linksProvider);
  final links = linksAsync.hasValue ? linksAsync.value : null;
  if (links == null || links.isEmpty) return null;
  final selectedId = ref.watch(selectedChildIdProvider);
  if (selectedId != null) {
    for (final link in links) {
      if (link.childId == selectedId) return link;
    }
  }
  return links.first;
});

final deviceStatusProvider = StreamProvider.family<DeviceStatus?, String>(
  (ref, childId) {
    final repo = ref.watch(dashboardRepositoryProvider);
    if (repo == null) return Stream.value(null);
    return repo.watchDeviceStatus(childId);
  },
  retry: (_, _) => null,
);

final todayUsageProvider = FutureProvider.family<List<UsageItem>, String>(
  (ref, childId) async {
    final repo = ref.watch(dashboardRepositoryProvider);
    if (repo == null) return const [];
    final now = ref.read(clockProvider)();
    return repo.getTodayUsage(childId, now);
  },
  retry: (_, _) => null,
);

final weekTotalsProvider = FutureProvider.family<List<DailyTotal>, String>(
  (ref, childId) async {
    final repo = ref.watch(dashboardRepositoryProvider);
    if (repo == null) return const [];
    final now = ref.read(clockProvider)();
    return repo.getWeekTotals(childId, now);
  },
  retry: (_, _) => null,
);

import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../../lock/domain/exempt_apps.dart';
import 'models/installed_app.dart';

AppError mapAppsLimitsError(Object error) {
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

abstract class AppsRepository {
  Future<List<InstalledApp>> getInstalledApps(String childId);
}

class SupabaseAppsRepository implements AppsRepository {
  const SupabaseAppsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<InstalledApp>> getInstalledApps(String childId) async {
    try {
      final res = await _client
          .from('installed_apps')
          .select('child_id, package, app_name, is_system, updated_at')
          .eq('child_id', childId)
          .order('app_name', ascending: true);

      return (res as List)
          .map((e) => InstalledApp.fromMap(Map<String, dynamic>.from(e as Map)))
          .where((app) => !ExemptApps.isExempt(app.package))
          .toList();
    } catch (e) {
      throw mapAppsLimitsError(e);
    }
  }
}

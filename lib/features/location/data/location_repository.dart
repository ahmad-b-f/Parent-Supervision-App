import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../domain/location_policy.dart';
import 'models/location_point.dart';

AppError mapLocationError(Object error) {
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

abstract class LocationRepository {
  Future<List<LocationPoint>> getHistory({
    required String childId,
    required DateTime from,
    required DateTime to,
  });

  Future<void> insertPoints(List<LocationPoint> points);
}

class SupabaseLocationRepository implements LocationRepository {
  const SupabaseLocationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<LocationPoint>> getHistory({
    required String childId,
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final res = await _client
          .from('location_points')
          .select('id, child_id, lat, lng, accuracy, recorded_at')
          .eq('child_id', childId)
          .gte('recorded_at', from.toUtc().toIso8601String())
          .lte('recorded_at', to.toUtc().toIso8601String())
          .order('recorded_at', ascending: true);

      final points = (res as List)
          .map(
            (e) => LocationPoint.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      return LocationPolicy.thinPoints(points);
    } catch (e) {
      throw mapLocationError(e);
    }
  }

  @override
  Future<void> insertPoints(List<LocationPoint> points) async {
    if (points.isEmpty) return;
    try {
      await _client
          .from('location_points')
          .insert(points.map((p) => p.toInsertMap()).toList());
    } catch (e) {
      throw mapLocationError(e);
    }
  }
}

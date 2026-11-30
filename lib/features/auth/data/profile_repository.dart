import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import 'models/profile.dart';

abstract class ProfileRepository {
  Future<Profile?> getProfile(String userId);
}

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> getProfile(String userId) async {
    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (res == null) return null;
      return Profile.fromMap(res);
    } on PostgrestException catch (e) {
      throw AppError(e.message);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }
}

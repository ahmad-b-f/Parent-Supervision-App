import 'package:supabase_flutter/supabase_flutter.dart';

import 'upload_queue.dart';

class DeviceStatusRepository {
  const DeviceStatusRepository(this._client);

  final SupabaseClient _client;

  Future<void> upsertStatus(DeviceStatusPayload payload) async {
    await _client
        .from('child_devices')
        .upsert(payload.toMap(), onConflict: 'child_id');
  }
}

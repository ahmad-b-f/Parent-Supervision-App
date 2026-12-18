import 'package:supabase_flutter/supabase_flutter.dart';

class LockEventPayload {
  const LockEventPayload({
    required this.childId,
    required this.package,
    required this.appName,
    required this.minutes,
    required this.usedSeconds,
    required this.dedupeKey,
    required this.createdAtIso,
  });

  final String childId;
  final String package;
  final String appName;
  final int minutes;
  final int usedSeconds;
  final String dedupeKey;
  final String createdAtIso;

  Map<String, dynamic> toInsertMap() => {
    'child_id': childId,
    'type': 'limit_reached',
    'payload': {
      'package': package,
      'app_name': appName,
      'minutes': minutes,
      'used_seconds': usedSeconds,
    },
    'dedupe_key': dedupeKey,
    'created_at': createdAtIso,
  };

  Map<String, dynamic> toJson() => {
    'child_id': childId,
    'package': package,
    'app_name': appName,
    'minutes': minutes,
    'used_seconds': usedSeconds,
    'dedupe_key': dedupeKey,
    'created_at': createdAtIso,
  };

  factory LockEventPayload.fromJson(Map<String, dynamic> map) {
    return LockEventPayload(
      childId: map['child_id'] as String,
      package: map['package'] as String,
      appName: (map['app_name'] as String?) ?? (map['package'] as String),
      minutes: (map['minutes'] as num).toInt(),
      usedSeconds: (map['used_seconds'] as num).toInt(),
      dedupeKey: map['dedupe_key'] as String,
      createdAtIso: map['created_at'] as String,
    );
  }
}

abstract class LockEventWriter {
  Future<void> insertEvents(List<LockEventPayload> events);
}

class SupabaseLockEventRepository implements LockEventWriter {
  const SupabaseLockEventRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> insertEvents(List<LockEventPayload> events) async {
    if (events.isEmpty) return;
    await _client
        .from('events')
        .upsert(
          [for (final e in events) e.toInsertMap()],
          onConflict: 'child_id,dedupe_key',
          ignoreDuplicates: true,
        );
  }
}

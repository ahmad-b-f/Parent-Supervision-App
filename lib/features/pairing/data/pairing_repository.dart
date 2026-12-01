import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../domain/code_format.dart';
import 'models/link.dart';
import 'models/pairing_code.dart';

AppError mapPairingError(String raw) {
  final msg = raw.toLowerCase();
  if (msg.contains('invalid_code')) {
    return const AppError(Strings.pairErrorInvalid);
  }
  if (msg.contains('expired_code')) {
    return const AppError(Strings.pairErrorExpired);
  }
  if (msg.contains('used_code')) {
    return const AppError(Strings.pairErrorUsed);
  }
  if (msg.contains('already_linked')) {
    return const AppError(Strings.pairErrorAlreadyLinked);
  }
  if (msg.contains('too_many_attempts')) {
    return const AppError(Strings.pairErrorTooManyAttempts);
  }
  if (msg.contains('not_a_child')) {
    return const AppError(Strings.pairErrorNotChild);
  }
  if (msg.contains('not_a_parent')) {
    return const AppError(Strings.pairErrorNotParent);
  }
  if (msg.contains('network') ||
      msg.contains('connection') ||
      msg.contains('socket')) {
    return const AppError(Strings.offlineError);
  }
  return const AppError(Strings.genericError);
}

abstract class PairingRepository {
  Future<PairingCode> createCode();
  Future<ClaimResult> claimCode(String code);
  Future<List<Link>> getLinks();
  Stream<List<Link>> watchLinks();
}

class SupabasePairingRepository implements PairingRepository {
  const SupabasePairingRepository(this._client);

  final SupabaseClient _client;

  Map<String, dynamic> _firstRow(dynamic data) {
    if (data is List && data.isNotEmpty) {
      return Map<String, dynamic>.from(data.first as Map);
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const AppError(Strings.genericError);
  }

  @override
  Future<PairingCode> createCode() async {
    try {
      final res = await _client.rpc('create_pairing_code');
      return PairingCode.fromMap(_firstRow(res));
    } on PostgrestException catch (e) {
      throw mapPairingError(e.message);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  @override
  Future<ClaimResult> claimCode(String code) async {
    try {
      final res = await _client.rpc(
        'claim_pairing_code',
        params: {'p_code': CodeFormat.normalize(code)},
      );
      final row = _firstRow(res);
      if (row['ok'] != true) {
        throw mapPairingError((row['error_code'] as String?) ?? '');
      }
      return ClaimResult.fromMap(row);
    } on PostgrestException catch (e) {
      throw mapPairingError(e.message);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  @override
  Future<List<Link>> getLinks() async {
    try {
      final res = await _client
          .from('links')
          .select(
            'id, parent_id, child_id, created_at, '
            'parent:profiles!links_parent_id_fkey(full_name), '
            'child:profiles!links_child_id_fkey(full_name)',
          )
          .order('created_at', ascending: true);
      return (res as List)
          .map((e) => Link.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on PostgrestException catch (e) {
      throw mapPairingError(e.message);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  @override
  Stream<List<Link>> watchLinks() {
    late final StreamController<List<Link>> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> refresh() async {
      if (closed) return;
      try {
        final links = await getLinks();
        if (!closed) controller.add(links);
      } catch (e, st) {
        if (!closed) controller.addError(AppError.from(e), st);
      }
    }

    controller = StreamController<List<Link>>(
      onListen: () {
        refresh();
        channel = _client
            .channel('links_${DateTime.now().microsecondsSinceEpoch}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'links',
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
}

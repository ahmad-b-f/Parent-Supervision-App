import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/models/app_error.dart';
import '../domain/user_role.dart';

abstract class AuthRepository {
  Stream<Session?> get authStateChanges;
  Session? get currentSession;

  /// Returns true if email confirmation is required (no session returned yet).
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<Session?> get authStateChanges =>
      _client.auth.onAuthStateChange.map((event) => event.session);

  @override
  Session? get currentSession => _client.auth.currentSession;

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim(), 'role': role.value},
      );
      return res.session == null;
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on SocketException {
      throw const AppError(Strings.offlineError);
    } catch (e) {
      if (e is AppError) rethrow;
      throw const AppError(Strings.genericError);
    }
  }

  AppError _mapAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    final code = e.code?.toLowerCase() ?? '';

    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials') ||
        msg.contains('invalid credentials')) {
      return const AppError(Strings.authErrorWrongCredentials);
    }
    if (code == 'user_already_exists' ||
        msg.contains('user already registered') ||
        msg.contains('already registered')) {
      return const AppError(Strings.authErrorEmailExists);
    }
    if (code == 'weak_password' || msg.contains('password')) {
      return const AppError(Strings.authErrorWeakPassword);
    }
    if (code == 'over_request_rate_limit' ||
        msg.contains('too many requests') ||
        msg.contains('rate limit')) {
      return const AppError(Strings.authErrorTooManyAttempts);
    }
    if (msg.contains('network') || msg.contains('connection')) {
      return const AppError(Strings.offlineError);
    }
    return AppError(e.message.isNotEmpty ? e.message : Strings.genericError);
  }
}

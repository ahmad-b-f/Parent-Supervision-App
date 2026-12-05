import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/models/app_error.dart';
import '../../../../core/services/supabase_client.dart';
import '../../../monitoring/service/background_service.dart';
import '../../data/auth_repository.dart';
import '../../data/models/profile.dart';
import '../../data/profile_repository.dart';
import '../../domain/user_role.dart';

final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseAuthRepository(client);
});

final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseProfileRepository(client);
});

final authStateChangesProvider = StreamProvider<Session?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  if (authRepo == null) return const Stream.empty();
  return authRepo.authStateChanges;
});

final currentSessionProvider = Provider<Session?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.asData?.value ??
      ref.watch(authRepositoryProvider)?.currentSession;
});

final profileProvider = FutureProvider<Profile?>((ref) async {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return null;

  final profileRepo = ref.watch(profileRepositoryProvider);
  if (profileRepo == null) return null;

  return profileRepo.getProfile(session.user.id);
});

class AuthControllerState {
  const AuthControllerState({
    this.isLoading = false,
    this.error,
    this.emailConfirmationRequired = false,
  });

  final bool isLoading;
  final String? error;
  final bool emailConfirmationRequired;

  AuthControllerState copyWith({
    bool? isLoading,
    String? error,
    bool? emailConfirmationRequired,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      emailConfirmationRequired:
          emailConfirmationRequired ?? this.emailConfirmationRequired,
    );
  }
}

class AuthController extends Notifier<AuthControllerState> {
  @override
  AuthControllerState build() {
    return const AuthControllerState();
  }

  Future<void> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(authRepositoryProvider);
      if (repo == null) throw const AppError('App not configured');
      await repo.signIn(email: email, password: password);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      final err = AppError.from(e);
      state = state.copyWith(isLoading: false, error: err.message);
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(authRepositoryProvider);
      if (repo == null) throw const AppError('App not configured');
      final confirmRequired = await repo.signUp(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
      );
      state = state.copyWith(
        isLoading: false,
        emailConfirmationRequired: confirmRequired,
      );
    } catch (e) {
      final err = AppError.from(e);
      state = state.copyWith(isLoading: false, error: err.message);
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await ref.read(backgroundServiceControllerProvider).stop();
      final repo = ref.read(authRepositoryProvider);
      if (repo != null) {
        await repo.signOut();
      }
      state = const AuthControllerState();
    } catch (e) {
      final err = AppError.from(e);
      state = state.copyWith(isLoading: false, error: err.message);
    }
  }

  void resetEmailConfirmation() {
    state = state.copyWith(emailConfirmationRequired: false, error: null);
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthControllerState>(AuthController.new);

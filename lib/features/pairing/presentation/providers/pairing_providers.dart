import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/app_error.dart';
import '../../../../core/services/supabase_client.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/link.dart';
import '../../data/models/pairing_code.dart';
import '../../data/pairing_repository.dart';

final pairingRepositoryProvider = Provider<PairingRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabasePairingRepository(client);
});

final linksProvider = StreamProvider<List<Link>>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return Stream.value(const []);

  final repo = ref.watch(pairingRepositoryProvider);
  if (repo == null) return Stream.value(const []);

  return repo.watchLinks();
});

class CreateCodeState {
  const CreateCodeState({this.isLoading = false, this.code, this.error});

  final bool isLoading;
  final PairingCode? code;
  final String? error;
}

class CreateCodeController extends Notifier<CreateCodeState> {
  @override
  CreateCodeState build() => const CreateCodeState();

  Future<void> generate() async {
    state = CreateCodeState(isLoading: true, code: state.code);
    try {
      final repo = ref.read(pairingRepositoryProvider);
      if (repo == null) throw const AppError('App not configured');
      final code = await repo.createCode();
      state = CreateCodeState(code: code);
    } catch (e) {
      state = CreateCodeState(error: AppError.from(e).message);
    }
  }

  void reset() {
    state = const CreateCodeState();
  }
}

final createCodeControllerProvider =
    NotifierProvider<CreateCodeController, CreateCodeState>(
      CreateCodeController.new,
    );

class ClaimCodeState {
  const ClaimCodeState({this.isLoading = false, this.error});

  final bool isLoading;
  final String? error;
}

class ClaimCodeController extends Notifier<ClaimCodeState> {
  @override
  ClaimCodeState build() => const ClaimCodeState();

  Future<ClaimResult?> claim(String code) async {
    state = const ClaimCodeState(isLoading: true);
    try {
      final repo = ref.read(pairingRepositoryProvider);
      if (repo == null) throw const AppError('App not configured');
      final result = await repo.claimCode(code);
      state = const ClaimCodeState();
      return result;
    } catch (e) {
      state = ClaimCodeState(error: AppError.from(e).message);
      return null;
    }
  }

  void clearError() {
    if (state.error != null) {
      state = const ClaimCodeState();
    }
  }

  void reset() {
    state = const ClaimCodeState();
  }
}

final claimCodeControllerProvider =
    NotifierProvider<ClaimCodeController, ClaimCodeState>(
      ClaimCodeController.new,
    );

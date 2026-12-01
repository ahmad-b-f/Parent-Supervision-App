import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/shield_logo.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/code_format.dart';
import '../providers/pairing_providers.dart';

class _CodeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = CodeFormat.filterInput(newValue.text);
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

class ChildEnterCodeScreen extends ConsumerStatefulWidget {
  const ChildEnterCodeScreen({super.key});

  @override
  ConsumerState<ChildEnterCodeScreen> createState() =>
      _ChildEnterCodeScreenState();
}

class _ChildEnterCodeScreenState extends ConsumerState<ChildEnterCodeScreen> {
  final _controller = TextEditingController();
  String? _codeError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(claimCodeControllerProvider.notifier).clearError();
    final code = CodeFormat.normalize(_controller.text);
    if (!CodeFormat.isValid(code)) {
      setState(() => _codeError = Strings.pairCodeInvalidInput);
      return;
    }

    setState(() => _codeError = null);
    final result = await ref
        .read(claimCodeControllerProvider.notifier)
        .claim(code);
    if (result != null && mounted) {
      context.go(Routes.linkedPath(result.parentName));
      ref.invalidate(linksProvider);
    }
  }

  Future<void> _openScanner() async {
    final scanned = await context.push<String>(Routes.childScan);
    if (scanned != null && mounted) {
      final filtered = CodeFormat.filterInput(scanned);
      _controller.value = TextEditingValue(
        text: filtered,
        selection: TextSelection.collapsed(offset: filtered.length),
      );
      await _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(claimCodeControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: ShieldLogo(size: AppSize.logoAuth)),
                    const SizedBox(height: AppSpace.s18),
                    const Text(
                      Strings.pairChildTitle,
                      textAlign: TextAlign.center,
                      style: AppText.title,
                    ),
                    const SizedBox(height: AppSpace.s8),
                    Text(
                      Strings.pairChildSubtitle,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: AppSpace.s24),
                    AppField(
                      label: Strings.pairCodeLabel,
                      hint: Strings.pairCodeHint,
                      controller: _controller,
                      errorText: _codeError,
                      maxLength: CodeFormat.length,
                      textCapitalization: TextCapitalization.characters,
                      textAlign: TextAlign.center,
                      textStyle: AppText.pairingCode,
                      inputFormatters: [_CodeInputFormatter()],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      onChanged: (_) {
                        if (_codeError != null) {
                          setState(() => _codeError = null);
                        }
                        ref
                            .read(claimCodeControllerProvider.notifier)
                            .clearError();
                      },
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: AppSpace.s12),
                      Text(
                        state.error!,
                        textAlign: TextAlign.center,
                        style: AppText.caption.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.s18),
                    PrimaryButton(
                      label: Strings.pairLinkButton,
                      loading: state.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpace.s12),
                    SecondaryButton(
                      label: Strings.pairScanQrButton,
                      onPressed: state.isLoading ? null : _openScanner,
                    ),
                    const SizedBox(height: AppSpace.s16),
                    Center(
                      child: TextButton(
                        onPressed: state.isLoading
                            ? null
                            : () => ref
                                  .read(authControllerProvider.notifier)
                                  .signOut(),
                        child: const Text(Strings.signOut),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

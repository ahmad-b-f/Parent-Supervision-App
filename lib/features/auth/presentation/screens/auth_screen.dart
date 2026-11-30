import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/role_card.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/shield_logo.dart';
import '../../domain/user_role.dart';
import '../providers/auth_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  int _tabIndex = 0; // 0: Sign up, 1: Log in

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _fullNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  UserRole? _selectedRole;
  bool _obscurePassword = true;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _roleError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (_tabIndex == index) return;
    setState(() {
      _tabIndex = index;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _roleError = null;
    });
    ref.read(authControllerProvider.notifier).clearError();
  }

  void _submit() {
    ref.read(authControllerProvider.notifier).clearError();

    final emailErr = Validators.email(_emailController.text);
    final passwordErr = Validators.password(_passwordController.text);

    if (_tabIndex == 1) {
      // Log in
      setState(() {
        _emailError = emailErr;
        _passwordError = passwordErr;
      });

      if (emailErr == null && passwordErr == null) {
        ref
            .read(authControllerProvider.notifier)
            .signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );
      }
    } else {
      // Sign up
      final nameErr = Validators.fullName(_fullNameController.text);
      final roleErr = Validators.role(_selectedRole);

      setState(() {
        _nameError = nameErr;
        _emailError = emailErr;
        _passwordError = passwordErr;
        _roleError = roleErr;
      });

      if (nameErr == null &&
          emailErr == null &&
          passwordErr == null &&
          roleErr == null) {
        ref
            .read(authControllerProvider.notifier)
            .signUp(
              email: _emailController.text,
              password: _passwordController.text,
              fullName: _fullNameController.text,
              role: _selectedRole!,
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ContentWidth(
              child: authState.emailConfirmationRequired
                  ? _buildCheckEmailView()
                  : _buildFormView(authState),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckEmailView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ShieldLogo(size: AppSize.logoAuth),
        const SizedBox(height: AppSpace.s24),
        const Text(
          Strings.checkEmailTitle,
          textAlign: TextAlign.center,
          style: AppText.title,
        ),
        const SizedBox(height: AppSpace.s8),
        const Text(
          Strings.checkEmailBody,
          textAlign: TextAlign.center,
          style: AppText.body,
        ),
        const SizedBox(height: AppSpace.s24),
        PrimaryButton(
          label: Strings.btnBackToLogin,
          onPressed: () {
            ref.read(authControllerProvider.notifier).resetEmailConfirmation();
            setState(() {
              _tabIndex = 1;
              _passwordController.clear();
            });
          },
        ),
      ],
    );
  }

  Widget _buildFormView(AuthControllerState authState) {
    final isSignUp = _tabIndex == 0;

    return AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: ShieldLogo(size: AppSize.logoAuth)),
          const SizedBox(height: AppSpace.s16),
          const Text(
            Strings.appName,
            textAlign: TextAlign.center,
            style: AppText.title,
          ),
          const SizedBox(height: AppSpace.s4),
          Text(
            Strings.appTagline,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpace.s22),
          SegmentedTabs(
            labels: const [Strings.tabSignUp, Strings.tabLogIn],
            index: _tabIndex,
            onChanged: _onTabChanged,
          ),
          const SizedBox(height: AppSpace.s18),
          if (isSignUp) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RoleCard(
                    icon: Icons.family_restroom_outlined,
                    title: Strings.roleParent,
                    description: Strings.roleParentDesc,
                    selected: _selectedRole == UserRole.parent,
                    onTap: () {
                      setState(() {
                        _selectedRole = UserRole.parent;
                        _roleError = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: RoleCard(
                    icon: Icons.child_care_outlined,
                    title: Strings.roleChild,
                    description: Strings.roleChildDesc,
                    selected: _selectedRole == UserRole.child,
                    onTap: () {
                      setState(() {
                        _selectedRole = UserRole.child;
                        _roleError = null;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (_roleError != null) ...[
              const SizedBox(height: AppSpace.s4),
              Text(
                _roleError!,
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpace.s14),
            AppField(
              label: Strings.labelFullName,
              hint: Strings.hintFullName,
              controller: _fullNameController,
              focusNode: _fullNameFocus,
              errorText: _nameError,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              onSubmitted: (_) => _emailFocus.requestFocus(),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: AppSpace.s14),
          ],
          AppField(
            label: Strings.labelEmail,
            hint: Strings.hintEmail,
            controller: _emailController,
            focusNode: _emailFocus,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
          const SizedBox(height: AppSpace.s14),
          AppField(
            label: Strings.labelPassword,
            hint: Strings.hintPassword,
            controller: _passwordController,
            focusNode: _passwordFocus,
            errorText: _passwordError,
            obscure: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: isSignUp
                ? const [AutofillHints.newPassword]
                : const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.muted,
                size: AppSize.iconNav,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          if (authState.error != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(
              authState.error!,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpace.s18),
          PrimaryButton(
            label: isSignUp ? Strings.btnSignUp : Strings.btnLogIn,
            loading: authState.isLoading,
            onPressed: _submit,
          ),
          if (kDebugMode) ...[
            const SizedBox(height: AppSpace.s12),
            Center(
              child: TextButton(
                onPressed: () => context.push(Routes.devTheme),
                child: const Text(Strings.devPreviewButton),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

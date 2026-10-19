import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
import '../widgets/auth_validators.dart';

/// Sign in with email + password.
///
/// Reached from the onboarding "Log in" link. Alternatives on the same
/// screen: "Forgot password?", a one-time email code (for accounts that never
/// set a password), creating an account, and continuing as a guest — browsing
/// never requires an account.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;
  String? _errorCode;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
      _errorCode = null;
    });

    final res = await ref
        .read(authProvider.notifier)
        .loginWithPassword(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
    if (!mounted) return;

    await res.fold(
      (f) async => setState(() {
        _submitting = false;
        _error = f.message;
        _errorCode = f.code;
      }),
      (result) async {
        await finishSignIn(context, ref, result);
        if (mounted) setState(() => _submitting = false);
      },
    );
  }

  /// Carries whatever email was typed into the next screen, so the customer
  /// doesn't type it twice.
  String get _typedEmail => _emailCtrl.text.trim();

  void _openForgotPassword() {
    context.push(AppRoutes.forgotPassword, extra: _typedEmail);
  }

  void _openCodeLogin() {
    context.push(AppRoutes.loginWithCode, extra: _typedEmail);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    const Center(
                      child: CarnetWordmark(size: 32, color: AppColors.primary),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text('Welcome back', style: AppTextStyles.titleLg),
                    const SizedBox(height: 6),
                    Text(
                      'Log in with your email and password.',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      key: const Key('login_emailField'),
                      label: 'Email address',
                      hint: 'you@example.com',
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: AuthValidators.email,
                      prefix: const Icon(Icons.mail_outline_rounded, size: 20),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PasswordField(
                      key: const Key('login_passwordField'),
                      controller: _passwordCtrl,
                      validator: AuthValidators.password,
                      textInputAction: TextInputAction.done,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const Key('login_forgotPasswordBtn'),
                        onPressed: _openForgotPassword,
                        child: Text(
                          'Forgot password?',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      AuthErrorBanner(message: _error!),
                      // Each of these failures has a concrete next step, so
                      // offer it right under the message.
                      if (_errorCode == 'ACCOUNT_NOT_FOUND')
                        _InlineAction(
                          label: 'Create an account',
                          onTap: () => context.push(AppRoutes.signup),
                        ),
                      if (_errorCode == 'PASSWORD_NOT_SET') ...[
                        _InlineAction(
                          label: 'Sign in with an email code',
                          onTap: _openCodeLogin,
                        ),
                        _InlineAction(
                          label: 'Set a password',
                          onTap: _openForgotPassword,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      key: const Key('login_submitBtn'),
                      label: 'Log in',
                      isLoading: _submitting,
                      onTap: _submitting ? null : _submit,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const AuthOrDivider(),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      key: const Key('login_withCodeBtn'),
                      label: 'Sign in with email code',
                      variant: AppButtonVariant.secondary,
                      leadingIcon: const Icon(
                        Icons.mark_email_read_outlined,
                        size: 18,
                      ),
                      onTap: _submitting ? null : _openCodeLogin,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'New to Carnet?',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton(
                          key: const Key('login_goToSignupBtn'),
                          onPressed: () => context.push(AppRoutes.signup),
                          child: Text(
                            'Create an account',
                            style: AppTextStyles.labelMd.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Center(
                      child: TextButton(
                        key: const Key('login_continueAsGuestBtn'),
                        onPressed: () => context.go(AppRoutes.home),
                        child: Text(
                          'Continue as guest',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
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

class _InlineAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _InlineAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(
          Icons.arrow_forward_rounded,
          size: 16,
          color: AppColors.accent,
        ),
        label: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

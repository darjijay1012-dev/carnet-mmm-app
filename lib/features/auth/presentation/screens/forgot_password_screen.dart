import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
import '../widgets/auth_validators.dart';

/// "Forgot password" step 1: ask for the email and mail a reset code.
///
/// Also how an account created before passwords existed sets its first one.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  /// Pre-fills the address typed on the login screen.
  final String? initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailCtrl = TextEditingController(text: widget.initialEmail);
  bool _sending = false;
  String? _error;
  String? _errorCode;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _error = null;
      _errorCode = null;
    });

    final res = await ref
        .read(authProvider.notifier)
        .requestPasswordReset(email: _emailCtrl.text);
    if (!mounted) return;
    setState(() => _sending = false);

    res.fold(
      (f) => setState(() {
        _error = f.message;
        _errorCode = f.code;
      }),
      (_) => context.push(AppRoutes.resetPassword),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(fallback: AppRoutes.login),
        ),
        title: Text('Forgot password', style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    color: AppColors.accent,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Reset your password', style: AppTextStyles.titleMd),
                const SizedBox(height: 6),
                Text(
                  'Enter the email on your account. We\'ll send a 6-digit code '
                  'so you can choose a new password.',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  key: const Key('forgot_emailField'),
                  label: 'Email address',
                  hint: 'you@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: AuthValidators.email,
                  prefix: const Icon(Icons.mail_outline_rounded, size: 20),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AuthErrorBanner(message: _error!),
                  if (_errorCode == 'ACCOUNT_NOT_FOUND')
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            context.pushReplacement(AppRoutes.signup),
                        child: Text(
                          'Create an account instead',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  key: const Key('forgot_sendCodeBtn'),
                  label: 'Send reset code',
                  isLoading: _sending,
                  onTap: _sending ? null : _send,
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: TextButton(
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.login),
                    child: Text(
                      'Back to log in',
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
    );
  }
}

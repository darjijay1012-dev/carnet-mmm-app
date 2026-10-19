import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
import '../widgets/auth_validators.dart';
import '../widgets/otp_input_row.dart';

/// "Forgot password" step 2: the emailed code plus the new password.
///
/// On success the backend stores the password, signs every other device out,
/// and opens a session here — the customer lands on home already signed in.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _code = '';
  bool _saving = false;
  bool _resending = false;
  String? _error;

  Timer? _ticker;
  int _resendIn = 0;

  @override
  void initState() {
    super.initState();
    _startCooldown(ref.read(authProvider).resendAfter);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _ticker?.cancel();
    setState(() => _resendIn = seconds);
    if (seconds <= 0) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendIn -= 1);
      if (_resendIn <= 0) t.cancel();
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_code.length < 6) {
      setState(() => _error = 'Enter the 6-digit code from your email.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final res = await ref
        .read(authProvider.notifier)
        .resetPassword(otp: _code, newPassword: _passwordCtrl.text);
    if (!mounted) return;

    await res.fold(
      (f) async => setState(() {
        _saving = false;
        _error = f.message;
      }),
      (result) async {
        await finishSignIn(
          context,
          ref,
          result,
          message: 'Password updated. You\'re signed in.',
        );
        if (mounted) setState(() => _saving = false);
      },
    );
  }

  Future<void> _resend() async {
    if (_resendIn > 0 || _resending) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    final res = await ref.read(authProvider.notifier).resendOtp();
    if (!mounted) return;
    setState(() => _resending = false);
    res.fold(
      (f) {
        setState(() => _error = f.message);
        _startCooldown(ref.read(authProvider).resendAfter);
      },
      (s) {
        _startCooldown(s.resendAfter);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new code is on its way.')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final masked = auth.maskedEmail ?? auth.email ?? 'your email';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(fallback: AppRoutes.forgotPassword),
        ),
        title: Text('New password', style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Check your inbox', style: AppTextStyles.titleMd),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Enter the 6-digit code sent to '),
                      TextSpan(
                        text: masked,
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ', then choose a new password.'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                OtpInputRow(
                  onChanged: (v) => setState(() {
                    _code = v;
                    _error = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: _resendIn > 0
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Resend code in ${_resendIn}s',
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                        )
                      : TextButton(
                          key: const Key('reset_resendCodeBtn'),
                          onPressed: _resending ? null : _resend,
                          child: Text(
                            _resending ? 'Sending…' : 'Resend code',
                            style: AppTextStyles.labelMd.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  key: const Key('reset_passwordField'),
                  controller: _passwordCtrl,
                  label: 'New password',
                  hint: 'At least 8 characters',
                  validator: AuthValidators.newPassword,
                ),
                const SizedBox(height: 6),
                Text(
                  'Use 8 or more characters with at least one letter and one number.',
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PasswordField(
                  key: const Key('reset_confirmPasswordField'),
                  controller: _confirmCtrl,
                  label: 'Confirm new password',
                  hint: 'Re-enter your new password',
                  validator: AuthValidators.confirmPassword(_passwordCtrl),
                  textInputAction: TextInputAction.done,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AuthErrorBanner(message: _error!),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  key: const Key('reset_saveBtn'),
                  label: 'Update password',
                  isLoading: _saving,
                  onTap: _saving ? null : _save,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'For your security, you\'ll be signed out on all other devices.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textTertiary,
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

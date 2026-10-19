import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
import '../widgets/auth_validators.dart';

/// Create an account: name, email, mobile number and password.
///
/// The email is verified with a one-time code before the account exists; the
/// password is held server-side (hashed) until then and set on the account the
/// moment the code checks out. The mobile number is still collected — orders
/// need a number the courier can call — but it is a profile field, not a
/// credential. Everything is captured here so a verified code creates a
/// complete account without a follow-up profile-setup step.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _error = null;
    });

    final res = await ref
        .read(authProvider.notifier)
        .requestOtp(
          email: _emailCtrl.text,
          purpose: AuthPurpose.signup,
          name: _nameCtrl.text.trim(),
          phone: AuthValidators.toE164(_phoneCtrl.text),
          password: _passwordCtrl.text,
        );
    if (!mounted) return;
    setState(() => _sending = false);

    res.fold((f) {
      // Both conflicts are actionable, so name the field rather than showing
      // a generic failure the customer can't do anything about.
      if (f.code == 'EMAIL_IN_USE') {
        setState(
          () => _error = 'This email already has an account. Sign in instead.',
        );
        return;
      }
      if (f.code == 'PHONE_IN_USE') {
        setState(
          () => _error =
              'This mobile number is already linked to another account.',
        );
        return;
      }
      setState(() => _error = f.message);
    }, (_) => context.push(AppRoutes.verifyEmail));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Create account', style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'We\'ll email you a code to verify your address before your account is created.',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  key: const Key('auth_nameField'),
                  label: 'Full name',
                  hint: 'Your name',
                  controller: _nameCtrl,
                  keyboardType: TextInputType.name,
                  validator: AuthValidators.name,
                  prefix: const Icon(Icons.person_outline_rounded, size: 20),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  key: const Key('auth_signupEmailField'),
                  label: 'Email address',
                  hint: 'you@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: AuthValidators.email,
                  prefix: const Icon(Icons.mail_outline_rounded, size: 20),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  key: const Key('auth_signupPhoneField'),
                  label: 'Mobile number',
                  hint: '9876543210',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: AuthValidators.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  prefix: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 14,
                    ),
                    child: Text(
                      '+91',
                      style: AppTextStyles.bodyLg.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Used for delivery updates. We verify your email, not your number.',
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PasswordField(
                  key: const Key('auth_signupPasswordField'),
                  controller: _passwordCtrl,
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
                  key: const Key('auth_signupConfirmPasswordField'),
                  controller: _confirmCtrl,
                  label: 'Confirm password',
                  hint: 'Re-enter your password',
                  validator: AuthValidators.confirmPassword(_passwordCtrl),
                  textInputAction: TextInputAction.done,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AuthErrorBanner(message: _error!),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  key: const Key('auth_signupSendCodeBtn'),
                  label: 'Send verification code',
                  isLoading: _sending,
                  onTap: _sending ? null : _continue,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      key: const Key('auth_signupGoToLoginBtn'),
                      // Signup is usually opened from the login screen, so go
                      // back to it rather than stacking a second copy (Back
                      // would then bounce between the two forms).
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.login),
                      child: Text(
                        'Log in',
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
    );
  }
}

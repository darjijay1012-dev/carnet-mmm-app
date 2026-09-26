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
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_validators.dart';

/// Sign-in: email address only.
///
/// There is no password field and no phone field. The customer receives a code
/// at this address and enters it on the next screen.
class EmailEntryScreen extends ConsumerStatefulWidget {
  const EmailEntryScreen({super.key});

  @override
  ConsumerState<EmailEntryScreen> createState() => _EmailEntryScreenState();
}

class _EmailEntryScreenState extends ConsumerState<EmailEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _error = null;
    });

    final res = await ref.read(authProvider.notifier).requestOtp(
          email: _emailCtrl.text,
          purpose: AuthPurpose.login,
        );
    if (!mounted) return;
    setState(() => _sending = false);

    res.fold(
      (f) {
        // The backend distinguishes "no account here" from a generic failure so
        // the customer is pointed at signup instead of retyping a correct address.
        if (f.code == 'ACCOUNT_NOT_FOUND') {
          setState(() => _error =
              'No account found for this email. Create one to continue.');
          return;
        }
        setState(() => _error = f.message);
      },
      (_) => context.push(AppRoutes.verifyEmail),
    );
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.xxl),
                  const Center(
                    child: CarnetWordmark(size: 32, color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text('Welcome back', style: AppTextStyles.titleLg),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your email and we\'ll send you a sign-in code.',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    key: const Key('auth_emailField'),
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
                    _ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    key: const Key('auth_sendCodeBtn'),
                    label: 'Send code',
                    isLoading: _sending,
                    onTap: _sending ? null : _continue,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('New here?',
                          style: AppTextStyles.bodyMd
                              .copyWith(color: AppColors.textSecondary)),
                      TextButton(
                        key: const Key('auth_goToSignupBtn'),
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
                  const SizedBox(height: AppSpacing.sm),
                  // Browsing never requires an account — the way back out has to
                  // be visible, or this screen reads as a wall.
                  Center(
                    child: TextButton(
                      key: const Key('auth_continueAsGuestBtn'),
                      onPressed: () => context.go(AppRoutes.home),
                      child: Text(
                        'Continue as guest',
                        style: AppTextStyles.labelMd
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        message,
        style: AppTextStyles.bodySm
            .copyWith(color: AppColors.error, fontSize: 12.5),
      ),
    );
  }
}

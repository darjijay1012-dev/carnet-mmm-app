import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
import '../widgets/auth_validators.dart';

/// Sign in with a one-time email code — the only way to sign in.
///
/// The customer receives a code at this address and enters it on the next
/// screen. There is no password login.
class EmailEntryScreen extends ConsumerStatefulWidget {
  /// Pre-fills the address (e.g. from a deep link or the auth sheet).
  final String? initialEmail;
  const EmailEntryScreen({super.key, this.initialEmail});

  @override
  ConsumerState<EmailEntryScreen> createState() => _EmailEntryScreenState();
}

class _EmailEntryScreenState extends ConsumerState<EmailEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailCtrl = TextEditingController(text: widget.initialEmail);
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

    final res = await ref
        .read(authProvider.notifier)
        .requestOtp(email: _emailCtrl.text, purpose: AuthPurpose.login);
    if (!mounted) return;
    setState(() => _sending = false);

    res.fold((f) {
      // The backend distinguishes "no account here" from a generic failure so
      // the customer is pointed at signup instead of retyping a correct address.
      if (f.code == 'ACCOUNT_NOT_FOUND') {
        setState(
          () => _error =
              'No account found for this email. Create one to continue.',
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
      appBar: HhAppBar(
        backFallback: AppRoutes.home,
        actions: [
          // Browsing never requires an account — the way back out has to
          // be visible, or this screen reads as a wall.
          TextButton(
            key: const Key('auth_continueAsGuestBtn'),
            onPressed: () => context.go(AppRoutes.home),
            style: authLinkStyle(color: AppColors.textSecondary),
            child: const Text('Continue as guest'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: AuthFormLayout(
          content: [
            const AuthHeader(
              title: 'Sign in with a code',
              subtitle: "Enter your email and we'll send you a sign-in code.",
            ),
            const SizedBox(height: AppSpacing.xxxl),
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
            const SizedBox(height: AppSpacing.md),
            const AuthTrustLine(
              icon: Icons.lock_outline_rounded,
              text: 'No password needed — just a 6-digit code.',
            ),
            AuthErrorSlot(message: _error),
          ],
          action: AppButton(
            key: const Key('auth_sendCodeBtn'),
            label: 'Send code',
            isLoading: _sending,
            onTap: _sending ? null : _continue,
          ),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('New here?', style: AppTextStyles.bodyMd),
              TextButton(
                key: const Key('auth_goToSignupBtn'),
                onPressed: () => context.push(AppRoutes.signup),
                style: authLinkStyle(),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

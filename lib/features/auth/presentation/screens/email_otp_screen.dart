import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/otp_input_row.dart';

/// Enter the 6-digit code that was emailed.
///
/// Serves both signup and sign-in — the copy differs, the mechanics don't.
class EmailOtpScreen extends ConsumerStatefulWidget {
  const EmailOtpScreen({super.key});

  @override
  ConsumerState<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends ConsumerState<EmailOtpScreen> {
  String _code = '';
  bool _verifying = false;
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

  Future<void> _verify() async {
    if (_code.length < 6 || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });

    final res = await ref.read(authProvider.notifier).verifyOtp(otp: _code);
    if (!mounted) return;
    setState(() => _verifying = false);

    res.fold(
      (f) {
        // A lockout carries the time it lifts; showing it beats "try again later".
        setState(() => _error = f.message);
      },
      (result) async {
        // Fold the on-device guest cart into the server cart before leaving the
        // auth flow, so items added while browsing anonymously survive sign-in.
        await ref.read(cartProvider.notifier).mergeFromGuest();
        if (!mounted) return;
        context.go(AppRoutes.home);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.isNewUser
                  ? 'Welcome to Carnet MMM!'
                  : 'Signed in as ${result.user.email}',
            ),
          ),
        );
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
        // The server is authoritative on the cooldown — honour its retryAfter
        // rather than restarting the local timer from our own guess.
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
    final isSignup = auth.purpose == AuthPurpose.signup;
    final masked = auth.maskedEmail ?? auth.email ?? 'your email';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text(isSignup ? 'Verify email' : 'Enter code',
            style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text(
                isSignup
                    ? 'Check your inbox'
                    : 'We sent you a code',
                style: AppTextStyles.titleMd,
              ),
              const SizedBox(height: 6),
              RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.textSecondary),
                  children: [
                    const TextSpan(text: 'Enter the 6-digit code sent to '),
                    TextSpan(
                      text: masked,
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              OtpInputRow(
                onChanged: (v) => setState(() {
                  _code = v;
                  _error = null;
                }),
                onCompleted: _verify,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  decoration: BoxDecoration(
                    color: AppColors.errorSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    _error!,
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.error, fontSize: 12.5),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                key: const Key('auth_verifyCodeBtn'),
                label: 'Verify',
                isLoading: _verifying,
                onTap: (_code.length == 6 && !_verifying) ? _verify : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: _resendIn > 0
                    ? Text(
                        'Resend code in ${_resendIn}s',
                        style: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.textTertiary),
                      )
                    : TextButton(
                        key: const Key('auth_resendCodeBtn'),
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
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () => context.pop(),
                  child: Text(
                    isSignup ? 'Use a different email' : 'Wrong email?',
                    style: AppTextStyles.labelMd
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

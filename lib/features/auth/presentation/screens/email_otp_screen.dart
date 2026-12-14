import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';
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

  /// The last verify attempt was rejected — the boxes show it until the
  /// customer edits the code. (Presentation only: a resend failure also sets
  /// [_error] but says nothing about the digits.)
  bool _codeRejected = false;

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
      _codeRejected = false;
    });

    final res = await ref.read(authProvider.notifier).verifyOtp(otp: _code);
    if (!mounted) return;
    setState(() => _verifying = false);

    res.fold((f) {
      // A lockout carries the time it lifts; showing it beats "try again later".
      setState(() {
        _error = f.message;
        _codeRejected = true;
      });
    }, (result) => finishSignIn(context, ref, result));
  }

  Future<void> _resend() async {
    if (_resendIn > 0 || _resending) return;
    setState(() {
      _resending = true;
      _error = null;
      _codeRejected = false;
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
      appBar: const HhAppBar(),
      body: AuthFormLayout(
        content: [
          AuthHeader(
            title: isSignup ? 'Check your inbox' : 'We sent you a code',
            subtitleSpan: TextSpan(
              children: [
                const TextSpan(text: 'Enter the 6-digit code sent to '),
                TextSpan(
                  text: masked,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          OtpInputRow(
            hasError: _codeRejected,
            onChanged: (v) => setState(() {
              _code = v;
              _error = null;
              _codeRejected = false;
            }),
            onCompleted: _verify,
            footer: OtpResendLink(
              buttonKey: const Key('auth_resendCodeBtn'),
              secondsLeft: _resendIn,
              busy: _resending,
              onResend: _resend,
            ),
          ),
          AuthErrorSlot(message: _error, padding: const EdgeInsets.only(top: AppSpacing.md)),
        ],
        action: AppButton(
          key: const Key('auth_verifyCodeBtn'),
          label: 'Verify',
          isLoading: _verifying,
          onTap: (_code.length == 6 && !_verifying) ? _verify : null,
        ),
        footer: Center(
          child: TextButton(
            onPressed: () => context.pop(),
            style: authLinkStyle(color: AppColors.textSecondary),
            child: Text(isSignup ? 'Use a different email' : 'Wrong email?'),
          ),
        ),
      ),
    );
  }
}

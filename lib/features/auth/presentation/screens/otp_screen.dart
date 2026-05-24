import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/otp_input_row.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 47;
  String _code = '';
  bool _isVerifying = false;
  String? _error;
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _verify() async {
    if (_code.length != _otpLength || _isVerifying) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    final res = await ref.read(authProvider.notifier).verifyOtp(otp: _code);
    if (!mounted) return;
    setState(() => _isVerifying = false);
    res.fold(
      (failure) => setState(() => _error = failure.message),
      (user) => context.go(
        user.isProfileComplete ? AppRoutes.home : AppRoutes.profileSetup,
      ),
    );
  }

  Future<void> _resend() async {
    final phone = ref.read(authProvider).phone;
    if (phone == null) return;
    setState(() => _error = null);
    final res = await ref.read(authProvider.notifier).sendOtp(phone: phone);
    if (!mounted) return;
    res.fold(
      (failure) => setState(() => _error = failure.message),
      (_) => _startTimer(),
    );
  }

  String get _timerText {
    final m = (_secondsLeft ~/ 60).toString();
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(authProvider).phone ?? '';
    final pad = Responsive.horizontalPadding(context) + 8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.lg),
                      child: HhBackButton(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Verify Your Number',
                    style: AppTextStyles.displayLg.copyWith(letterSpacing: -0.4),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        'OTP sent to $phone',
                        style:
                            AppTextStyles.bodyMd.copyWith(fontSize: 14),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.edit_rounded,
                        size: 14,
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  OtpInputRow(
                    key: const Key('otp_input_row'),
                    length: _otpLength,
                    onChanged: (v) => setState(() {
                      _code = v;
                      _error = null;
                    }),
                    onCompleted: _verify,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _error!,
                      style: AppTextStyles.bodySm
                          .copyWith(fontSize: 12, color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  Center(
                    child: _secondsLeft == 0
                        ? TextButton(
                            key: const Key('otp_resend_btn'),
                            onPressed: _resend,
                            child: Text(
                              'Resend OTP',
                              style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : Text.rich(
                            TextSpan(
                              text: 'Resend OTP in ',
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 13,
                                color: AppColors.textTertiary,
                              ),
                              children: [
                                TextSpan(
                                  text: '0:$_timerText'.split(':').last == '00'
                                      ? '0:00'
                                      : '0:${(_secondsLeft).toString().padLeft(2, '0')}',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xxl + 8),
                  AppButton(
                    key: const Key('otp_verify_btn'),
                    label: 'Verify OTP',
                    onTap: _code.length == _otpLength && !_isVerifying
                        ? _verify
                        : null,
                    isLoading: _isVerifying,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border:
                          Border.all(color: AppColors.divider, width: 1),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Expanded(
                          child: Text(
                            'Your number is encrypted and never shared.',
                            style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

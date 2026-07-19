import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import 'otp_input_row.dart';

/// Bottom-sheet auth entry point used everywhere the app needs to escalate a
/// guest into an authenticated user (Rule 4 of the guest-first spec). Hosts
/// the phone-entry and OTP screens inline so the user feels like they unlocked
/// the action they were trying to take, not like they got redirected.
///
/// On successful verify-otp the sheet:
///   1. merges the guest's Hive cart into the server cart (best-effort), then
///   2. dismisses with `true` so the caller can resume the original intent.
class AuthInterceptSheet extends ConsumerStatefulWidget {
  /// Optional one-liner shown above the phone field (e.g. "Sign in to checkout").
  final String? heading;

  const AuthInterceptSheet({super.key, this.heading});

  /// Convenience launcher. Returns `true` if the user authenticated.
  static Future<bool> show(BuildContext context, {String? heading}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isDismissible: true,
      enableDrag: true,
      builder: (_) => AuthInterceptSheet(heading: heading),
    );
    return result == true;
  }

  @override
  ConsumerState<AuthInterceptSheet> createState() => _AuthInterceptSheetState();
}

enum _Step { phone, otp, success }

class _AuthInterceptSheetState extends ConsumerState<AuthInterceptSheet> {
  _Step _step = _Step.phone;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppRadius.sheet),
            topRight: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: AppSpacing.sm),
                _DragHandle(),
                const SizedBox(height: AppSpacing.md),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    // Default layout stacks children centred, which clips the
                    // shorter step against the taller one mid-transition.
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: SizedBox(
                      key: ValueKey(_step),
                      width: double.infinity,
                      child: switch (_step) {
                        _Step.phone => _PhoneStep(
                            heading: widget.heading,
                            onSent: () => setState(() => _step = _Step.otp),
                          ),
                        _Step.otp => _OtpStep(
                            onBack: () => setState(() => _step = _Step.phone),
                            onVerified: _onVerified,
                          ),
                        _Step.success => const _SuccessStep(),
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onVerified() async {
    if (!mounted) return;
    setState(() => _step = _Step.success);
    // Best-effort: merge any guest-cart items into the server cart. Errors
    // here don't block the user — the cart screen will recover on next load.
    await ref.read(cartProvider.notifier).mergeFromGuest();
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.25),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _PhoneStep extends ConsumerStatefulWidget {
  final VoidCallback onSent;

  /// Contextual title (e.g. "Sign in to checkout"). Falls back to a generic
  /// title so we never render two "Sign in…" lines stacked on each other.
  final String? heading;
  const _PhoneStep({required this.onSent, this.heading});

  @override
  ConsumerState<_PhoneStep> createState() => _PhoneStepState();
}

class _PhoneStepState extends ConsumerState<_PhoneStep> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _controller.text.replaceAll(' ', '');
    final err = Validators.phone(raw);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res =
        await ref.read(authProvider.notifier).sendOtp(phone: '+91$raw');
    if (!mounted) return;
    setState(() => _isLoading = false);
    res.fold(
      (failure) => setState(() => _error = failure.message),
      (_) => widget.onSent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.heading ?? 'Sign in to continue',
          style: AppTextStyles.displayMd.copyWith(fontSize: 22),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          "We'll text you a 6-digit code to verify.",
          style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _error == null ? AppColors.divider : AppColors.error,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              const Text('🇮🇳', style: TextStyle(fontSize: 18)),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '+91',
                style: AppTextStyles.titleMd.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(width: 1, height: 24, color: AppColors.divider),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  key: const Key('auth_sheet_phone_field'),
                  controller: _controller,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofocus: true,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                    LengthLimitingTextInputFormatter(11),
                  ],
                  style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.w500),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    filled: false,
                    hintText: '98765 43210',
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTextStyles.bodySm
                .copyWith(fontSize: 12, color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          key: const Key('auth_sheet_send_otp_btn'),
          label: 'Send OTP',
          onTap: _isLoading ? null : _submit,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}

class _OtpStep extends ConsumerStatefulWidget {
  final VoidCallback onBack;
  final Future<void> Function() onVerified;

  const _OtpStep({required this.onBack, required this.onVerified});

  @override
  ConsumerState<_OtpStep> createState() => _OtpStepState();
}

class _OtpStepState extends ConsumerState<_OtpStep> {
  static const int _length = 6;
  static const int _resendSeconds = 60;
  static const int _maxResends = 3;

  String _code = '';
  bool _isVerifying = false;
  String? _error;
  int _seconds = _resendSeconds;
  int _resendsUsed = 0;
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
    setState(() => _seconds = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  Future<void> _verify() async {
    if (_code.length != _length || _isVerifying) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    final res = await ref.read(authProvider.notifier).verifyOtp(otp: _code);
    if (!mounted) return;
    setState(() => _isVerifying = false);
    await res.fold(
      (failure) async => setState(() => _error = failure.message),
      (_) => widget.onVerified(),
    );
  }

  Future<void> _resend() async {
    if (_resendsUsed >= _maxResends) return;
    final phone = ref.read(authProvider).phone;
    if (phone == null) return;
    setState(() => _error = null);
    final res = await ref.read(authProvider.notifier).sendOtp(phone: phone);
    if (!mounted) return;
    res.fold(
      (f) => setState(() => _error = f.message),
      (_) {
        _resendsUsed++;
        _startTimer();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(authProvider).phone ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Back',
              child: IconButton(
                key: const Key('auth_sheet_otp_back_btn'),
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 22),
                color: AppColors.primary,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    'Enter the 6-digit code',
                    style: AppTextStyles.titleLg.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sent to $phone',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        OtpInputRow(
          key: const Key('auth_sheet_otp_row'),
          length: _length,
          onChanged: (v) => setState(() {
            _code = v;
            _error = null;
          }),
          onCompleted: _verify,
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTextStyles.bodySm
                .copyWith(fontSize: 12, color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _ResendRow(
          seconds: _seconds,
          resendsLeft: _maxResends - _resendsUsed,
          onResend: _resend,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_isVerifying)
          const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
      ],
    );
  }
}

class _ResendRow extends StatelessWidget {
  final int seconds;
  final int resendsLeft;
  final VoidCallback onResend;

  const _ResendRow({
    required this.seconds,
    required this.resendsLeft,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    if (resendsLeft <= 0) {
      return Text(
        'No more resends. Tap back and re-enter your number.',
        style:
            AppTextStyles.bodySm.copyWith(fontSize: 12, color: AppColors.error),
        textAlign: TextAlign.center,
      );
    }
    if (seconds == 0) {
      return TextButton(
        key: const Key('auth_sheet_resend_btn'),
        onPressed: onResend,
        child: Text(
          'Resend OTP  ($resendsLeft left)',
          style: AppTextStyles.labelLg.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      );
    }
    final s = seconds.toString().padLeft(2, '0');
    return Text(
      'Resend OTP in 0:$s',
      style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
    );
  }
}

/// Full-width confirmation bar. Deliberately laid out as a horizontal banner
/// rather than a tall centred stack — the sheet is about to pop, so the state
/// should read as "done" at a glance without the layout jumping height.
class _SuccessStep extends StatelessWidget {
  const _SuccessStep();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.successSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.success.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 24,
                color: AppColors.textOnPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "You're in!",
                    style: AppTextStyles.titleLg.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Continuing where you left off…',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

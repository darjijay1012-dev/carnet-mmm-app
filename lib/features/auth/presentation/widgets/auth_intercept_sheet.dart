import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_provider.dart';
import 'auth_form_widgets.dart';
import 'auth_validators.dart';
import 'otp_input_row.dart';

/// Bottom-sheet auth entry point used everywhere the app needs to escalate a
/// guest into an authenticated user (Rule 4 of the guest-first spec). Hosts the
/// email-entry and code steps inline so the user feels like they unlocked the
/// action they were trying to take, not like they got redirected.
///
/// Authentication is an email code. A signup additionally collects a name and
/// mobile number here, because the backend creates the account the moment the
/// code verifies and there is no follow-up profile step.
///
/// On a successful verify the sheet:
///   1. merges the guest's Hive cart into the server cart (best-effort), then
///   2. dismisses with `true` so the caller can resume the original intent.
class AuthInterceptSheet extends ConsumerStatefulWidget {
  /// Optional one-liner shown above the form (e.g. "Sign in to checkout").
  final String? heading;

  const AuthInterceptSheet({super.key, this.heading});

  /// Convenience launcher. Returns `true` if the user authenticated.
  static Future<bool> show(BuildContext context, {String? heading}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      // Keeps the sheet below the status bar when the keyboard pushes it to
      // full height (the title used to slide under the clock).
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (_) => AuthInterceptSheet(heading: heading),
    );
    return result == true;
  }

  @override
  ConsumerState<AuthInterceptSheet> createState() => _AuthInterceptSheetState();
}

enum _Step { details, otp, success }

class _AuthInterceptSheetState extends ConsumerState<AuthInterceptSheet> {
  _Step _step = _Step.details;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: AppMotion.fast,
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              // The signup step (email + name + phone + helper + error +
              // button) is taller than the space left above a numeric
              // keyboard on most phones. Letting the steps scroll inside a
              // Flexible replaces the "BOTTOM OVERFLOWED" stripe with a
              // sheet that shrinks to fit and scrolls the focused field
              // into view.
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.manual,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: AnimatedSize(
                    duration: AppMotion.base,
                    curve: AppMotion.emphasized,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: AppMotion.base,
                      switchInCurve: AppMotion.emphasized,
                      switchOutCurve: AppMotion.exit,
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
                          _Step.details => _DetailsStep(
                            heading: widget.heading,
                            onSent: () => setState(() => _step = _Step.otp),
                          ),
                          _Step.otp => _OtpStep(
                            onBack: () =>
                                setState(() => _step = _Step.details),
                            onVerified: _onVerified,
                          ),
                          _Step.success => const _SuccessStep(),
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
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

/// Email (+ name and mobile when signing up).
class _DetailsStep extends ConsumerStatefulWidget {
  final VoidCallback onSent;

  /// Contextual title (e.g. "Sign in to checkout"). Falls back to a generic
  /// title so we never render two "Sign in…" lines stacked on each other.
  final String? heading;
  const _DetailsStep({required this.onSent, this.heading});

  @override
  ConsumerState<_DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends ConsumerState<_DetailsStep> {
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  AuthPurpose _purpose = AuthPurpose.login;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  bool get _isSignup => _purpose == AuthPurpose.signup;

  Future<void> _submit() async {
    final emailErr = AuthValidators.email(_emailCtrl.text);
    if (emailErr != null) {
      setState(() => _error = emailErr);
      return;
    }
    if (_isSignup) {
      final nameErr = AuthValidators.name(_nameCtrl.text);
      if (nameErr != null) return setState(() => _error = nameErr);
      final phoneErr = AuthValidators.phone(_phoneCtrl.text);
      if (phoneErr != null) return setState(() => _error = phoneErr);
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final res = await ref
        .read(authProvider.notifier)
        .requestOtp(
          email: _emailCtrl.text,
          purpose: _purpose,
          name: _isSignup ? _nameCtrl.text.trim() : null,
          phone: _isSignup ? AuthValidators.toE164(_phoneCtrl.text) : null,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    res.fold((failure) {
      // Flip the customer to the flow that will actually work instead of
      // making them find the toggle themselves.
      if (failure.code == 'ACCOUNT_NOT_FOUND') {
        setState(() {
          _purpose = AuthPurpose.signup;
          _error =
              'No account for that email yet — add a few details to create one.';
        });
        return;
      }
      if (failure.code == 'EMAIL_IN_USE') {
        setState(() {
          _purpose = AuthPurpose.login;
          _error = 'That email already has an account — sign in instead.';
        });
        return;
      }
      setState(() => _error = failure.message);
    }, (_) => widget.onSent());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: _IconTile(icon: Icons.lock_outline_rounded),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          widget.heading ?? 'Sign in to continue',
          style: AppTextStyles.titleLg,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          "We'll email you a 6-digit code to verify.",
          style: AppTextStyles.bodyMd,
        ),
        const SizedBox(height: AppSpacing.xl),
        _PurposeToggle(
          purpose: _purpose,
          onChanged: (p) => setState(() {
            _purpose = p;
            _error = null;
          }),
        ),
        const SizedBox(height: AppSpacing.lg),
        _SheetField(
          fieldKey: const Key('auth_sheet_email_field'),
          controller: _emailCtrl,
          hint: 'you@example.com',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          autofocus: true,
          hasError: _error != null,
          onChanged: () => setState(() => _error = null),
          onSubmitted: _submit,
        ),
        AnimatedSize(
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          alignment: Alignment.topCenter,
          child: !_isSignup
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    _SheetField(
                      fieldKey: const Key('auth_sheet_name_field'),
                      controller: _nameCtrl,
                      hint: 'Your full name',
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      hasError: _error != null,
                      onChanged: () => setState(() => _error = null),
                      onSubmitted: _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SheetField(
                      fieldKey: const Key('auth_sheet_phone_field'),
                      controller: _phoneCtrl,
                      hint: '9876543210',
                      prefixText: '+91',
                      keyboardType: TextInputType.phone,
                      hasError: _error != null,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      onChanged: () => setState(() => _error = null),
                      onSubmitted: _submit,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const AuthTrustLine(
                      icon: Icons.info_outline_rounded,
                      text: 'For delivery updates. Only your email is verified.',
                    ),
                  ],
                ),
        ),
        AuthErrorSlot(
          message: _error,
          padding: const EdgeInsets.only(top: AppSpacing.md),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          key: const Key('auth_sheet_send_otp_btn'),
          label: _isSignup ? 'Create account' : 'Send code',
          onTap: _isLoading ? null : _submit,
          isLoading: _isLoading,
        ),
        const SizedBox(height: AppSpacing.sm),
        // Same as swiping the sheet away: the caller gets `false` and the
        // guest stays where they were.
        AppButton(
          key: const Key('auth_sheet_not_now_btn'),
          label: 'Not now',
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.medium,
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

/// Small navy tile with a gold glyph that heads the sheet.
class _IconTile extends StatelessWidget {
  final IconData icon;
  const _IconTile({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.cta,
      ),
      child: Icon(icon, size: 21, color: AppColors.accent),
    );
  }
}

/// Segmented "Sign in | Create account" switch: a white thumb slides over a
/// recessed track.
class _PurposeToggle extends StatelessWidget {
  final AuthPurpose purpose;
  final ValueChanged<AuthPurpose> onChanged;

  const _PurposeToggle({required this.purpose, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, AuthPurpose value, Key key) {
      final active = purpose == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          child: GestureDetector(
            key: key,
            onTap: () => onChanged(value),
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 13.5,
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                ),
                child: Text(label),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 46,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: AppMotion.base,
            curve: AppMotion.emphasized,
            alignment: purpose == AuthPurpose.login
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              tab('Sign in', AuthPurpose.login, const Key('auth_sheet_tab_login')),
              tab(
                'Create account',
                AuthPurpose.signup,
                const Key('auth_sheet_tab_signup'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final String? prefixText;
  final TextInputType keyboardType;
  final bool autofocus;
  final bool hasError;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _SheetField({
    required this.fieldKey,
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.hasError,
    required this.onChanged,
    required this.onSubmitted,
    this.icon,
    this.prefixText,
    this.autofocus = false,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    final Widget? prefix = prefixText != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: AppSpacing.lg),
              Text(
                prefixText!,
                style: AppTextStyles.bodyLg.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(width: 1, height: 22, color: AppColors.divider),
              const SizedBox(width: AppSpacing.md),
            ],
          )
        : icon != null
            ? Icon(icon, size: 20)
            : null;

    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.done,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      style: AppTextStyles.bodyLg.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefix,
        // The sheet is white, so fields sit on a faintly warmer fill.
        fillColor: AppColors.surface3,
        enabledBorder: border(
          hasError ? AppColors.error.withValues(alpha: 0.7) : AppColors.divider,
          1,
        ),
        focusedBorder: border(
          hasError ? AppColors.error : AppColors.primary,
          1.5,
        ),
      ),
      onSubmitted: (_) => onSubmitted(),
      onChanged: (_) => onChanged(),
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

  String _code = '';
  bool _isVerifying = false;
  String? _error;

  /// The last verify attempt was rejected — the boxes show it until the
  /// customer edits the code. (Presentation only: a resend failure also sets
  /// [_error] but says nothing about the digits.)
  bool _codeRejected = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // The server decides the cooldown and returns it with the session; mirror
    // it rather than keeping a second, independent constant here.
    _startTimer(ref.read(authProvider).resendAfter);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _seconds = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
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
      _codeRejected = false;
    });
    final res = await ref.read(authProvider.notifier).verifyOtp(otp: _code);
    if (!mounted) return;
    setState(() => _isVerifying = false);
    await res.fold(
      (failure) async => setState(() {
        _error = failure.message;
        _codeRejected = true;
      }),
      (_) => widget.onVerified(),
    );
  }

  Future<void> _resend() async {
    if (_seconds > 0) return;
    setState(() {
      _error = null;
      _codeRejected = false;
    });
    final res = await ref.read(authProvider.notifier).resendOtp();
    if (!mounted) return;
    res.fold((f) {
      setState(() => _error = f.message);
      _startTimer(ref.read(authProvider).resendAfter);
    }, (s) => _startTimer(s.resendAfter));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final target = auth.maskedEmail ?? auth.email ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            HhBackButton(
              key: const Key('auth_sheet_otp_back_btn'),
              onPressed: widget.onBack,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Enter the 6-digit code', style: AppTextStyles.titleLg),
                  const SizedBox(height: 2),
                  Text(
                    'Sent to $target',
                    style: AppTextStyles.bodySm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        OtpInputRow(
          key: const Key('auth_sheet_otp_row'),
          length: _length,
          hasError: _codeRejected,
          onChanged: (v) => setState(() {
            _code = v;
            _error = null;
            _codeRejected = false;
          }),
          onCompleted: _verify,
          footer: OtpResendLink(
            buttonKey: const Key('auth_sheet_resend_btn'),
            secondsLeft: _seconds,
            onResend: _resend,
          ),
        ),
        AuthErrorSlot(
          message: _error,
          padding: const EdgeInsets.only(top: AppSpacing.sm),
        ),
        const SizedBox(height: AppSpacing.xl),
        // A complete code verifies by itself; the button shows progress and
        // lets the customer retry the same code after an error.
        AppButton(
          label: 'Verify',
          isLoading: _isVerifying,
          onTap: (_code.length == _length && !_isVerifying) ? _verify : null,
        ),
      ],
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.successSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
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
                size: 22,
                color: AppColors.textOnPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("You're in", style: AppTextStyles.titleMd),
                  const SizedBox(height: 2),
                  Text(
                    'Continuing where you left off…',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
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

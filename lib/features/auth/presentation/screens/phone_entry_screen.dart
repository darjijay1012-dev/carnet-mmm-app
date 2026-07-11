import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _isLoading = false;
  bool _focused = true;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _controller.text.replaceAll(' ', '');
    final validationError = Validators.phone(raw);
    if (validationError != null) {
      setState(() => _error = validationError);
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
      (_) => context.push(AppRoutes.otp),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context) + 8,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.lg),
                      child: Semantics(
                        label: 'Back',
                        child: HhBackButton(key: const Key('auth_phoneEntryBackButton')),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _BrandHeader(),
                  const SizedBox(height: AppSpacing.giant),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Enter Your Mobile Number',
                          style: AppTextStyles.displayLg.copyWith(
                            letterSpacing: -0.4,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          "We'll send a 6-digit OTP to verify your identity.",
                          style: AppTextStyles.bodyMd
                              .copyWith(fontSize: 14, height: 1.5),
                        ),
                        const SizedBox(height: AppSpacing.xxl + 8),
                        Text(
                          'Mobile Number',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _PhoneField(
                          controller: _controller,
                          focused: _focused,
                          onFocusChange: (f) => setState(() {
                            _focused = f;
                            if (f) _error = null;
                          }),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _error!,
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 12,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxl),
                        AppButton(
                          key: const Key('phone_entry_send_otp_btn'),
                          label: 'Send OTP',
                          onTap: _isLoading ? null : _submit,
                          isLoading: _isLoading,
                        ),
                        const SizedBox(height: AppSpacing.xxl + 8),
                        const _OrDivider(),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          key: const Key('phone_entry_guest_btn'),
                          label: 'Browse as Guest',
                          variant: AppButtonVariant.secondary,
                          onTap: () => context.go(AppRoutes.home),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    child: Text.rich(
                      TextSpan(
                        text: 'By continuing, you agree to our\n',
                        style: AppTextStyles.bodySm.copyWith(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'Terms of Service',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 11,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 11,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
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

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          alignment: Alignment.center,
          child: Text(
            'H',
            style: AppTextStyles.titleLg.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Text(
          AppStrings.appName,
          style: AppTextStyles.titleLg.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final bool focused;
  final ValueChanged<bool> onFocusChange;
  const _PhoneField({
    required this.controller,
    required this.focused,
    required this.onFocusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg - 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: focused ? AppColors.primary : AppColors.divider,
          width: focused ? 2 : 1.5,
        ),
      ),
      child: Row(
        children: [
          const Text('🇮🇳', style: TextStyle(fontSize: 18)),
          const SizedBox(width: AppSpacing.md),
          Text(
            '+91',
            style: AppTextStyles.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(width: 1, height: 24, color: AppColors.divider),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Focus(
              onFocusChange: onFocusChange,
              child: TextFormField(
                key: const Key('phone_entry_phone_field'),
                controller: controller,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                  LengthLimitingTextInputFormatter(11),
                ],
                style: AppTextStyles.bodyLg.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: '98765 43210',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: AppColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'or continue with',
            style: AppTextStyles.bodySm.copyWith(fontSize: 12),
          ),
        ),
        Expanded(child: Container(height: 1, color: AppColors.divider)),
      ],
    );
  }
}

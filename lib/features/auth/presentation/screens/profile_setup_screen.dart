import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pincode = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final res = await ref.read(authProvider.notifier).completeProfile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          pincode: _pincode.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    res.fold(
      (failure) => setState(() => _error = failure.message),
      (_) => context.go(AppRoutes.home),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();
    return initials.isEmpty ? 'U' : initials;
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context) + 8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Semantics(
                          label: 'Back',
                          child: HhBackButton(key: const Key('auth_profileSetupBackButton')),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Set Up Your Profile',
                              style: AppTextStyles.displayLg
                                  .copyWith(letterSpacing: -0.4),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Help us personalise your experience',
                              style: AppTextStyles.bodyMd
                                  .copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: AppSpacing.xxxl),
                            _Avatar(key: const Key('profile_setup_avatar_btn'), initials: _initials(_name.text)),
                            const SizedBox(height: AppSpacing.xxxl - 4),
                            AppTextField(
                              key: const Key('profile_setup_name_field'),
                              label: 'Full Name',
                              hint: 'Enter your full name',
                              controller: _name,
                              validator: (v) =>
                                  Validators.required(v, field: 'Name'),
                              onChanged: (_) => setState(() {}),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              key: const Key('profile_setup_email_field'),
                              label: 'Email Address (Optional)',
                              hint: 'your@email.com',
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.email,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              key: const Key('profile_setup_pincode_field'),
                              label: 'Your Pincode',
                              hint: '389001',
                              controller: _pincode,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              validator: (v) =>
                                  Validators.required(v, field: 'Pincode') ??
                                  Validators.pincode(v),
                              textInputAction: TextInputAction.done,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Godhra, Gujarat',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 12,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxxl),
                            if (_error != null) ...[
                              Text(
                                _error!,
                                style: AppTextStyles.bodySm.copyWith(
                                  fontSize: 12,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            AppButton(
                              key: const Key('profile_setup_save_btn'),
                              label: 'Save & Continue',
                              onTap: _isSaving ? null : _save,
                              isLoading: _isSaving,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Center(
                              child: TextButton(
                                key: const Key('profile_setup_skip_btn'),
                                onPressed: () => context.go(AppRoutes.home),
                                child: Text(
                                  'Skip for now',
                                  style: AppTextStyles.labelLg.copyWith(
                                    color: AppColors.textTertiary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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

class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({super.key, required this.initials});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceVariant,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: AppTextStyles.displayLg.copyWith(
                fontSize: 32,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border:
                    Border.all(color: AppColors.background, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

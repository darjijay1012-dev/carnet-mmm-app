import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _pincode = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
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
    // Email is not settable here — it is the account identity, established at
    // signup and verified by the code the customer already entered.
    final res = await ref.read(authProvider.notifier).completeProfile(
          name: _name.text.trim(),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        showBack: false,
        // Keyed back button laid in by hand (HhAppBar's own takes no key); it
        // sits on the page gutter, flush with the heading below.
        titleWidget: const Align(
          alignment: Alignment.centerLeft,
          child: HhBackButton(key: Key('auth_profileSetupBackButton')),
        ),
        actions: [
          TextButton(
            key: const Key('profile_setup_skip_btn'),
            onPressed: () => context.go(AppRoutes.home),
            style: authLinkStyle(color: AppColors.textSecondary),
            child: const Text('Skip for now'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: AuthFormLayout(
          content: [
            _Avatar(
              key: const Key('profile_setup_avatar_btn'),
              initials: _initials(_name.text),
            ),
            const SizedBox(height: AppSpacing.xl),
            const AuthHeader(
              title: 'Set up your profile',
              subtitle: 'Help us personalise your experience.',
            ),
            const SizedBox(height: AppSpacing.xxxl),
            AppTextField(
              key: const Key('profile_setup_name_field'),
              label: 'Full name',
              hint: 'Enter your full name',
              controller: _name,
              validator: (v) => Validators.required(v, field: 'Name'),
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.next,
              prefix: const Icon(Icons.person_outline_rounded, size: 20),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              key: const Key('profile_setup_pincode_field'),
              label: 'Pincode',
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
            const SizedBox(height: AppSpacing.sm),
            const AuthTrustLine(
              icon: Icons.location_on_outlined,
              text: 'Godhra, Gujarat',
            ),
            AuthErrorSlot(message: _error),
          ],
          action: AppButton(
            key: const Key('profile_setup_save_btn'),
            label: 'Save and continue',
            onTap: _isSaving ? null : _save,
            isLoading: _isSaving,
          ),
        ),
      ),
    );
  }
}

/// Initials preview — fills in as the customer types their name.
class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({super.key, required this.initials});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
          boxShadow: AppShadows.cta,
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: AppMotion.base,
          switchInCurve: AppMotion.emphasized,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(a),
              child: child,
            ),
          ),
          child: Text(
            initials,
            key: ValueKey(initials),
            style: AppTextStyles.displayMd.copyWith(
              color: AppColors.accent,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

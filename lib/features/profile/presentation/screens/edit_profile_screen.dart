import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../auth/domain/auth_models.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_validators.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pincode = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _fill(user);
    } else {
      // Opened before the profile loaded (e.g. a cold deep link): fill the
      // form once it arrives, unless the customer already started typing.
      ref.listenManual(authProvider, (_, next) {
        final u = next.user;
        if (u == null || _touched) return;
        setState(() => _fill(u));
      });
    }
  }

  bool get _touched =>
      _name.text.isNotEmpty || _phone.text.isNotEmpty || _pincode.text.isNotEmpty;

  void _fill(AuthUser user) {
    _name.text = user.name ?? '';
    // Stored as E.164 (+919876543210); the field edits the 10 national digits.
    _phone.text = (user.phone ?? '').replaceFirst(RegExp(r'^\+91'), '');
    _pincode.text = user.pincode ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final res = await ref.read(authProvider.notifier).completeProfile(
          name: _name.text.trim(),
          phone: AuthValidators.toE164(_phone.text),
          pincode: _pincode.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final name = user?.name?.trim() ?? '';
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: const HhAppBar(title: 'Edit profile'),
      bottomNavigationBar: HhStickyBar(
        child: AppButton(
          key: const Key('edit_profile_save_btn'),
          label: 'Save changes',
          isLoading: _saving,
          onTap: _saving ? null : _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: RevealScope(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              bottomPad + 96,
            ),
            children: [
              Reveal(child: _AvatarBlock(name: name, email: user?.email)),
              const SizedBox(height: AppSpacing.xxxl),
              Reveal(
                index: 1,
                child: _Section(
                  title: 'Personal details',
                  children: [
                    AppTextField(
                      key: const Key('edit_profile_name_field'),
                      label: 'Full name',
                      controller: _name,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Name is required'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Editable now: the number is a delivery/contact detail,
                    // not a credential, so changing it proves nothing and
                    // needs no OTP.
                    AppTextField(
                      key: const Key('edit_profile_phone_field'),
                      label: 'Mobile number',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: AuthValidators.phone,
                      prefix: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          14,
                          AppSpacing.sm,
                          14,
                        ),
                        child: Text(
                          '+91',
                          style: AppTextStyles.bodyLg.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const _Hint('Used for delivery updates.'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Reveal(
                index: 2,
                child: _Section(
                  title: 'Delivery',
                  children: [
                    AppTextField(
                      key: const Key('edit_profile_pincode_field'),
                      label: 'Pincode',
                      controller: _pincode,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      validator: (v) {
                        if (!RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())) {
                          return '6-digit pincode required';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Reveal(
                index: 3,
                child: _Section(
                  title: 'Sign-in',
                  children: [
                    // Email is the account identity and the only sign-in
                    // factor, so it is shown but not editable here — changing
                    // it needs its own verify-the-new-address flow.
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.sm,
                        left: 2,
                      ),
                      child: Text(
                        'Email',
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    Container(
                      key: const Key('edit_profile_email_display'),
                      height: 56,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 17,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              user?.email ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyLg.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (user?.emailVerified == true)
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                        ],
                      ),
                    ),
                    const _Hint(
                      "You sign in with this address. It can't be changed here.",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The customer's initials on a navy disc inside a thin gold ring, with the
/// name and address beneath.
class _AvatarBlock extends StatelessWidget {
  final String name;
  final String? email;
  const _AvatarBlock({required this.name, this.email});

  String get _initials => name
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.85),
              width: 1.5,
            ),
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.headerGradient,
            ),
            alignment: Alignment.center,
            child: _initials.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: AppColors.accent,
                  )
                : Text(
                    _initials,
                    style: AppTextStyles.displayLg.copyWith(
                      color: AppColors.accent,
                      letterSpacing: 0,
                    ),
                  ),
          ),
        ),
        if (name.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLg,
          ),
        ],
        if ((email ?? '').isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            email!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm,
          ),
        ],
      ],
    );
  }
}

/// An eyebrow label over a group of fields.
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.md),
          child: Text(title.toUpperCase(), style: AppTextStyles.eyebrow),
        ),
        ...children,
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  const _Hint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 2),
      child: Text(text, style: AppTextStyles.bodySm.copyWith(fontSize: 11.5)),
    );
  }
}

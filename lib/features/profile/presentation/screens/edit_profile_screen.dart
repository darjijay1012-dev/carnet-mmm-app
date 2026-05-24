import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pincode = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _name.text = user.name ?? '';
      _email.text = user.email ?? '';
      _pincode.text = user.pincode ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final res = await ref.read(authProvider.notifier).completeProfile(
          name: _name.text.trim(),
          email: _email.text.trim().isEmpty ? null : _email.text.trim(),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Edit Profile', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            key: const Key('edit_profile_save_btn'),
            label: _saving ? 'Saving…' : 'Save Changes',
            onTap: _saving ? null : _save,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                alignment: Alignment.center,
                child: Text(
                  (user?.name?.isNotEmpty == true
                          ? user!.name!.substring(0, 1)
                          : 'U')
                      .toUpperCase(),
                  style: AppTextStyles.displayMd.copyWith(
                    color: AppColors.accent,
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppTextField(
              key: const Key('edit_profile_name_field'),
              label: 'Full Name',
              controller: _name,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('edit_profile_email_field'),
              label: 'Email (Optional)',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('edit_profile_pincode_field'),
              label: 'Pincode',
              controller: _pincode,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (!RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())) {
                  return '6-digit pincode required';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md + 2),
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 2),
              child: Text('Mobile Number',
                  style: AppTextStyles.labelMd.copyWith(
                      fontSize: 12, color: AppColors.textSecondary)),
            ),
            Container(
              height: 56,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                border: Border.all(color: AppColors.divider, width: 1.5),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                user?.phone ?? '',
                style: AppTextStyles.bodyLg.copyWith(
                  fontSize: 15,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text('Phone number cannot be edited here.',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

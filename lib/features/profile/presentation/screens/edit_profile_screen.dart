import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  String _gender = 'Male';

  @override
  Widget build(BuildContext context) {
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
              label: 'Save Changes',
              onTap: () => Navigator.of(context).pop()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  alignment: Alignment.center,
                  child: Text('SH',
                      style: AppTextStyles.displayMd.copyWith(
                        color: AppColors.accent,
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                      )),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 3),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        size: 14, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppTextField(
              label: 'Full Name',
              controller: TextEditingController(text: 'Salim Husain')),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
              label: 'Email',
              controller:
                  TextEditingController(text: 'salim.h@example.com')),
          const SizedBox(height: AppSpacing.md + 2),
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2),
            child: Text('Mobile Number',
                style: AppTextStyles.labelMd
                    .copyWith(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md + 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    border: Border.all(color: AppColors.divider, width: 1.5),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '+91 98765 43210',
                    style: AppTextStyles.bodyLg.copyWith(
                      fontSize: 15,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.divider, width: 1.5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignment: Alignment.center,
                child: Text('Change',
                    style: AppTextStyles.labelLg.copyWith(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
              label: 'Date of Birth (Optional)',
              controller: TextEditingController(text: '12 March 1992')),
          const SizedBox(height: AppSpacing.md + 2),
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2),
            child: Text('Gender',
                style: AppTextStyles.labelMd
                    .copyWith(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final g in ['Male', 'Female', 'Other', 'Prefer not to say'])
                HhChip(
                  label: g,
                  variant:
                      _gender == g ? HhChipVariant.active : HhChipVariant.outline,
                  onTap: () => setState(() => _gender = g),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

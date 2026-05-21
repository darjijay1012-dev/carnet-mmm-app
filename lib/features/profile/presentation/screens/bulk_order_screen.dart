import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class BulkOrderScreen extends StatelessWidget {
  const BulkOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: HhBackButton(
            circle: true,
            color: AppColors.textOnPrimary,
            background: AppColors.textOnPrimary.withOpacity(0.2),
          ),
        ),
        title: Text(
          'Bulk / Institutional',
          style: AppTextStyles.titleMd.copyWith(
            fontSize: 17,
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              MediaQuery.paddingOf(context).top + AppSpacing.huge,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FOR INSTITUTIONS',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: AppColors.accent,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Special Prices for Bulk Buyers',
                  style: AppTextStyles.displayLg.copyWith(
                    fontSize: 22,
                    color: AppColors.textOnPrimary,
                    letterSpacing: -0.4,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Schools · Offices · Institutions',
                  style: AppTextStyles.bodyMd.copyWith(
                    fontSize: 13,
                    color: AppColors.textOnPrimary.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'MIN ORDER ₹2,000',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: Row(
              children: const [
                Expanded(
                    child: _MiniCard(
                        icon: Icons.phone_outlined,
                        label: 'Call back in 24h')),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: _MiniCard(
                        icon: Icons.local_shipping_outlined,
                        label: 'Free delivery')),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: _MiniCard(
                        icon: Icons.local_offer_outlined,
                        label: 'Best price')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: HhCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Your Inquiry',
                      style: AppTextStyles.titleMd.copyWith(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(label: 'Your Name', hint: 'Full name'),
                  const SizedBox(height: AppSpacing.md - 2),
                  AppTextField(
                      label: 'School / Company Name',
                      hint: 'Institution name'),
                  const SizedBox(height: AppSpacing.md - 2),
                  AppTextField(
                    label: 'Products Needed',
                    hint:
                        'e.g., 200 notebooks, 50 geometry boxes, 100 ballpoint pens...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSpacing.md - 2),
                  Row(
                    children: [
                      Expanded(
                          child: AppTextField(label: 'Quantity', hint: '500+')),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                          child: AppTextField(
                              label: 'Required By', hint: 'DD / MM')),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md - 2),
                  AppTextField(
                    label: 'Contact Number',
                    controller:
                        TextEditingController(text: '+91 98765 43210'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(label: 'Submit Inquiry', onTap: () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

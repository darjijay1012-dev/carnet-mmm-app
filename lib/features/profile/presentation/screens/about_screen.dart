import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('About Huseni Hub', style: AppTextStyles.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.xxl),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  alignment: Alignment.center,
                  child: Text('H',
                      style: AppTextStyles.displayXl.copyWith(
                        fontSize: 38,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      )),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Huseni Hub',
                    style: AppTextStyles.titleLg.copyWith(
                      color: AppColors.textOnPrimary,
                      fontSize: 20,
                    )),
                Text('Your Stationery, Delivered Smart.',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 12,
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    )),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.textOnPrimary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text('v1.0.0',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w500,
                      )),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STORE',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    )),
                const SizedBox(height: 6),
                Text('Huseni Stationery & Paper Mart',
                    style: AppTextStyles.titleMd.copyWith(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                  icon: Icons.location_on_outlined,
                  text:
                      'Pinjarwad M.G. Road, Near M.A. Art,\nLimdi Falia Nichawas Bazar,\nGodhra – 389001, Gujarat',
                ),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                    icon: Icons.phone_outlined, text: '+91 98765 43210'),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                    icon: Icons.calendar_today_outlined,
                    text: 'Mon – Sat · 10 AM – 9 PM'),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const Key('about_get_directions_btn'),
                  label: 'Get Directions',
                  variant: AppButtonVariant.secondary,
                  leadingIcon: const Icon(Icons.location_on_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var li = 0; li < const ['Terms of Service', 'Privacy Policy', 'Refund & Cancellation', 'Open Source Licenses'].length; li++) ...[
                  Padding(
                    key: Key('about_legal_${li}_row'),
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                              const ['Terms of Service', 'Privacy Policy', 'Refund & Cancellation', 'Open Source Licenses'][li],
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500)),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            size: 16, color: AppColors.textTertiary),
                      ],
                    ),
                  ),
                  if (li < 3)
                    const Divider(
                        color: Color(0xFFEFEEEA), height: 1, indent: 14, endIndent: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text('Made with care in Godhra · © 2026 Huseni Hub',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IconLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5)),
        ),
      ],
    );
  }
}

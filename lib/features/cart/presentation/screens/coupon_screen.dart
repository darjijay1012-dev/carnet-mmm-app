import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class _Coupon {
  final String code;
  final String off;
  final String max;
  final String expires;
  final bool applied;
  const _Coupon({
    required this.code,
    required this.off,
    required this.max,
    required this.expires,
    this.applied = false,
  });
}

class CouponScreen extends StatelessWidget {
  const CouponScreen({super.key});

  static const _coupons = [
    _Coupon(
      code: 'BACK20',
      off: '20% off on School Stationery',
      max: 'Max ₹100 off · Min ₹250',
      expires: 'Expires 31 May 2026',
      applied: true,
    ),
    _Coupon(
      code: 'FIRST50',
      off: 'Flat ₹50 off on first order',
      max: 'Min ₹300',
      expires: 'Expires 30 Jun 2026',
    ),
    _Coupon(
      code: 'BULK15',
      off: '15% off on bulk orders',
      max: 'Min ₹2,000',
      expires: 'Expires 31 May 2026',
    ),
    _Coupon(
      code: 'FREESHIP',
      off: 'Free Delivery',
      max: 'Min ₹500',
      expires: 'Expires 30 Jun 2026',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Apply Coupon', style: AppTextStyles.titleLg),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md + 2),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(
                          color: AppColors.divider, width: 1.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      style: AppTextStyles.bodyLg.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'Enter Coupon Code',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 90,
                  child: AppButton(
                    label: 'Apply',
                    size: AppButtonSize.medium,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    'AVAILABLE FOR YOU',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                for (final c in _coupons) ...[
                  _CouponCard(c: c),
                  const SizedBox(height: AppSpacing.sm + 2),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final _Coupon c;
  const _CouponCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      border: c.applied
          ? Border.all(color: AppColors.success, width: 1.5)
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accentSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child:
                const Icon(Icons.local_offer_outlined, size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(c.code,
                        style: AppTextStyles.labelLg.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        )),
                    const SizedBox(width: 6),
                    const Icon(Icons.copy_rounded,
                        size: 12, color: AppColors.textTertiary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(c.off,
                    style:
                        AppTextStyles.labelMd.copyWith(fontSize: 13, fontWeight: FontWeight.w500)),
                Text(c.max,
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                Text(c.expires,
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
              ],
            ),
          ),
          if (c.applied)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_rounded,
                      size: 12, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text('Applied',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            )
          else
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md - 2, vertical: 6),
                  child: Text('Apply',
                      style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

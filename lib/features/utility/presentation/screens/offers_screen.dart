import 'package:flutter/material.dart';
import '../../../../core/models/product.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/product_card.dart';

class _Coupon {
  final String code;
  final String off;
  final String desc;
  final String expires;
  final Color tint;
  final Color accent;
  const _Coupon({
    required this.code,
    required this.off,
    required this.desc,
    required this.expires,
    required this.tint,
    required this.accent,
  });
}

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});
  static const _coupons = [
    _Coupon(
      code: 'BACK20',
      off: '20% off',
      desc: 'School Stationery',
      expires: 'Expires 31 May',
      tint: AppColors.accentSurface,
      accent: AppColors.accent,
    ),
    _Coupon(
      code: 'FIRST50',
      off: 'Flat ₹50 off',
      desc: 'On first order',
      expires: 'Expires 30 Jun',
      tint: AppColors.tintMint,
      accent: AppColors.success,
    ),
    _Coupon(
      code: 'BULK15',
      off: '15% off',
      desc: 'Bulk orders over ₹2,000',
      expires: 'Expires 31 May',
      tint: AppColors.primarySurface,
      accent: AppColors.primary,
    ),
    _Coupon(
      code: 'FREESHIP',
      off: 'Free Delivery',
      desc: 'On orders above ₹500',
      expires: 'Expires 30 Jun',
      tint: AppColors.tintRose,
      accent: AppColors.error,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Offers & Deals', style: AppTextStyles.titleLg),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FLASH SALE',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.accent,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Up to 40% off\nArt Supplies',
                    style: AppTextStyles.displayMd.copyWith(
                      fontSize: 24,
                      color: AppColors.textOnPrimary,
                      letterSpacing: -0.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Watercolours · Sketch pens · Drawing books',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md + 2),
                  Row(
                    children: const [
                      _Countdown(value: '04', label: 'HRS'),
                      SizedBox(width: 8),
                      _Countdown(value: '28', label: 'MIN'),
                      SizedBox(width: 8),
                      _Countdown(value: '16', label: 'SEC'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          HhSectionHeader(title: 'Active Coupons', actionLabel: null),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                for (var ci = 0; ci < _coupons.length; ci++) ...[
                  _CouponRow(key: Key('offers_coupon_${ci}_row'), c: _coupons[ci]),
                  const SizedBox(height: AppSpacing.sm + 2),
                ],
              ],
            ),
          ),
          HhSectionHeader(title: 'Combo Deals 🎁'),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.62,
              ),
              itemCount: 2,
              itemBuilder: (_, i) => ProductCard(
                key: Key('offers_combo_${i}_card'),
                product: DemoProducts.all[i + 6],
                customBadge: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'COMBO',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 9,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  final String value;
  final String label;
  const _Countdown({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.mono.copyWith(
              fontSize: 16,
              color: AppColors.textOnPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 8,
              color: AppColors.textOnPrimary.withOpacity(0.6),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponRow extends StatelessWidget {
  final _Coupon c;
  const _CouponRow({super.key, required this.c});
  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 90,
                color: c.tint,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_offer_outlined, color: c.accent, size: 22),
                    const SizedBox(height: 6),
                    Text(
                      c.off,
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 12,
                        color: c.accent,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.code,
                        style: AppTextStyles.labelLg.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.desc,
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            c.expires,
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 10.5,
                            ),
                          ),
                          const Spacer(),
                          Material(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: InkWell(
                              key: Key('offers_${c.code.toLowerCase()}_apply_btn'),
                              onTap: () {},
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Container(
                                height: 26,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Apply',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textOnPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../cart/data/coupon_repository.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../products/presentation/providers/products_providers.dart';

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

const _couponPalette = <(Color, Color)>[
  (AppColors.accentSurface, AppColors.accent),
  (AppColors.tintMint, AppColors.success),
  (AppColors.primarySurface, AppColors.primary),
  (AppColors.tintRose, AppColors.error),
];

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Maps a backend [AvailableCoupon] into the visual [_Coupon] card model.
_Coupon _toDisplayCoupon(AvailableCoupon c, int index) {
  final pal = _couponPalette[index % _couponPalette.length];
  String off;
  if (c.type == 'percentage' && c.value != null) {
    off = '${c.value!.toStringAsFixed(0)}% off';
  } else if (c.type == 'flat' && c.value != null) {
    off = 'Flat ₹${c.value!.toStringAsFixed(0)} off';
  } else {
    off = 'Offer';
  }
  final expires = c.expiresAt != null
      ? 'Expires ${c.expiresAt!.day} ${_months[c.expiresAt!.month - 1]}'
      : '';
  return _Coupon(
    code: c.code,
    off: off,
    desc: (c.description?.isNotEmpty ?? false) ? c.description! : c.title,
    expires: expires,
    tint: pal.$1,
    accent: pal.$2,
  );
}

class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  Future<void> _applyCoupon(
    BuildContext context,
    WidgetRef ref,
    String code,
  ) async {
    final res = await ref.read(cartProvider.notifier).applyCoupon(code);
    if (!context.mounted) return;
    res.fold(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            content: Text(
              failure.message,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
      (_) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              content: Text(
                'Coupon $code applied',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          );
        context.go(AppRoutes.cart);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A coupon the customer has already used can't be applied again, so it
    // has no place under "Active Coupons".
    final couponsAsync = ref
        .watch(availableCouponsProvider)
        .whenData((all) => all.where((c) => !c.isUsed).toList());
    final collections = ref.watch(homeCollectionsProvider);
    final loadingCombos = collections.isLoading;
    final List<Product> combos = () {
      final list = collections.valueOrNull;
      if (list == null || list.isEmpty) return const <Product>[];
      for (final c in list) {
        if (c.key == 'back_to_school') return c.products;
      }
      return list.first.products;
    }();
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
          couponsAsync.maybeWhen(
            data: (coupons) => coupons.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HhSectionHeader(
                        title: 'Active Coupons',
                        actionLabel: null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          children: [
                            for (var ci = 0; ci < coupons.length; ci++) ...[
                              _CouponRow(
                                key: Key('offers_coupon_${ci}_row'),
                                c: _toDisplayCoupon(coupons[ci], ci),
                                onApply: () => _applyCoupon(
                                  context,
                                  ref,
                                  coupons[ci].code,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm + 2),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
            orElse: () => const SizedBox.shrink(),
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
              itemCount: loadingCombos && combos.isEmpty ? 2 : combos.length,
              itemBuilder: (_, i) {
                if (loadingCombos && combos.isEmpty) {
                  return const HhShimmerBox(
                    height: double.infinity,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppRadius.lg),
                    ),
                  );
                }
                final p = combos[i];
                return ProductCard(
                  key: Key('offers_combo_${i}_card'),
                  product: p,
                  onTap: () => context.push('${AppRoutes.product}/${p.id}'),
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
                );
              },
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
  final VoidCallback? onApply;
  const _CouponRow({super.key, required this.c, this.onApply});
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
                              key: Key(
                                'offers_${c.code.toLowerCase()}_apply_btn',
                              ),
                              onTap: onApply,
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

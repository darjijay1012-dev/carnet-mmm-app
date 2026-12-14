import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/data/coupon_repository.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/widgets/coupon_ticket.dart';
import '../../../products/domain/product_models.dart';
import '../../../products/presentation/providers/products_providers.dart';

/// What a coupon card shows, derived from the backend [AvailableCoupon].
class _Coupon {
  final String code;
  final String headline;
  final String desc;
  final String expires;
  final String? reason;
  const _Coupon({
    required this.code,
    required this.headline,
    required this.desc,
    required this.expires,
    this.reason,
  });
}

/// Maps a backend [AvailableCoupon] into the visual [_Coupon] card model.
_Coupon _toDisplayCoupon(AvailableCoupon c) {
  final String headline;
  if (c.type == 'percentage' && c.value != null) {
    headline = '${c.value!.toStringAsFixed(0)}% off';
  } else if (c.type == 'flat' && c.value != null) {
    headline = 'Flat ${CurrencyFormatter.format(c.value!)} off';
  } else {
    headline = c.title;
  }
  final description = c.description?.trim() ?? '';
  final desc = description.isNotEmpty
      ? description
      : (c.title == headline ? '' : c.title);
  return _Coupon(
    code: c.code,
    headline: headline,
    desc: desc,
    expires: c.expiresAt != null
        ? 'Expires ${DateFormat('d MMM').format(c.expiresAt!)}'
        : '',
    reason: c.status == CouponStatus.locked ? c.reason : null,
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
    // has no place under "Active coupons".
    final couponsAsync = ref
        .watch(availableCouponsProvider)
        .whenData((all) => all.where((c) => !c.isUsed).toList());
    final collections = ref.watch(homeCollectionsProvider);
    final loadingCombos = collections.isLoading;
    final ProductCollection? deals = () {
      final list = collections.valueOrNull;
      if (list == null || list.isEmpty) return null;
      for (final c in list) {
        if (c.key == 'back_to_school') return c;
      }
      return list.first;
    }();
    final List<Product> combos = deals?.products ?? const <Product>[];
    final coupons = couponsAsync.valueOrNull ?? const <AvailableCoupon>[];
    final loadingCoupons = couponsAsync.isLoading && !couponsAsync.hasValue;
    final dealsLoading = loadingCombos && combos.isEmpty;
    final nothing =
        coupons.isEmpty && !loadingCoupons && combos.isEmpty && !dealsLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(title: 'Offers & deals'),
      body: nothing
          ? const HhEmptyView(
              icon: Icons.local_offer_outlined,
              title: 'No offers right now',
              message: 'New coupons and deals will show up here.',
            )
          : RevealScope(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
                ),
                children: [
                  if (loadingCoupons || coupons.isNotEmpty) ...[
                    const HhSectionHeader(
                      title: 'Active coupons',
                      actionLabel: null,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.sm,
                        AppSpacing.gutter,
                        AppSpacing.md,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      child: Column(
                        children: [
                          if (loadingCoupons)
                            for (var i = 0; i < 2; i++)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: HhShimmerBox(
                                  height: 124,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.xl,
                                  ),
                                ),
                              )
                          else
                            for (var ci = 0; ci < coupons.length; ci++)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: Reveal(
                                  index: math.min(ci, 8),
                                  child: _CouponRow(
                                    key: Key('offers_coupon_${ci}_row'),
                                    c: _toDisplayCoupon(coupons[ci]),
                                    onApply: () => _applyCoupon(
                                      context,
                                      ref,
                                      coupons[ci].code,
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                  if (dealsLoading || combos.isNotEmpty) ...[
                    HhSectionHeader(
                      title: (deals?.title.trim().isNotEmpty ?? false)
                          ? deals!.title.trim()
                          : 'Deals',
                      actionLabel: null,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        coupons.isEmpty && !loadingCoupons
                            ? AppSpacing.sm
                            : AppSpacing.xxl,
                        AppSpacing.gutter,
                        AppSpacing.md,
                      ),
                    ),
                    _DealsGrid(
                      loading: dealsLoading,
                      products: combos,
                      itemBuilder: (i, p) => ProductCard(
                        key: Key('offers_combo_${i}_card'),
                        product: p,
                        onTap: () =>
                            context.push('${AppRoutes.product}/${p.id}'),
                      ),
                    ),
                  ],
                ],
              ),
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
    return CouponTicket(
      footer: Row(
        children: [
          Expanded(
            child: Text(
              c.expires,
              style: AppTextStyles.bodySm,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            key: Key('offers_${c.code.toLowerCase()}_apply_btn'),
            onPressed: onApply,
            style: TextButton.styleFrom(
              minimumSize: const Size(64, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
            child: Text(
              'Apply',
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CouponCodePill(code: c.code),
          const SizedBox(height: AppSpacing.md),
          Text(c.headline, style: AppTextStyles.titleMd.copyWith(fontSize: 15)),
          if (c.desc.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(c.desc, style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
          ],
          if (c.reason != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: AppColors.accentDark,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    c.reason!,
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.accentDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Two-column grid (more on wide screens) of square-photo product cards, or
/// their skeletons while the collection loads.
class _DealsGrid extends StatelessWidget {
  final bool loading;
  final List<Product> products;
  final Widget Function(int index, Product product) itemBuilder;

  const _DealsGrid({
    required this.loading,
    required this.products,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.gridColumns(context);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final itemW =
            (c.maxWidth - AppSpacing.gutter * 2 - gap * (cols - 1)) / cols;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: gap,
            mainAxisSpacing: AppSpacing.lg,
            mainAxisExtent: itemW + 112,
          ),
          itemCount: loading ? cols * 2 : products.length,
          itemBuilder: (_, i) {
            if (loading) return _CardSkeleton(size: itemW);
            return Reveal(
              index: math.min(i + 2, 8),
              child: itemBuilder(i, products[i]),
            );
          },
        );
      },
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  final double size;
  const _CardSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HhShimmerBox(
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        ),
        const SizedBox(height: 12),
        const HhShimmerBox(width: 60, height: 10),
        const SizedBox(height: 8),
        const HhShimmerBox(width: double.infinity, height: 12),
        const SizedBox(height: 10),
        const HhShimmerBox(width: 70, height: 16),
      ],
    );
  }
}

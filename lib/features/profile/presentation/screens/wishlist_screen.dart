import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  Future<void> _moveAll(BuildContext context, WidgetRef ref) async {
    final res = await ref.read(wishlistProvider.notifier).moveAllToCart();
    if (!context.mounted) return;
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        // The server cart changed; the kept-alive cart (and badge) must reload.
        ref.invalidate(cartProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wishlist moved to cart')),
        );
        context.go(AppRoutes.cart);
      },
    );
  }

  Future<void> _toggle(WidgetRef ref, String productId) async {
    await ref.read(wishlistProvider.notifier).remove(productId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishAsync = ref.watch(wishlistProvider);
    final items = wishAsync.valueOrNull;
    final hasItems = items != null && items.isNotEmpty;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: HhAppBar(
        title: 'Wishlist',
        subtitle: items == null
            ? null
            : '${items.length} ${items.length == 1 ? 'item' : 'items'}',
      ),
      bottomNavigationBar: hasItems
          ? HhStickyBar(
              child: AppButton(
                key: const Key('wishlist_add_all_to_cart_btn'),
                label: 'Move all to cart',
                variant: AppButtonVariant.secondary,
                leadingIcon: const Icon(Icons.shopping_bag_outlined),
                onTap: () => _moveAll(context, ref),
              ),
            )
          : null,
      body: AsyncStateView<List<Product>>(
        value: wishAsync,
        onRetry: () => ref.read(wishlistProvider.notifier).refresh(),
        isEmpty: (l) => l.isEmpty,
        emptyIcon: Icons.favorite_border_rounded,
        emptyTitle: 'Your wishlist is empty',
        emptyMessage: 'Save items you love so you can find them quickly later.',
        emptyAction: AppButton(
          label: 'Browse products',
          fullWidth: false,
          size: AppButtonSize.medium,
          onTap: () => context.go(AppRoutes.home),
        ),
        loading: (_) => _WishGrid(
          itemCount: 4,
          bottomPadding: bottomPad + AppSpacing.xxl,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (_, size) => _CardSkeleton(size: size),
        ),
        data: (products) => RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => ref.read(wishlistProvider.notifier).refresh(),
          child: RevealScope(
            child: _WishGrid(
              itemCount: products.length,
              // Clear the sticky "Move all to cart" bar.
              bottomPadding: bottomPad + 96,
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (i, _) {
                final p = products[i];
                return Reveal(
                  index: math.min(i, 8),
                  child: ProductCard(
                    product: p,
                    isWishlisted: true,
                    onToggleWishlist: () => _toggle(ref, p.id),
                    onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Two columns (more on wide screens) sized like the Home grid: a square
/// photo plus the details beneath it.
class _WishGrid extends StatelessWidget {
  final int itemCount;
  final double bottomPadding;
  final ScrollPhysics physics;
  final Widget Function(int index, double itemWidth) itemBuilder;

  const _WishGrid({
    required this.itemCount,
    required this.bottomPadding,
    required this.physics,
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
          physics: physics,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            bottomPadding,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: gap,
            mainAxisSpacing: AppSpacing.lg,
            mainAxisExtent: itemW + 112,
          ),
          itemCount: itemCount,
          itemBuilder: (_, i) => itemBuilder(i, itemW),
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

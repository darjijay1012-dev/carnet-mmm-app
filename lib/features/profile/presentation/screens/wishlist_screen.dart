import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/product_card.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Wishlist'),
              TextSpan(
                text: wishAsync.maybeWhen(
                  data: (l) => ' · ${l.length} items',
                  orElse: () => '',
                ),
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textTertiary, fontSize: 13),
              ),
            ],
            style: AppTextStyles.titleLg.copyWith(fontSize: 16),
          ),
        ),
        actions: [
          wishAsync.maybeWhen(
            data: (l) => l.isNotEmpty
                ? TextButton(
                    key: const Key('wishlist_add_all_to_cart_btn'),
                    onPressed: () => _moveAll(context, ref),
                    child: Text(
                      'Add All to Cart',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 12,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: AsyncStateView<List<Product>>(
        value: wishAsync,
        onRetry: () => ref.read(wishlistProvider.notifier).refresh(),
        isEmpty: (l) => l.isEmpty,
        emptyIcon: Icons.favorite_border_rounded,
        emptyTitle: 'Wishlist is empty',
        emptyMessage: 'Save items you love so you can find them quickly later.',
        emptyAction: AppButton(
          label: 'Browse Products',
          fullWidth: false,
          onTap: () => context.go(AppRoutes.home),
        ),
        loading: (_) => GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.62,
          ),
          itemCount: 4,
          itemBuilder: (_, __) => const HhShimmerBox(height: 280),
        ),
        data: (products) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(wishlistProvider.notifier).refresh(),
          child: GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.62,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) {
              final p = products[i];
              return ProductCard(
                product: p,
                isWishlisted: true,
                onToggleWishlist: () => _toggle(ref, p.id),
                onTap: () => context.push('${AppRoutes.product}/${p.id}'),
              );
            },
          ),
        ),
      ),
    );
  }
}

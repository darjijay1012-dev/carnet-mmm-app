import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/product_card.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late final Set<String> _wishlist =
      DemoProducts.all.map((p) => p.id).toSet();

  void _remove(String id) => setState(() => _wishlist.remove(id));

  @override
  Widget build(BuildContext context) {
    final products =
        DemoProducts.all.where((p) => _wishlist.contains(p.id)).toList();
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
                text: ' · ${products.length} items',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textTertiary, fontSize: 13),
              ),
            ],
            style: AppTextStyles.titleLg.copyWith(fontSize: 16),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Text(
              'Add All to Cart',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12,
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: GridView.builder(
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
            onToggleWishlist: () => _remove(p.id),
            onTap: () => context.push('${AppRoutes.product}/${p.id}'),
          );
        },
      ),
    );
  }
}

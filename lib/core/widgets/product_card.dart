import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency_formatter.dart';
import 'hh_product_placeholder.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onToggleWishlist;
  final bool isWishlisted;
  final Widget? customBadge;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onToggleWishlist,
    this.isWishlisted = false,
    this.customBadge,
  });

  bool get _outOfStock => product.stock == 0;
  bool get _hasDiscount => product.mrp > product.salePrice;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A1C2951),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: LayoutBuilder(
              builder: (context, c) {
                // Image takes a fraction of card height instead of 1:1 aspect,
                // so content always fits inside the available card height.
                final imageHeight = (c.maxHeight * 0.52).clamp(80.0, 220.0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: imageHeight,
                      child: HhProductPlaceholder(
                        label: product.imageLabel,
                        variant: product.imageVariant,
                        imageUrl: product.imageUrl,
                        assetPath: product.assetPath,
                        borderRadius: BorderRadius.zero,
                        labelFontSize: 9,
                        topLeft: _buildBadge(),
                        topRight: _WishlistButton(
                          isWishlisted: isWishlisted,
                          onTap: onToggleWishlist,
                        ),
                        overlay: _outOfStock ? _outOfStockOverlay() : null,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  product.brand.toUpperCase(),
                                  style: AppTextStyles.bodySm.copyWith(
                                    fontSize: 10,
                                    color: AppColors.textTertiary,
                                    letterSpacing: 0.3,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  product.name,
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                    height: 1.25,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      CurrencyFormatter.format(product.salePrice),
                                      style: AppTextStyles.priceMd
                                          .copyWith(fontSize: 14),
                                    ),
                                    if (_hasDiscount) ...[
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          CurrencyFormatter.format(product.mrp),
                                          style: AppTextStyles.priceStrikethrough
                                              .copyWith(fontSize: 10.5),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    // Only a rating that reviews back up; a
                                    // bare average with no reviews (seeded or
                                    // imported data) reads as made up.
                                    if (product.reviewCount > 0) ...[
                                      const Icon(Icons.star_rounded,
                                          size: 12, color: AppColors.accent),
                                      const SizedBox(width: 2),
                                      Text(
                                        product.rating.toStringAsFixed(1),
                                        style: AppTextStyles.labelMd.copyWith(
                                          fontSize: 10.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    _AddSmallButton(
                                      onTap: _outOfStock ? null : onAddToCart,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildBadge() {
    if (customBadge != null) return customBadge;
    final children = <Widget>[];
    if (product.isNew) {
      children.add(const _Badge(
          label: 'NEW',
          bg: AppColors.success,
          fg: AppColors.textOnPrimary));
    }
    if (_hasDiscount) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 4));
      children.add(_Badge(
        label: '${product.discountPercent}% OFF',
        bg: AppColors.accent,
        fg: AppColors.textPrimary,
      ));
    }
    if (children.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _outOfStockOverlay() {
    return Container(
      color: AppColors.overlay30,
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Text('Out of stock',
            style: AppTextStyles.labelMd.copyWith(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _Badge({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          color: fg,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _WishlistButton extends StatelessWidget {
  final bool isWishlisted;
  final VoidCallback? onTap;
  const _WishlistButton({required this.isWishlisted, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withOpacity(0.95),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            isWishlisted ? Icons.favorite : Icons.favorite_border,
            size: 15,
            color: isWishlisted ? AppColors.error : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AddSmallButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _AddSmallButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? AppColors.primary : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Text(
            'Add',
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 10.5,
              color: enabled ? AppColors.textOnPrimary : AppColors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency_formatter.dart';
import 'glass.dart';
import 'hh_product_placeholder.dart';

/// Catalogue card: the photo on its own white tile, with the details set
/// directly on the canvas beneath it — brand, name, price, and a round quick
/// add button.
///
/// Sizes itself to whatever box the grid or row gives it: the photo is square
/// when there is room and gives up height to the text when there isn't.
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

  /// Height of everything under the photo.
  static const double _detailsHeight = 104;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${product.brand} ${product.name}',
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.97,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final imageH = c.hasBoundedHeight
                ? math.max(64.0, math.min(w, c.maxHeight - _detailsHeight))
                : w;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: imageH,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg + 2),
                      border: Border.all(color: AppColors.divider.withValues(alpha: 0.7)),
                    ),
                    child: HhProductPlaceholder(
                      label: product.imageLabel,
                      variant: product.imageVariant,
                      imageUrl: product.imageUrl,
                      assetPath: product.assetPath,
                      borderRadius: BorderRadius.circular(AppRadius.lg + 1),
                      topLeft: _buildBadge(),
                      topRight: onToggleWishlist == null
                          ? null
                          : _WishlistButton(
                              isWishlisted: isWishlisted,
                              onTap: onToggleWishlist,
                            ),
                      overlay: _outOfStock ? const _OutOfStockOverlay() : null,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _Details(
                  product: product,
                  hasDiscount: _hasDiscount,
                  onAdd: onAddToCart == null || _outOfStock ? null : onAddToCart,
                  showAdd: onAddToCart != null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget? _buildBadge() {
    if (customBadge != null) return customBadge;
    final children = <Widget>[];
    if (_hasDiscount) {
      children.add(_Badge(
        label: '−${product.discountPercent}%',
        bg: AppColors.accent,
        fg: AppColors.textOnAccent,
      ));
    }
    if (product.isNew) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 4));
      children.add(const _Badge(
        label: 'NEW',
        bg: AppColors.primary,
        fg: AppColors.textOnPrimary,
      ));
    }
    if (children.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class _Details extends StatelessWidget {
  final Product product;
  final bool hasDiscount;
  final VoidCallback? onAdd;
  final bool showAdd;
  const _Details({
    required this.product,
    required this.hasDiscount,
    required this.onAdd,
    required this.showAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.brand.toUpperCase(),
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Only a rating that reviews back up; a bare average with no
              // reviews (seeded or imported data) reads as made up.
              if (product.reviewCount > 0) ...[
                const Icon(Icons.star_rounded, size: 12, color: AppColors.accent),
                const SizedBox(width: 2),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 33,
            child: Text(
              product.name,
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 34,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 5,
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Text(
                        CurrencyFormatter.format(product.salePrice),
                        style: AppTextStyles.priceMd.copyWith(fontSize: 15),
                      ),
                      if (hasDiscount)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 1.5),
                          child: Text(
                            CurrencyFormatter.format(product.mrp),
                            style: AppTextStyles.priceStrikethrough
                                .copyWith(fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
                if (showAdd) _AddButton(onTap: onAdd),
              ],
            ),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _OutOfStockOverlay extends StatelessWidget {
  const _OutOfStockOverlay();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface.withValues(alpha: 0.5),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Glass(
            borderRadius: BorderRadius.circular(AppRadius.full),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Text(
              'Out of stock',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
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
    return Semantics(
      button: true,
      label: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
      child: PressableScale(
        pressedScale: 0.85,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        child: Glass(
          blur: 12,
          color: AppColors.glassFillStrong,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.base,
                switchInCurve: AppMotion.spring,
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Icon(
                  isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isWishlisted),
                  size: 15,
                  color: isWishlisted ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _AddButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: 'Add to cart',
      child: PressableScale(
        pressedScale: 0.86,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        child: AnimatedContainer(
          duration: AppMotion.base,
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: enabled ? AppColors.primary : AppColors.surfaceVariant,
            shape: BoxShape.circle,
            boxShadow: enabled
                ? const [
                    BoxShadow(
                      color: Color(0x3D1C2951),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                      spreadRadius: -3,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            Icons.add_rounded,
            size: 18,
            color: enabled ? AppColors.textOnPrimary : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

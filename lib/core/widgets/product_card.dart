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

/// The Hero tag a product photo flies under from a grid into its page.
String productHeroTag(String productId) => 'product-photo-$productId';

/// Catalogue card: the photo on its own paper tile — a frosted heart in one
/// corner, quick add in the other — with brand, name and price set quietly
/// on the canvas beneath. No card chrome: the photo is the card.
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

  /// Lets the photo fly into the product page. Only pass this where each
  /// product appears once on screen (Hero tags must be unique per route).
  final bool hero;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onToggleWishlist,
    this.isWishlisted = false,
    this.customBadge,
    this.hero = false,
  });

  bool get _outOfStock => product.stock == 0;
  bool get _hasDiscount => product.mrp > product.salePrice;

  /// Height of everything under the photo.
  static const double _detailsHeight = 92;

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
            Widget photo = HhProductPlaceholder(
              label: product.imageLabel,
              variant: product.imageVariant,
              imageUrl: product.imageUrl,
              assetPath: product.assetPath,
              borderRadius: BorderRadius.circular(AppRadius.lg + 2),
            );
            if (hero) {
              photo = Hero(
                tag: productHeroTag(product.id),
                transitionOnUserGestures: true,
                child: photo,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: imageH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      photo,
                      if (_outOfStock) const _OutOfStockOverlay(),
                      if (_buildBadge() case final badge?)
                        Positioned(top: 8, left: 8, child: badge),
                      if (onToggleWishlist != null)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: _WishlistButton(
                            isWishlisted: isWishlisted,
                            onTap: onToggleWishlist,
                          ),
                        ),
                      if (onAddToCart != null && !_outOfStock)
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: _AddButton(onTap: onAddToCart),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _Details(product: product, hasDiscount: _hasDiscount),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget? _buildBadge() {
    if (customBadge != null) return customBadge;
    if (_outOfStock) return null;
    if (_hasDiscount) {
      return _Badge(
        label: '−${product.discountPercent}%',
        bg: AppColors.surface,
        fg: AppColors.accentDark,
      );
    }
    if (product.isNew) {
      return const _Badge(
        label: 'NEW',
        bg: AppColors.primary,
        fg: AppColors.textOnPrimary,
      );
    }
    return null;
  }
}

class _Details extends StatelessWidget {
  final Product product;
  final bool hasDiscount;
  const _Details({required this.product, required this.hasDiscount});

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
                    letterSpacing: 0.7,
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
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 32,
            child: Text(
              product.name,
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.28,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    CurrencyFormatter.format(product.salePrice),
                    style: AppTextStyles.priceMd.copyWith(fontSize: 14.5),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                  ),
                ),
                if (hasDiscount) ...[
                  const SizedBox(width: 5),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 1.5),
                      child: Text(
                        CurrencyFormatter.format(product.mrp),
                        style: AppTextStyles.priceStrikethrough
                            .copyWith(fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ),
                ],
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xs - 2),
        boxShadow: const [
          BoxShadow(color: Color(0x0F1C2951), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          height: 1.1,
        ),
      ),
    );
  }
}

class _OutOfStockOverlay extends StatelessWidget {
  const _OutOfStockOverlay();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg + 2),
      child: ColoredBox(
        color: AppColors.background.withValues(alpha: 0.55),
        child: Align(
          alignment: Alignment.bottomLeft,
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
        pressedScale: 0.82,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        // A bigger hit area than the visible circle.
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Glass(
            blur: 12,
            color: AppColors.glassFillStrong,
            borderRadius: BorderRadius.circular(AppRadius.full),
            shadow: const [
              BoxShadow(
                color: Color(0x141C2951),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
            child: SizedBox(
              width: 30,
              height: 30,
              child: Center(
                child: AnimatedSwitcher(
                  duration: AppMotion.base,
                  switchInCurve: AppMotion.spring,
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: Tween<double>(begin: 0.3, end: 1).animate(a),
                    child: child,
                  ),
                  child: Icon(
                    isWishlisted
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(isWishlisted),
                    size: 15,
                    color:
                        isWishlisted ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick add: a small ink disc on the photo. Pressing it gives a brief tick
/// so the add is acknowledged right where the thumb is.
class _AddButton extends StatefulWidget {
  final VoidCallback? onTap;
  const _AddButton({this.onTap});

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _ticked = false;

  void _tap() {
    HapticFeedback.lightImpact();
    widget.onTap?.call();
    setState(() => _ticked = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _ticked = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add to cart',
      child: PressableScale(
        pressedScale: 0.84,
        onTap: widget.onTap == null ? null : _tap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: AppMotion.base,
            curve: AppMotion.emphasized,
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _ticked ? AppColors.success : AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x401C2951),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                  spreadRadius: -3,
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.spring,
              transitionBuilder: (child, a) => ScaleTransition(
                scale: a,
                child: RotationTransition(
                  turns: Tween<double>(begin: -0.12, end: 0).animate(a),
                  child: child,
                ),
              ),
              child: Icon(
                _ticked ? Icons.check_rounded : Icons.add_rounded,
                key: ValueKey(_ticked),
                size: 17,
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

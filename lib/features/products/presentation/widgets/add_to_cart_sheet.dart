import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/product.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

/// Bottom sheet for adding a product to the cart. The variant (if any) is
/// chosen on the product-detail screen and passed in here; this sheet only
/// confirms the quantity and performs the real add (server cart when signed
/// in, local Hive guest cart otherwise).
class AddToCartSheet extends ConsumerStatefulWidget {
  final Product product;
  final String? variantId;
  final String? variantLabel;
  final num? unitPrice;

  /// Stock of the selected variant. The product's own stock is used only
  /// when there is no variant; using it for a variant let the customer pick
  /// more than the variant has and then fail on the server.
  final int? stock;
  final int initialQty;

  const AddToCartSheet({
    super.key,
    required this.product,
    this.variantId,
    this.variantLabel,
    this.unitPrice,
    this.stock,
    this.initialQty = 1,
  });

  @override
  ConsumerState<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends ConsumerState<AddToCartSheet> {
  late int _qty = widget.initialQty.clamp(1, _maxQty);
  bool _isAdding = false;

  num get _unitPrice => widget.unitPrice ?? widget.product.salePrice;

  int get _stock => widget.stock ?? widget.product.stock;

  int get _maxQty => _stock > 0 ? _stock : 1;

  Future<void> _add() async {
    if (_isAdding) return;
    setState(() => _isAdding = true);
    final res = await ref
        .read(cartProvider.notifier)
        .addProduct(
          widget.product,
          variantId: widget.variantId,
          variantLabel: widget.variantLabel,
          unitPrice: widget.unitPrice,
          qty: _qty,
        );
    if (!mounted) return;
    setState(() => _isAdding = false);
    res.fold(
      (failure) {
        ScaffoldMessenger.of(context)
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
          );
      },
      (_) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              content: Text(
                '${widget.product.name} added to cart',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final outOfStock = _stock <= 0;
    final hasDiscount = p.mrp > _unitPrice;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SheetHandle(),
                const SizedBox(height: AppSpacing.md),
                // Product
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: HhProductPlaceholder(
                        label: p.imageLabel,
                        variant: p.imageVariant,
                        assetPath: p.assetPath,
                        imageUrl: p.imageUrl,
                        width: 64,
                        height: 64,
                        borderRadius: BorderRadius.circular(AppRadius.md - 1),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.brand.toUpperCase(),
                            style: AppTextStyles.eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.name,
                            style: AppTextStyles.labelLg,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xs + 2),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              Text(
                                CurrencyFormatter.format(_unitPrice),
                                style: AppTextStyles.priceMd,
                              ),
                              if (hasDiscount)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 1),
                                  child: Text(
                                    CurrencyFormatter.format(p.mrp),
                                    style: AppTextStyles.priceStrikethrough
                                        .copyWith(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                // Choice: variant and quantity.
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Column(
                    children: [
                      if (widget.variantLabel != null) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md + 2,
                            AppSpacing.lg,
                            AppSpacing.md + 2,
                          ),
                          child: Row(
                            children: [
                              Text('Type', style: AppTextStyles.bodyMd),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  widget.variantLabel!,
                                  textAlign: TextAlign.right,
                                  style: AppTextStyles.labelLg,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Divider(height: 1),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Quantity',
                                    style: AppTextStyles.labelLg,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    outOfStock
                                        ? 'Out of stock'
                                        : '$_stock in stock',
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: outOfStock
                                          ? AppColors.error
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            HhStepper(
                              value: _qty,
                              size: 38,
                              onIncrement: () => setState(
                                () => _qty = (_qty + 1).clamp(1, _maxQty),
                              ),
                              onDecrement: () => setState(
                                () => _qty = (_qty - 1).clamp(1, _maxQty),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                // Total
                Row(
                  children: [
                    Text('Total', style: AppTextStyles.bodyMd),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: AppMotion.base,
                      switchInCurve: AppMotion.emphasized,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.35),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                      child: Text(
                        CurrencyFormatter.format(_unitPrice * _qty),
                        key: ValueKey(_qty),
                        style: AppTextStyles.priceLg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  key: const Key('add_to_cart_sheet_confirm_btn'),
                  label: outOfStock ? 'Out of stock' : 'Add to cart',
                  leadingIcon: outOfStock
                      ? null
                      : const Icon(Icons.shopping_bag_outlined),
                  isLoading: _isAdding,
                  onTap: outOfStock ? null : _add,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: 'Continue shopping',
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.medium,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/product.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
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
    final res = await ref.read(cartProvider.notifier).addProduct(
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
          ..showSnackBar(SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            content: Text(
              failure.message,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textOnPrimary),
            ),
          ));
      },
      (_) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            content: Text(
              '${widget.product.name} added to cart',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textOnPrimary),
            ),
          ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final outOfStock = _stock <= 0;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.stroke,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                HhProductPlaceholder(
                  label: p.imageLabel,
                  variant: p.imageVariant,
                  assetPath: p.assetPath,
                  imageUrl: p.imageUrl,
                  width: 72,
                  height: 72,
                  labelFontSize: 8,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.brand.toUpperCase(),
                        style: AppTextStyles.bodySm.copyWith(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(p.name,
                          style: AppTextStyles.labelMd.copyWith(
                              fontSize: 14, height: 1.3)),
                      if (widget.variantLabel != null) ...[
                        const SizedBox(height: 2),
                        Text(widget.variantLabel!,
                            style: AppTextStyles.bodySm.copyWith(fontSize: 12)),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(_unitPrice),
                        style: AppTextStyles.priceMd,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quantity',
                        style: AppTextStyles.labelMd.copyWith(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      outOfStock ? 'Out of stock' : '$_stock in stock',
                      style: AppTextStyles.bodySm.copyWith(
                        fontSize: 11,
                        color: outOfStock ? AppColors.error : null,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                HhStepper(
                  value: _qty,
                  onIncrement: () =>
                      setState(() => _qty = (_qty + 1).clamp(1, _maxQty)),
                  onDecrement: () =>
                      setState(() => _qty = (_qty - 1).clamp(1, _maxQty)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('Total',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 14)),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(_unitPrice * _qty),
                  style: AppTextStyles.displayMd
                      .copyWith(fontSize: 22, letterSpacing: -0.5),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              key: const Key('add_to_cart_sheet_confirm_btn'),
              label: 'Add to Cart',
              isLoading: _isAdding,
              onTap: outOfStock ? null : _add,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Continue Shopping',
              variant: AppButtonVariant.secondary,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

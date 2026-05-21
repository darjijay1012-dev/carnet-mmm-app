import 'package:flutter/material.dart';

import '../../../../core/models/product.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';

class AddToCartSheet extends StatefulWidget {
  final Product product;
  const AddToCartSheet({super.key, required this.product});

  @override
  State<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<AddToCartSheet> {
  String _size = 'A5';
  int _qty = 2;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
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
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(p.salePrice),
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
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Select Size',
                  style: AppTextStyles.labelMd.copyWith(
                      fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Row(
              children: [
                for (final s in ['A4', 'A5', 'A6'])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: HhChip(
                      label: s,
                      variant: _size == s
                          ? HhChipVariant.active
                          : HhChipVariant.outline,
                      height: 36,
                      onTap: () => setState(() => _size = s),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quantity',
                        style: AppTextStyles.labelMd.copyWith(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('${p.stock} in stock',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                  ],
                ),
                const Spacer(),
                HhStepper(
                  value: _qty,
                  onIncrement: () => setState(() => _qty++),
                  onDecrement: () =>
                      setState(() => _qty = (_qty - 1).clamp(1, 99)),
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
                    style:
                        AppTextStyles.bodyMd.copyWith(fontSize: 14)),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(p.salePrice * _qty),
                  style: AppTextStyles.displayMd
                      .copyWith(fontSize: 22, letterSpacing: -0.5),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Add to Cart',
              onTap: () => Navigator.of(context).pop(),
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

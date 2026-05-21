import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';

class _CartItem {
  final String brand;
  final String name;
  final String variant;
  int qty;
  final num price;
  final String imageLabel;
  final HhPlaceholderVariant imageVariant;
  final String? assetPath;
  _CartItem({
    required this.brand,
    required this.name,
    required this.variant,
    required this.qty,
    required this.price,
    required this.imageLabel,
    required this.imageVariant,
    this.assetPath,
  });
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<_CartItem> _items = [
    _CartItem(
      brand: 'Classmate',
      name: 'Spiral Notebook A5',
      variant: 'Single Line · A5',
      qty: 2,
      price: 170,
      imageLabel: 'NB A5',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: 'assets/images/products/notebook.jpg',
    ),
    _CartItem(
      brand: 'Reynolds',
      name: 'Ball Pen Pack',
      variant: 'Blue · Pack of 10',
      qty: 1,
      price: 140,
      imageLabel: 'PEN PACK',
      imageVariant: HhPlaceholderVariant.navy,
      assetPath: 'assets/images/products/ball_pen.jpg',
    ),
    _CartItem(
      brand: 'Camlin',
      name: 'Geometry Box',
      variant: '9-piece set',
      qty: 1,
      price: 220,
      imageLabel: 'GEOMETRY',
      imageVariant: HhPlaceholderVariant.cream,
      assetPath: 'assets/images/products/geometry_box.jpg',
    ),
    _CartItem(
      brand: 'Doms',
      name: 'Drawing Book A3',
      variant: '60 pages',
      qty: 1,
      price: 95,
      imageLabel: 'DRAWING',
      imageVariant: HhPlaceholderVariant.defaultPattern,
      assetPath: 'assets/images/products/sketch_pens.jpg',
    ),
  ];

  num get _subtotal => _items.fold<num>(0, (a, b) => a + b.price * b.qty);
  num get _delivery => 40;
  num get _coupon => 50;
  num get _total => _subtotal + _delivery - _coupon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'My Cart '),
              TextSpan(
                text: '(${_items.length} items)',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 14,
                ),
              ),
            ],
            style: AppTextStyles.titleLg,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  _CartTile(
                    item: _items[i],
                    onInc: () => setState(() => _items[i].qty++),
                    onDec: () => setState(
                        () => _items[i].qty = (_items[i].qty - 1).clamp(1, 99)),
                  ),
                  if (i < _items.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                _CouponRow(),
                const SizedBox(height: AppSpacing.md),
                _PriceCard(
                  subtotal: _subtotal,
                  delivery: _delivery,
                  coupon: _coupon,
                  total: _total,
                ),
              ],
            ),
          ),
          _BottomBar(
            total: _total,
            onCheckout: () => context.push(AppRoutes.addressSelect),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  final _CartItem item;
  final VoidCallback onInc;
  final VoidCallback onDec;
  const _CartTile({
    required this.item,
    required this.onInc,
    required this.onDec,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          HhProductPlaceholder(
            label: item.imageLabel,
            variant: item.imageVariant,
            assetPath: item.assetPath,
            width: 76,
            height: 76,
            labelFontSize: 8,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.brand.toUpperCase(),
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 10.5,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.name,
                  style: AppTextStyles.labelMd.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.variant,
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.format(item.price * item.qty),
                      style: AppTextStyles.priceMd.copyWith(fontSize: 15),
                    ),
                    const Spacer(),
                    HhStepper(
                      value: item.qty,
                      size: 28,
                      onIncrement: onInc,
                      onDecrement: onDec,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      border: Border.all(color: AppColors.accent, width: 1),
      shadow: const [],
      onTap: () => context.push(AppRoutes.coupon),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: AppColors.accent,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Apply Coupon',
                  style: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
                ),
                Text(
                  '3 offers available for you',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final num subtotal;
  final num delivery;
  final num coupon;
  final num total;
  const _PriceCard({
    required this.subtotal,
    required this.delivery,
    required this.coupon,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row('Subtotal', CurrencyFormatter.format(subtotal)),
          _row('Delivery', CurrencyFormatter.format(delivery)),
          _row(
            'Coupon (BACK20)',
            '− ${CurrencyFormatter.format(coupon)}',
            color: AppColors.success,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(height: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Total',
                style: AppTextStyles.labelLg.copyWith(fontSize: 14),
              ),
              const Spacer(),
              Text(
                CurrencyFormatter.format(total),
                style: AppTextStyles.priceMd.copyWith(
                  fontSize: 18,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.successSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 14,
                  color: AppColors.success,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Estimated delivery: Tomorrow by 8 PM',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11.5,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(k, style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
            const Spacer(),
            Text(
              v,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 13,
                color: color ?? AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
}

class _BottomBar extends StatelessWidget {
  final num total;
  final VoidCallback onCheckout;
  const _BottomBar({required this.total, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11),
              ),
              Text(
                CurrencyFormatter.format(total),
                style: AppTextStyles.priceMd.copyWith(fontSize: 18),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppButton(
              label: 'Proceed to Checkout →',
              onTap: onCheckout,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_checkout_stepper.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethod = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Payment', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline_rounded,
                      size: 12, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('Secure Checkout',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Place Order — ₹615',
                onTap: () => context.push(
                  _selectedMethod == 0
                      ? AppRoutes.processing
                      : AppRoutes.codConfirm,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          const HhCheckoutStepper(activeIndex: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                HhCard(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'DELIVERING TO',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          Text('Change',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 12,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Salim Husain · Home',
                          style: AppTextStyles.labelMd
                              .copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        '12, Limdi Falia, Godhra – 389001, Gujarat',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                HhCard(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 100,
                            height: 40,
                            child: Stack(
                              children: [
                                for (var i = 0; i < 3; i++)
                                  Positioned(
                                    left: i * 30.0,
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: AppColors.surface,
                                            width: 2),
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.sm),
                                      ),
                                      child: HhProductPlaceholder(
                                        label: '${i + 1}',
                                        variant: i == 1
                                            ? HhPlaceholderVariant.cream
                                            : i == 2
                                                ? HhPlaceholderVariant.navy
                                                : HhPlaceholderVariant
                                                    .defaultPattern,
                                        labelFontSize: 6,
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.sm - 2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Text('+ 2 more items',
                              style: AppTextStyles.labelMd
                                  .copyWith(fontSize: 12)),
                          const Spacer(),
                          const Icon(Icons.expand_more_rounded,
                              size: 18, color: AppColors.textTertiary),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: Divider(height: 1),
                      ),
                      _line('Subtotal', '₹625'),
                      _line('Delivery', '₹40'),
                      _line('Coupon', '− ₹50', color: AppColors.success),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
                        child: Divider(height: 1),
                      ),
                      Row(
                        children: [
                          Text('Total',
                              style: AppTextStyles.labelLg.copyWith(fontSize: 14)),
                          const Spacer(),
                          Text('₹615',
                              style: AppTextStyles.priceMd.copyWith(fontSize: 17)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Select Payment Method',
                    style: AppTextStyles.titleMd.copyWith(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.sm + 2),
                _PaymentOption(
                  selected: _selectedMethod == 0,
                  onTap: () => setState(() => _selectedMethod = 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Online Payment',
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.successSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              'SECURE & FAST',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 9.5,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('UPI, Cards, Net Banking, Wallets',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5)),
                      const SizedBox(height: AppSpacing.sm + 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final m in ['UPI', 'VISA', 'Mastercard', 'RuPay', 'Paytm'])
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                m,
                                style: AppTextStyles.mono.copyWith(
                                  fontSize: 9,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                _PaymentOption(
                  selected: _selectedMethod == 1,
                  onTap: () => setState(() => _selectedMethod = 1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined,
                              size: 16, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text('Cash on Delivery',
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Pay ₹615 when your order arrives',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5)),
                      const SizedBox(height: 6),
                      Text('✓ Available for this order',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w500,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(k, style: AppTextStyles.bodyMd.copyWith(fontSize: 12.5)),
            const Spacer(),
            Text(v,
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 12.5,
                  color: color ?? AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      );
}

class _PaymentOption extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  const _PaymentOption({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      border: selected
          ? Border.all(color: AppColors.primary, width: 2)
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.stroke,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: child),
        ],
      ),
    );
  }
}

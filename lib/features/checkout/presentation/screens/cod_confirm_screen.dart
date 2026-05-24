import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../orders/domain/order_models.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

class CodConfirmScreen extends ConsumerWidget {
  final String orderId;
  const CodConfirmScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Order Confirmed', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                key: const Key('cod_confirm_track_btn'),
                label: 'Track My Order',
                onTap: () => context
                    .go('${AppRoutes.orderTracking}?orderId=$orderId'),
              ),
              const SizedBox(height: 4),
              TextButton(
                key: const Key('cod_confirm_continue_btn'),
                onPressed: () => context.go(AppRoutes.home),
                child: Text(
                  'Continue Shopping',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: AsyncStateView<OrderDetail>(
        value: orderAsync,
        onRetry: () =>
            ref.read(orderDetailProvider(orderId).notifier).refresh(),
        data: (order) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    size: 40, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Text(
                'COD Order Placed',
                style: AppTextStyles.titleLg.copyWith(fontSize: 20),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Order ID: ${order.orderNumber}',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            HhCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PAYMENT',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: 6),
                  Text(
                    'Cash on Delivery — pay ${CurrencyFormatter.format(order.total)} when your order arrives.',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('DELIVERING TO',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: 6),
                  Text(order.address.name,
                      style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    [
                      order.address.line1,
                      if (order.address.line2 != null) order.address.line2,
                      '${order.address.city} – ${order.address.pincode}',
                    ]
                        .whereType<String>()
                        .where((e) => e.isNotEmpty)
                        .join(', '),
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            HhCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              child: Column(
                children: [
                  _line('Subtotal',
                      CurrencyFormatter.format(order.subtotal)),
                  _line(
                    'Delivery',
                    order.delivery == 0
                        ? 'FREE'
                        : CurrencyFormatter.format(order.delivery),
                  ),
                  if (order.discount > 0)
                    _line('Discount',
                        '− ${CurrencyFormatter.format(order.discount)}',
                        color: AppColors.success),
                  const Divider(),
                  Row(
                    children: [
                      Text('Total',
                          style: AppTextStyles.labelLg
                              .copyWith(fontSize: 14)),
                      const Spacer(),
                      Text(CurrencyFormatter.format(order.total),
                          style: AppTextStyles.priceMd
                              .copyWith(fontSize: 17)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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

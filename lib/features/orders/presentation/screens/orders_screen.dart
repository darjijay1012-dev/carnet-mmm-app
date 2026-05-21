import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';

class _Order {
  final String id;
  final int items;
  final num total;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;
  final bool active;
  final String pay;
  const _Order(this.id, this.items, this.total, this.date, this.status,
      this.statusBg, this.statusColor, this.active, this.pay);
}

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _tab = 'All';
  static const _tabs = ['All', 'Active', 'Delivered', 'Cancelled', 'Returns'];

  static const _orders = [
    _Order('HH-028491', 4, 615, '15 May 2026', 'Out for Delivery',
        AppColors.accentSurface, AppColors.accent, true, 'Online'),
    _Order('HH-028412', 2, 240, '12 May 2026', 'Dispatched',
        AppColors.primarySurface, AppColors.primary, true, 'UPI'),
    _Order('HH-028201', 6, 890, '5 May 2026', 'Delivered',
        AppColors.successSurface, AppColors.success, false, 'COD'),
    _Order('HH-028012', 3, 420, '28 Apr 2026', 'Delivered',
        AppColors.successSurface, AppColors.success, false, 'Online'),
    _Order('HH-027892', 1, 85, '20 Apr 2026', 'Cancelled',
        AppColors.errorSurface, AppColors.error, false, 'UPI'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('My Orders', style: AppTextStyles.titleLg),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  for (final t in _tabs)
                    GestureDetector(
                      onTap: () => setState(() => _tab = t),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: _tab == t
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          t,
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: _tab == t
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                            fontWeight: _tab == t
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _orders.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm + 2),
              itemBuilder: (_, i) => _OrderCard(o: _orders[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final _Order o;
  const _OrderCard({required this.o});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      onTap: () => context.push('${AppRoutes.orderDetail}/${o.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                height: 40,
                child: Stack(
                  children: [
                    for (var i = 0; i < o.items.clamp(1, 4); i++)
                      Positioned(
                        left: i * 30.0,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.surface, width: 2),
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                          child: i == 3 && o.items > 3
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm - 2),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '+${o.items - 3}',
                                    style: AppTextStyles.labelMd.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              : HhProductPlaceholder(
                                  label: ['NB', 'PEN', 'GEO'][i % 3],
                                  variant: i == 1
                                      ? HhPlaceholderVariant.cream
                                      : i == 2
                                          ? HhPlaceholderVariant.navy
                                          : HhPlaceholderVariant.defaultPattern,
                                  labelFontSize: 6,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm - 2),
                                ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: o.statusBg,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  o.status,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: o.statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order #${o.id}',
                        style: AppTextStyles.labelMd
                            .copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      '${o.items} items · ₹${o.total} · ${o.pay}',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(o.date,
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: o.active ? 'Track Order' : 'View Details',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onTap: () => context.push(o.active
                      ? AppRoutes.orderTracking
                      : '${AppRoutes.orderDetail}/${o.id}'),
                ),
              ),
              if (o.status == 'Delivered') ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Reorder',
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.secondary,
                    onTap: () {},
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

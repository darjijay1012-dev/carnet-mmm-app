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
import '../widgets/cancel_modal.dart';
import '../widgets/timeline.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  static const _steps = [
    TimelineStep(label: 'Order Placed', date: '14 May, 11:30 AM', done: true),
    TimelineStep(label: 'Confirmed', date: '14 May, 12:15 PM', done: true),
    TimelineStep(label: 'Packed', date: '15 May, 9:00 AM', done: true),
    TimelineStep(label: 'Dispatched', date: '15 May, 2:00 PM', done: true),
    TimelineStep(
        label: 'Out for Delivery',
        date: 'Expected today by 7 PM',
        active: true),
    TimelineStep(label: 'Delivered', date: 'Tomorrow', upcoming: true),
  ];

  static const _items = [
    ('Classmate', 'Spiral Notebook A5 — 200 Pages', 2, 170, 'NB A5',
        HhPlaceholderVariant.cream),
    ('Reynolds', 'Ball Pen Pack — Blue', 1, 140, 'PEN',
        HhPlaceholderVariant.navy),
    ('Camlin', 'Geometry Box 9-pc', 1, 220, 'GEOMETRY',
        HhPlaceholderVariant.cream),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order #$orderId',
                style: AppTextStyles.titleMd.copyWith(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            Text('Placed on 14 May 2026',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ],
        ),
        actions: [
          HhIconButton(icon: Icons.share_outlined, onTap: () {}),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancel Order',
                  variant: AppButtonVariant.secondary,
                  onTap: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const CancelOrderModal(),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Need Help?',
                  onTap: () => context.push(AppRoutes.help),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STATUS',
                    style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textOnPrimary.withOpacity(0.7),
                        letterSpacing: 0.6)),
                const SizedBox(height: 4),
                Text('Out for Delivery',
                    style: AppTextStyles.displayMd.copyWith(
                      fontSize: 18,
                      color: AppColors.textOnPrimary,
                    )),
                const SizedBox(height: 4),
                Text('Arriving today by 7 PM · Riyaz Khan',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 12,
                      color: AppColors.textOnPrimary.withOpacity(0.85),
                    )),
                const SizedBox(height: 10),
                SizedBox(
                  width: 120,
                  child: AppButton(
                    label: 'Track Live',
                    size: AppButtonSize.small,
                    onTap: () => context.push(AppRoutes.orderTracking),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HhCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order Timeline',
                    style: AppTextStyles.titleMd
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.md + 2),
                const HhTimeline(steps: _steps),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HhCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Items (${_items.length})',
                        style: AppTextStyles.titleMd
                            .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text('Download Invoice',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 12,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w500,
                        )),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < _items.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        HhProductPlaceholder(
                          label: _items[i].$5,
                          variant: _items[i].$6,
                          width: 56,
                          height: 56,
                          labelFontSize: 8,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_items[i].$1.toUpperCase(),
                                  style: AppTextStyles.bodySm.copyWith(
                                    fontSize: 10.5,
                                    letterSpacing: 0.4,
                                  )),
                              const SizedBox(height: 2),
                              Text(_items[i].$2,
                                  style: AppTextStyles.labelMd
                                      .copyWith(fontSize: 13)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text('Qty: ${_items[i].$3}',
                                      style: AppTextStyles.bodySm
                                          .copyWith(fontSize: 11)),
                                  const Spacer(),
                                  Text('₹${_items[i].$4}',
                                      style: AppTextStyles.labelMd.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < _items.length - 1)
                    const Divider(color: Color(0xFFEFEEEA), height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DELIVERING TO',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    )),
                const SizedBox(height: 6),
                Text('Salim Husain · +91 98765 43210',
                    style: AppTextStyles.labelMd.copyWith(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('12, Limdi Falia, Near M.A. Art, Godhra – 389001',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Payment Details',
                    style: AppTextStyles.titleMd.copyWith(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.sm),
                _row('Subtotal', '₹625'),
                _row('Delivery', '₹40'),
                _row('Coupon (BACK20)', '− ₹50', color: AppColors.success),
                const Divider(height: 18),
                _row('Total Paid', '₹615', bold: true),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded,
                          size: 12, color: AppColors.textPrimary),
                      const SizedBox(width: 6),
                      Text('Paid via UPI · PhonePe',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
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

  Widget _row(String k, String v, {Color? color, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(k,
                style: AppTextStyles.bodyMd
                    .copyWith(fontSize: 12.5, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
            const Spacer(),
            Text(v,
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 12.5,
                  color: color ?? AppColors.textPrimary,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                )),
          ],
        ),
      );
}

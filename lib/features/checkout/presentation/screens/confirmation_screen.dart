import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_confetti.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../orders/domain/order_models.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/checkout_provider.dart';

class ConfirmationScreen extends ConsumerStatefulWidget {
  final String orderId;
  const ConfirmationScreen({super.key, required this.orderId});

  @override
  ConsumerState<ConfirmationScreen> createState() =>
      _ConfirmationScreenState();
}

class _ConfirmationScreenState extends ConsumerState<ConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 120),
          () => HapticFeedback.lightImpact());
      ref.read(checkoutProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailPollingProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                key: const Key('confirmation_track_order_btn'),
                label: 'Track My Order',
                onTap: () => context.go(
                    '${AppRoutes.orderTracking}?orderId=${widget.orderId}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                key: const Key('confirmation_continue_shopping_btn'),
                label: 'Continue Shopping',
                variant: AppButtonVariant.secondary,
                onTap: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: AsyncStateView<OrderDetail>(
              value: orderAsync,
              onRetry: () =>
                  ref.invalidate(orderDetailPollingProvider(widget.orderId)),
              data: (order) => _Body(order: order),
            ),
          ),
          const Positioned.fill(child: HhConfetti()),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final OrderDetail order;
  const _Body({required this.order});

  String _expectedLabel() {
    // Set by the store from the admin panel; until then say so plainly.
    if (order.expectedDelivery == null) return 'Shared once confirmed';
    return DateFormat('EEEE, d MMM').format(order.expectedDelivery!);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxxl, AppSpacing.huge, AppSpacing.xxxl, AppSpacing.xxl),
            child: Column(
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent.withOpacity(0.18),
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat())
                          .scale(
                            begin: const Offset(0.7, 0.7),
                            end: const Offset(1.15, 1.15),
                            duration: 1400.ms,
                            curve: Curves.easeOut,
                          )
                          .fadeOut(
                            begin: 0.8,
                            duration: 1400.ms,
                            curve: Curves.easeOut,
                          ),
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withOpacity(0.35),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 56,
                          color: AppColors.textPrimary,
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.4, 0.4),
                            end: const Offset(1, 1),
                            duration: 650.ms,
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(duration: 300.ms),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Order Placed!',
                  style: AppTextStyles.displayXl.copyWith(
                    fontSize: 28,
                    letterSpacing: -0.6,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 400.ms)
                    .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 250.ms,
                        duration: 400.ms,
                        curve: Curves.easeOutCubic),
                const SizedBox(height: 4),
                Text(
                  'Thank you for shopping with Carnet.',
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 400.ms)
                    .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 400.ms,
                        duration: 400.ms,
                        curve: Curves.easeOutCubic),
                const SizedBox(height: AppSpacing.lg),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(
                        ClipboardData(text: order.orderNumber));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order ID copied')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md + 2, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x0A1C2951),
                            blurRadius: 12,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Row(
                      key: const Key('confirmation_order_id_copy'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Order ID: ${order.orderNumber}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy_rounded,
                            size: 14, color: AppColors.textTertiary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sync_rounded,
                          size: 11, color: AppColors.success),
                      const SizedBox(width: 4),
                      Text(
                        'Status: ${order.statusLabel} (auto-updating)',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 11,
                          color: AppColors.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: HhCard(
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 20, color: AppColors.accent),
                        const SizedBox(height: 6),
                        Text('Expected Delivery',
                            style: AppTextStyles.bodySm
                                .copyWith(fontSize: 10.5)),
                        Text(_expectedLabel(),
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: HhCard(
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 20, color: AppColors.accent),
                        const SizedBox(height: 6),
                        Text('Delivery To',
                            style: AppTextStyles.bodySm
                                .copyWith(fontSize: 10.5)),
                        Text('${order.address.city} – ${order.address.pincode}',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: HhCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DELIVERING TO',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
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
                      order.address.state,
                    ].whereType<String>().where((e) => e.isNotEmpty).join(', '),
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                  ),
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(height: 1),
                  ),
                  Text(
                    'ITEMS (${order.items.length})',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 56,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: order.items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (_, i) => HhProductPlaceholder(
                        label: order.items[i].brand ?? 'ITEM',
                        imageUrl: order.items[i].thumbnail,
                        width: 56,
                        height: 56,
                        labelFontSize: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

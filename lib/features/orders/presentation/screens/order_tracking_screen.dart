import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/cancel_modal.dart';
import '../widgets/timeline.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  TimelineStep _toStep(OrderTimelineStep s) {
    final label = s.at != null
        ? DateFormat('d MMM, h:mm a').format(s.at!)
        : (s.upcoming ? 'Pending' : '');
    return TimelineStep(
      label: s.label,
      date: label,
      done: s.done,
      active: !s.done && !s.upcoming,
      upcoming: s.upcoming,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailPollingProvider(orderId));

    // Reached with go() right after paying ("Track My Order"), this screen can
    // be the only one on the stack; the system Back key then closed the app.
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.orders);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: const Padding(
            padding: EdgeInsets.all(10),
            child: HhBackButton(),
          ),
          titleSpacing: 0,
          title: Text(
            'Track Shipment',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            orderAsync.maybeWhen(
              data: (o) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Center(
                  child: Text(
                    '#${o.orderNumber}',
                    style: AppTextStyles.mono.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        body: AsyncStateView<OrderDetail>(
          value: orderAsync,
          onRetry: () => ref.invalidate(orderDetailPollingProvider(orderId)),
          data: (o) => _Body(order: o, toStep: _toStep),
        ),
        // Customers often land here straight after paying ("Track My Order") or
        // from My Orders ("Track Order"), so cancelling must be possible here
        // too while the order is still cancellable (up to Packed).
        bottomNavigationBar: orderAsync.maybeWhen(
          data: (o) => o.canCancel
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.divider)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'You can cancel until the order is dispatched.',
                          style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            key: const Key('order_tracking_cancel_btn'),
                            label: 'Cancel Order',
                            variant: AppButtonVariant.secondary,
                            onTap: () => showCancelOrderSheet(context, ref, o),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          orElse: () => null,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final OrderDetail order;
  final TimelineStep Function(OrderTimelineStep) toStep;
  const _Body({required this.order, required this.toStep});

  String _arrivalLabel() {
    if (order.status == 'delivered') return 'Delivered';
    if (order.expectedDelivery == null ||
        order.status == 'cancelled' ||
        order.status == 'returned') {
      return order.statusLabel;
    }
    return DateFormat('EEEE, d MMM').format(order.expectedDelivery!);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              Text(
                switch (order.status) {
                  'delivered' => 'DELIVERED',
                  'cancelled' || 'returned' => 'ORDER STATUS',
                  _ => 'ARRIVING',
                },
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _arrivalLabel(),
                style: AppTextStyles.displayMd.copyWith(
                  fontSize: 22,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${order.address.city} – ${order.address.pincode}',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (order.courierLabel != null &&
                  order.courierLabel!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Courier: ${order.courierLabel}',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (order.awb != null && order.awb!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${order.trackingFor == 'return' ? 'Return AWB' : 'AWB'}: ${order.awb}',
                  style: AppTextStyles.mono.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (order.trackingFor == 'return' &&
                  (order.awb == null || order.awb!.isEmpty)) ...[
                const SizedBox(height: 8),
                Text(
                  'Your return pickup is being arranged. The tracking number appears here once it is booked.',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                ),
              ],
              // Only rendered when the backend supplied a URL. The app never
              // builds one itself — see OrderDetail.trackingUrl.
              if (order.trackingUrl != null &&
                  order.trackingUrl!.isNotEmpty) ...[
                const SizedBox(height: 10),
                _TrackOnCourierSiteButton(url: order.trackingUrl!),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: HhCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order.trackingFor == 'return'
                          ? 'Return Status'
                          : 'Shipment Status',
                      style: AppTextStyles.titleMd.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successSurface,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.sync_rounded,
                            size: 11,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Live',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 10,
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md + 2),
                HhTimeline(steps: order.timeline.map(toStep).toList()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens the courier's public tracking page in an external browser.
///
/// Failure is surfaced to the user rather than swallowed: if no browser can
/// handle the URL, a silent no-op looks identical to a dead button.
class _TrackOnCourierSiteButton extends StatelessWidget {
  const _TrackOnCourierSiteButton({required this.url});

  final String url;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text("Couldn't open the tracking page.")),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open the tracking page.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.open_in_new, size: 16),
      label: const Text('Track on courier site'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.divider),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

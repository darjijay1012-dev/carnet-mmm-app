import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_status_badge.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/cancel_modal.dart';
import '../widgets/order_ui.dart';
import '../widgets/timeline.dart';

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
        extendBody: true,
        appBar: HhAppBar(
          title: 'Track shipment',
          subtitle: orderAsync.maybeWhen(
            data: (o) => 'Order #${o.orderNumber}',
            orElse: () => null,
          ),
        ),
        body: AsyncStateView<OrderDetail>(
          value: orderAsync,
          onRetry: () => ref.invalidate(orderDetailPollingProvider(orderId)),
          loading: (_) => const _TrackingSkeleton(),
          data: (o) => _Body(order: o, toStep: _toStep),
        ),
        // Customers often land here straight after paying ("Track My Order") or
        // from My Orders ("Track Order"), so cancelling must be possible here
        // too while the order is still cancellable (up to Packed).
        bottomNavigationBar: orderAsync.maybeWhen(
          data: (o) => o.canCancel
              ? HhStickyBar(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'You can cancel until the order is dispatched.',
                              style: AppTextStyles.bodySm,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      AppButton(
                        key: const Key('order_tracking_cancel_btn'),
                        label: 'Cancel order',
                        variant: AppButtonVariant.secondary,
                        onTap: () => showCancelOrderSheet(context, ref, o),
                      ),
                    ],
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

  @override
  Widget build(BuildContext context) {
    // Inside the Scaffold body this already includes the sticky bar, if any.
    final bottomPad = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    return RevealScope(
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xs,
          AppSpacing.gutter,
          bottomPad,
        ),
        children: [
          Reveal(child: _ArrivalCard(order: order)),
          Reveal(
            index: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                4,
                AppSpacing.xxxl - 4,
                0,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      order.trackingFor == 'return'
                          ? 'Return status'
                          : 'Shipment status',
                      style: AppTextStyles.titleLg.copyWith(fontSize: 17),
                    ),
                  ),
                  // The screen re-reads the order every few seconds.
                  const HhStatusBadge(
                    label: 'Live',
                    background: AppColors.successSurface,
                    foreground: AppColors.success,
                    fontSize: 10.5,
                  ),
                ],
              ),
            ),
          ),
          Reveal(
            index: 2,
            child: HhCard(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg + 2,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: HhTimeline(steps: order.timeline.map(toStep).toList()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Headline card: when it arrives (or where it stands), where it is going,
/// and who is carrying it.
class _ArrivalCard extends StatelessWidget {
  final OrderDetail order;
  const _ArrivalCard({required this.order});

  /// Whether the headline is an expected date rather than a status.
  bool get _showsDate =>
      order.status != 'delivered' &&
      order.expectedDelivery != null &&
      order.status != 'cancelled' &&
      order.status != 'returned';

  String _arrivalLabel() {
    if (order.status == 'delivered') return 'Delivered';
    if (order.expectedDelivery == null ||
        order.status == 'cancelled' ||
        order.status == 'returned') {
      return orderStatusText(order.status, order.statusLabel);
    }
    return DateFormat('EEEE, d MMM').format(order.expectedDelivery!);
  }

  @override
  Widget build(BuildContext context) {
    final isReturn = order.trackingFor == 'return';
    final courier = order.courierLabel;
    final awb = order.awb;
    final hasCourier = courier != null && courier.isNotEmpty;
    final hasAwb = awb != null && awb.isNotEmpty;
    final place = [
      order.address.city,
      order.address.pincode,
    ].where((e) => e.isNotEmpty).join(' – ');

    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showsDate ? 'ARRIVING' : 'ORDER STATUS',
                      style: AppTextStyles.eyebrow,
                    ),
                    const SizedBox(height: 6),
                    Text(_arrivalLabel(), style: AppTextStyles.displayLg),
                  ],
                ),
              ),
              // With a date as the headline, the status still needs saying.
              if (_showsDate) ...[
                const SizedBox(width: AppSpacing.sm),
                OrderStatusLook.of(
                  order.status,
                ).badge(orderStatusText(order.status, order.statusLabel)),
              ],
            ],
          ),
          if (place.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm + 2,
                6,
                AppSpacing.md,
                6,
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
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    place,
                    style: AppTextStyles.labelMd.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
          if (hasCourier || hasAwb) ...[
            const SizedBox(height: AppSpacing.lg),
            OrderFactsTile(
              facts: [
                if (hasCourier) OrderFact('Courier', courier),
                if (hasAwb)
                  OrderFact(isReturn ? 'Return AWB' : 'AWB', awb, mono: true),
              ],
            ),
          ],
          if (isReturn && !hasAwb) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Your return pickup is being arranged. The tracking number appears here once it is booked.',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          // Only rendered when the backend supplied a URL. The app never
          // builds one itself — see OrderDetail.trackingUrl.
          if (order.trackingUrl != null && order.trackingUrl!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            _TrackOnCourierSiteButton(url: order.trackingUrl!),
          ],
        ],
      ),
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
    return AppButton(
      label: 'Track on courier site',
      variant: AppButtonVariant.secondary,
      size: AppButtonSize.medium,
      trailingIcon: const Icon(Icons.open_in_new_rounded),
      onTap: () => _open(context),
    );
  }
}

/// Loading placeholder shaped like the arrival card and the timeline.
class _TrackingSkeleton extends StatelessWidget {
  const _TrackingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.xxl,
      ),
      children: [
        HhCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HhShimmerBox(width: 70, height: 10),
              const SizedBox(height: 10),
              const HhShimmerBox(width: 190, height: 24),
              const SizedBox(height: AppSpacing.md),
              HhShimmerBox(
                width: 120,
                height: 26,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              const SizedBox(height: AppSpacing.lg),
              HhShimmerBox(
                height: 64,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, AppSpacing.xxxl - 4, 0, AppSpacing.md),
          child: HhShimmerBox(width: 140, height: 16),
        ),
        HhCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    HhShimmerBox(
                      width: 22,
                      height: 22,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    const SizedBox(width: AppSpacing.md + 2),
                    const Expanded(child: HhShimmerBox(height: 13)),
                    const SizedBox(width: 90),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

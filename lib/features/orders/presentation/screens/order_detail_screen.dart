import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/cancel_modal.dart';
import '../widgets/timeline.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  TimelineStep _toTimeline(OrderTimelineStep s) {
    final dateLabel = s.at != null
        ? DateFormat('d MMM, h:mm a').format(s.at!)
        : (s.upcoming ? 'Pending' : '');
    return TimelineStep(
      label: s.label,
      date: dateLabel,
      done: s.done,
      active: !s.done && !s.upcoming,
      upcoming: s.upcoming,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailPollingProvider(orderId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: orderAsync.maybeWhen(
          data: (o) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order #${o.orderNumber}',
                style: AppTextStyles.titleMd.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (o.placedAt != null)
                Text(
                  'Placed on ${DateFormat('d MMM yyyy').format(o.placedAt!)}',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
            ],
          ),
          orElse: () => Text('Order Detail', style: AppTextStyles.titleLg),
        ),
      ),
      body: AsyncStateView<OrderDetail>(
        value: orderAsync,
        onRetry: () => ref.invalidate(orderDetailPollingProvider(orderId)),
        data: (o) => _Body(
          order: o,
          onCancel: () => showCancelOrderSheet(context, ref, o),
          toTimeline: _toTimeline,
          canCancel: o.canCancel,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final OrderDetail order;
  final VoidCallback onCancel;
  final TimelineStep Function(OrderTimelineStep) toTimeline;
  final bool canCancel;
  const _Body({
    required this.order,
    required this.onCancel,
    required this.toTimeline,
    required this.canCancel,
  });

  @override
  Widget build(BuildContext context) {
    // A declined return can be raised again; an open one cannot (the server
    // enforces both, this just keeps the button honest).
    final ret = order.returnRequest;
    final canReturn =
        order.status == 'delivered' && (ret == null || ret.isRejected);
    return Column(
      children: [
        Expanded(
          child: ListView(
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
                    Text(
                      'STATUS',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textOnPrimary.withOpacity(0.7),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.statusLabel,
                      style: AppTextStyles.displayMd.copyWith(
                        fontSize: 18,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    // An expected date is meaningless once the order is
                    // delivered, cancelled or being returned.
                    if (order.expectedDelivery != null &&
                        !const ['delivered', 'cancelled', 'returned']
                            .contains(order.status)) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Expected ${DateFormat('EEEE, d MMM').format(order.expectedDelivery!)}',
                        style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 12,
                          color: AppColors.textOnPrimary.withOpacity(0.85),
                        ),
                      ),
                    ],
                    if (order.courierLabel != null &&
                        order.courierLabel!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Courier: ${order.courierLabel}',
                        style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 12,
                          color: AppColors.textOnPrimary.withOpacity(0.85),
                        ),
                      ),
                    ],
                    if (order.awb != null && order.awb!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${order.trackingFor == 'return' ? 'Return AWB' : 'AWB'}: ${order.awb}',
                        style: AppTextStyles.mono.copyWith(
                          fontSize: 11.5,
                          color: AppColors.textOnPrimary.withOpacity(0.85),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: 130,
                      child: AppButton(
                        key: const Key('order_detail_track_live_btn'),
                        label: order.trackingFor == 'return'
                            ? 'Track Return'
                            : 'Track Live',
                        size: AppButtonSize.small,
                        onTap: () => context.push(
                          '${AppRoutes.orderTracking}?orderId=${order.id}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (ret != null) ...[
                const SizedBox(height: AppSpacing.md),
                _ReturnStatusCard(
                  ret: ret,
                  bankReference: order.refund?.bankReference,
                ),
              ] else if (order.refund != null) ...[
                // Refund of a cancelled order (no return involved).
                const SizedBox(height: AppSpacing.md),
                _OrderRefundCard(refund: order.refund!),
              ],
              const SizedBox(height: AppSpacing.md),
              HhCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Timeline',
                      style: AppTextStyles.titleMd.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md + 2),
                    HhTimeline(steps: order.timeline.map(toTimeline).toList()),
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
                        Text(
                          'Items (${order.items.length})',
                          style: AppTextStyles.titleMd.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        if (order.invoiceAvailable)
                          _InvoiceButton(order: order)
                        else if (order.status != 'cancelled')
                          Text(
                            order.invoiceUnavailableReason == 'PAYMENT_PENDING'
                                ? 'Invoice after payment'
                                : 'Invoice after confirmation',
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < order.items.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            HhProductPlaceholder(
                              label: order.items[i].brand ?? 'ITEM',
                              imageUrl: order.items[i].thumbnail,
                              width: 56,
                              height: 56,
                              labelFontSize: 8,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (order.items[i].brand != null)
                                    Text(
                                      order.items[i].brand!.toUpperCase(),
                                      style: AppTextStyles.bodySm.copyWith(
                                        fontSize: 10.5,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  const SizedBox(height: 2),
                                  Text(
                                    order.items[i].name,
                                    style: AppTextStyles.labelMd.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Qty: ${order.items[i].qty}',
                                        style: AppTextStyles.bodySm.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        CurrencyFormatter.format(
                                          order.items[i].lineTotal,
                                        ),
                                        style: AppTextStyles.labelMd.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < order.items.length - 1)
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
                    Text(
                      '${order.address.name} · ${order.address.phone}',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                            order.address.line1,
                            if (order.address.line2 != null)
                              order.address.line2,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Details',
                      style: AppTextStyles.titleMd.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _row('Subtotal', CurrencyFormatter.format(order.subtotal)),
                    _row(
                      'Delivery',
                      order.delivery == 0
                          ? 'FREE'
                          : CurrencyFormatter.format(order.delivery),
                    ),
                    if (order.discount > 0)
                      _row(
                        'Discount${order.couponCode != null ? ' (${order.couponCode})' : ''}',
                        '− ${CurrencyFormatter.format(order.discount)}',
                        color: AppColors.success,
                      ),
                      // Inside the total, not added to it. Matches the tax invoice.
                      if (order.tax.isVisible)
                        _row(
                          order.tax.label,
                          CurrencyFormatter.precise(order.tax.amount),
                          color: AppColors.textTertiary,
                        ),
                    const Divider(height: 18),
                    _row(
                      order.payment.status == 'paid' ? 'Total Paid' : 'Total',
                      CurrencyFormatter.format(order.total),
                      bold: true,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 2,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 12,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${order.payment.method.toUpperCase()} · ${order.payment.status.toUpperCase()}',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                if (canCancel)
                  Expanded(
                    child: AppButton(
                      key: const Key('order_detail_cancel_btn'),
                      label: 'Cancel Order',
                      variant: AppButtonVariant.secondary,
                      onTap: onCancel,
                    ),
                  ),
                if (canCancel) const SizedBox(width: AppSpacing.sm),
                if (canReturn)
                  Expanded(
                    child: AppButton(
                      key: const Key('order_detail_return_btn'),
                      label: 'Return Items',
                      variant: AppButtonVariant.secondary,
                      onTap: () => context.push(
                        '${AppRoutes.returnRequest}?orderId=${order.id}',
                      ),
                    ),
                  ),
                if (canReturn) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    key: const Key('order_detail_help_btn'),
                    label: 'Need Help?',
                    onTap: () => context.push(AppRoutes.help),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(String k, String v, {Color? color, bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(
          k,
          style: AppTextStyles.bodyMd.copyWith(
            fontSize: 12.5,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        const Spacer(),
        Text(
          v,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 12.5,
            color: color ?? AppColors.textPrimary,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

/// Downloads the invoice PDF through the authenticated API client, saves it in
/// app storage and opens it in the device's PDF viewer.
class _InvoiceButton extends ConsumerStatefulWidget {
  final OrderDetail order;
  const _InvoiceButton({required this.order});

  @override
  ConsumerState<_InvoiceButton> createState() => _InvoiceButtonState();
}

class _InvoiceButtonState extends ConsumerState<_InvoiceButton> {
  bool _busy = false;

  Future<void> _download() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final res = await ref
        .read(ordersRepositoryProvider)
        .downloadInvoice(
          widget.order.id,
          orderNumber: widget.order.orderNumber,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    await res.fold(
      (f) async => messenger.showSnackBar(SnackBar(content: Text(f.message))),
      (file) async {
        final opened = await OpenFilex.open(file.path, type: 'application/pdf');
        if (opened.type != ResultType.done) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                opened.type == ResultType.noAppToOpen
                    ? 'Invoice saved. Install a PDF viewer to open it.'
                    : 'Invoice saved to ${file.path}',
              ),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const Key('order_detail_invoice_btn'),
      onPressed: _busy ? null : _download,
      icon: _busy
          ? const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                valueColor: AlwaysStoppedAnimation(AppColors.accent),
              ),
            )
          : const Icon(
              Icons.download_rounded,
              size: 14,
              color: AppColors.accent,
            ),
      label: Text(
        _busy ? 'Downloading…' : 'Invoice',
        style: AppTextStyles.labelMd.copyWith(
          fontSize: 12,
          color: AppColors.accent,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Progress of the return raised on this order.
/// Opens a courier tracking page; says so when no browser can take it.
Future<void> _openUrl(BuildContext context, String url) async {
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

class _ReturnStatusCard extends StatelessWidget {
  final OrderReturnSummary ret;

  /// Razorpay's bank reference (RRN/ARN) for the refund, once known.
  final String? bankReference;
  const _ReturnStatusCard({required this.ret, this.bankReference});

  static const _copy = {
    'requested':
        'We are reviewing your request. This usually takes 24–48 hours.',
    'approved': 'Approved. Our courier partner will collect the items shortly.',
    'picked': 'Items picked up. Your refund starts once they reach us.',
    'item_received':
        'Your items reached us. We are checking them and will start your refund shortly.',
    'received': 'Refund initiated. It usually reaches you in 5–7 working days.',
    'refunded':
        'Refund processed by Razorpay. It reaches your bank in 5–7 working days.',
  };

  String _body() {
    if (ret.status == 'approved' && ret.pickup != null) {
      final who = ret.pickup!.courierLabel ?? 'Our courier partner';
      return '$who will collect the items. Keep them packed and ready.';
    }
    final refund = ret.refund;
    if (ret.status == 'refunded' && refund != null) {
      return refund.method == 'razorpay'
          ? '${CurrencyFormatter.format(refund.amount)} refund processed by Razorpay to your original payment method. It reaches your bank in 5–7 working days.'
          : '${CurrencyFormatter.format(refund.amount)} refunded to you by bank / UPI transfer.';
    }
    if (ret.status == 'received' && refund != null) {
      return '${CurrencyFormatter.format(refund.amount)} refund initiated. It usually reaches you in 5–7 working days.';
    }
    return _copy[ret.status] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final rejected = ret.isRejected;
    final done = ret.status == 'refunded';
    final pickup = ret.pickup;
    // Only while the parcel is still on its way back.
    final showPickup =
        pickup != null && const {'approved', 'picked'}.contains(ret.status);
    final color = rejected
        ? AppColors.error
        : done
        ? AppColors.success
        : AppColors.accent;
    final body = rejected
        ? (ret.notes?.isNotEmpty == true
              ? 'Reason: ${ret.notes}'
              : 'Your return request could not be approved.')
        : _body();
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            rejected
                ? Icons.cancel_outlined
                : done
                ? Icons.check_circle_outline_rounded
                : Icons.assignment_return_outlined,
            size: 20,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ret.statusLabel.isNotEmpty
                      ? ret.statusLabel
                      : 'Return ${ret.status}',
                  style: AppTextStyles.titleMd.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Reason: ${ret.reason}',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
                if (bankReference != null &&
                    bankReference!.isNotEmpty &&
                    ret.status == 'refunded') ...[
                  const SizedBox(height: 6),
                  Text(
                    'Bank reference: $bankReference',
                    style: AppTextStyles.mono.copyWith(fontSize: 11.5),
                  ),
                ],
                if (showPickup) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Return AWB: ${pickup.awb}',
                    style: AppTextStyles.mono.copyWith(fontSize: 11.5),
                  ),
                  if (pickup.trackingUrl != null &&
                      pickup.trackingUrl!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 150,
                      child: AppButton(
                        key: const Key('order_detail_track_return_btn'),
                        label: 'Track pickup',
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.secondary,
                        onTap: () => _openUrl(context, pickup.trackingUrl!),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Refund of a cancelled order. Same look as [_ReturnStatusCard]. Wording
/// follows Razorpay's real state: "processed" means Razorpay has sent the
/// money, which the bank then credits in 5–7 working days — never that it
/// has already arrived.
class _OrderRefundCard extends StatelessWidget {
  final OrderRefundInfo refund;
  const _OrderRefundCard({required this.refund});

  @override
  Widget build(BuildContext context) {
    final amount = CurrencyFormatter.format(refund.amount);
    final manual = refund.method == 'manual';
    final (String title, String body, Color color, IconData icon) =
        switch (refund.status) {
          'processed' => (
            manual ? 'Refunded' : 'Refund processed',
            manual
                ? '$amount refunded to you by bank / UPI transfer.'
                : '$amount refund processed by Razorpay to your original payment method. It reaches your bank in 5–7 working days.',
            AppColors.success,
            Icons.check_circle_outline_rounded,
          ),
          'failed' => (
            'Refund delayed',
            'Your $amount refund is delayed. Our team is on it.',
            AppColors.error,
            Icons.error_outline_rounded,
          ),
          _ => (
            'Refund initiated',
            '$amount refund initiated. Razorpay is processing it.',
            AppColors.accent,
            Icons.currency_rupee_rounded,
          ),
        };
    final ref = refund.bankReference;
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMd.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 12, height: 1.4),
                ),
                if (ref != null && ref.isNotEmpty && refund.status == 'processed') ...[
                  const SizedBox(height: 6),
                  Text(
                    'Bank reference: $ref',
                    style: AppTextStyles.mono.copyWith(fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_status_badge.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/cancel_modal.dart';
import '../widgets/order_ui.dart';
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
    final (String title, String? subtitle) = orderAsync
        .maybeWhen<(String, String?)>(
          data: (o) => (
            'Order #${o.orderNumber}',
            o.placedAt != null
                ? 'Placed on ${DateFormat('d MMM yyyy').format(o.placedAt!)}'
                : null,
          ),
          orElse: () => ('Order details', null),
        );
    // The actions belong to a loaded order, exactly when the body shows it.
    final loaded = orderAsync.isLoading || orderAsync.hasError
        ? null
        : orderAsync.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: HhAppBar(title: title, subtitle: subtitle),
      bottomNavigationBar: loaded == null
          ? null
          : _ActionBar(
              order: loaded,
              onCancel: () => showCancelOrderSheet(context, ref, loaded),
            ),
      body: AsyncStateView<OrderDetail>(
        value: orderAsync,
        onRetry: () => ref.invalidate(orderDetailPollingProvider(orderId)),
        loading: (_) => const _DetailSkeleton(),
        data: (o) => _Body(order: o, toTimeline: _toTimeline),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final OrderDetail order;
  final TimelineStep Function(OrderTimelineStep) toTimeline;
  const _Body({required this.order, required this.toTimeline});

  @override
  Widget build(BuildContext context) {
    final ret = order.returnRequest;
    // Inside the Scaffold body this already includes the sticky action bar.
    final bottomPad = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    final paid = order.payment.status == 'paid';

    var i = 0; // stagger index for the sections
    Widget section(Widget child) => Reveal(index: i++, child: child);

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
          section(_StatusHero(order: order)),
          if (ret != null) ...[
            const SizedBox(height: AppSpacing.md),
            section(
              _ReturnStatusCard(
                ret: ret,
                bankReference: order.refund?.bankReference,
              ),
            ),
          ] else if (order.refund != null) ...[
            // Refund of a cancelled order (no return involved).
            const SizedBox(height: AppSpacing.md),
            section(_OrderRefundCard(refund: order.refund!)),
          ],
          const _SectionTitle('Order timeline'),
          section(
            HhCard(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg + 2,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: HhTimeline(
                steps: order.timeline.map(toTimeline).toList(),
              ),
            ),
          ),
          _SectionTitle(
            'Items',
            trailing: Text(
              '${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}',
              style: AppTextStyles.bodySm,
            ),
          ),
          section(_ItemsCard(items: order.items)),
          const _SectionTitle('Delivery & payment'),
          section(
            HhListGroup(
              children: [
                HhListRow(
                  icon: Icons.location_on_outlined,
                  caption: 'Delivering to',
                  title: order.address.name,
                  subtitle: [
                    [
                      order.address.line1,
                      if (order.address.line2 != null) order.address.line2,
                      '${order.address.city} – ${order.address.pincode}',
                    ]
                        .whereType<String>()
                        .where((e) => e.isNotEmpty)
                        .join(', '),
                    if (order.address.phone.isNotEmpty) order.address.phone,
                  ].join('\n'),
                ),
                HhListRow(
                  icon: order.payment.method.toLowerCase() == 'cod'
                      ? Icons.payments_outlined
                      : Icons.credit_card_rounded,
                  caption: 'Payment',
                  title: paymentMethodText(order.payment.method),
                  trailing: order.payment.status.isEmpty
                      ? null
                      : _PaymentStatusPill(status: order.payment.status),
                ),
              ],
            ),
          ),
          _SectionTitle(
            'Bill details',
            trailing: order.invoiceAvailable
                ? _InvoiceButton(order: order)
                : order.status != 'cancelled'
                    ? Text(
                        order.invoiceUnavailableReason == 'PAYMENT_PENDING'
                            ? 'Invoice after payment'
                            : 'Invoice after confirmation',
                        style: AppTextStyles.bodySm,
                      )
                    : null,
          ),
          section(
            HhCard(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  HhKeyValueRow(
                    label: 'Subtotal',
                    value: CurrencyFormatter.format(order.subtotal),
                  ),
                  HhKeyValueRow(
                    label: 'Delivery',
                    value: order.delivery == 0
                        ? 'Free'
                        : CurrencyFormatter.format(order.delivery),
                    valueColor: order.delivery == 0 ? AppColors.success : null,
                  ),
                  if (order.discount > 0)
                    HhKeyValueRow(
                      label:
                          'Discount${order.couponCode != null ? ' (${order.couponCode})' : ''}',
                      value: '− ${CurrencyFormatter.format(order.discount)}',
                      valueColor: AppColors.success,
                    ),
                  // Inside the total, not added to it. Matches the tax invoice.
                  if (order.tax.isVisible)
                    HhKeyValueRow(
                      label: order.tax.label,
                      value: CurrencyFormatter.precise(order.tax.amount),
                      valueColor: AppColors.textTertiary,
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Divider(height: 1),
                  ),
                  HhKeyValueRow(
                    label: paid ? 'Total paid' : 'Total',
                    value: CurrencyFormatter.format(order.total),
                    emphasize: true,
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

/// Section heading between the cards, with an optional trailing element.
class _SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const _SectionTitle(this.text, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              text,
              style: AppTextStyles.titleLg.copyWith(fontSize: 17),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status hero
// ─────────────────────────────────────────────────────────────────────────────

class _StatusHero extends StatelessWidget {
  final OrderDetail order;
  const _StatusHero({required this.order});

  @override
  Widget build(BuildContext context) {
    final look = OrderStatusLook.of(order.status);
    final isReturn = order.trackingFor == 'return';
    // An expected date is meaningless once the order is delivered, cancelled
    // or being returned.
    final showExpected = order.expectedDelivery != null &&
        !const ['delivered', 'cancelled', 'returned'].contains(order.status);
    final courier = order.courierLabel;
    final awb = order.awb;
    final hasCourier = courier != null && courier.isNotEmpty;
    final hasAwb = awb != null && awb.isNotEmpty;

    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: look.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(look.icon, size: 24, color: look.foreground),
              ),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ORDER STATUS', style: AppTextStyles.eyebrow),
                    const SizedBox(height: 4),
                    Text(
                      orderStatusText(order.status, order.statusLabel),
                      style: AppTextStyles.displayMd,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showExpected) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Expected '),
                        TextSpan(
                          text: DateFormat(
                            'EEEE, d MMM',
                          ).format(order.expectedDelivery!),
                          style: AppTextStyles.labelLg,
                        ),
                      ],
                    ),
                    style: AppTextStyles.bodyMd,
                  ),
                ),
              ],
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
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const Key('order_detail_track_live_btn'),
            label: isReturn ? 'Track return' : 'Track order',
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.medium,
            leadingIcon: const Icon(Icons.near_me_outlined),
            onTap: () => context.push(
              '${AppRoutes.orderTracking}?orderId=${order.id}',
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Items
// ─────────────────────────────────────────────────────────────────────────────

class _ItemsCard extends StatelessWidget {
  final List<OrderItemLine> items;
  const _ItemsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md + 2),
              child: _ItemRow(item: items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItemLine item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final variant = item.variantLabel;
    final meta = [
      if (variant != null && variant.isNotEmpty) variant,
      '${item.qty} × ${CurrencyFormatter.precise(item.unitPrice)}',
    ].join('  ·  ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.divider),
          ),
          child: HhProductPlaceholder(
            label: item.brand ?? 'Item',
            imageUrl: item.thumbnail,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.brand != null && item.brand!.isNotEmpty) ...[
                Text(
                  item.brand!.toUpperCase(),
                  style: AppTextStyles.eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
              ],
              Text(
                item.name,
                style: AppTextStyles.labelLg,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(meta, style: AppTextStyles.bodySm),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          CurrencyFormatter.precise(item.lineTotal),
          style: AppTextStyles.priceMd.copyWith(fontSize: 15),
        ),
      ],
    );
  }
}

/// Payment state as a small pill beside the method.
class _PaymentStatusPill extends StatelessWidget {
  final String status;
  const _PaymentStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    final (bg, fg) = switch (s) {
      'paid' => (AppColors.successSurface, AppColors.success),
      'refunded' => (AppColors.primarySurface, AppColors.primary),
      'failed' => (AppColors.errorSurface, AppColors.error),
      _ => (AppColors.surfaceVariant, AppColors.textSecondary),
    };
    final words = s.replaceAll('_', ' ');
    return HhStatusBadge(
      label: words.isEmpty ? status : words[0].toUpperCase() + words.substring(1),
      background: bg,
      foreground: fg,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Actions
// ─────────────────────────────────────────────────────────────────────────────

class _ActionBar extends StatelessWidget {
  final OrderDetail order;
  final VoidCallback onCancel;
  const _ActionBar({required this.order, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    // A declined return can be raised again; an open one cannot (the server
    // enforces both, this just keeps the button honest).
    final ret = order.returnRequest;
    final canReturn =
        order.status == 'delivered' && (ret == null || ret.isRejected);
    final canCancel = order.canCancel;
    return HhStickyBar(
      child: Row(
        children: [
          if (canCancel) ...[
            Expanded(
              child: AppButton(
                key: const Key('order_detail_cancel_btn'),
                label: 'Cancel order',
                variant: AppButtonVariant.secondary,
                onTap: onCancel,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          if (canReturn) ...[
            Expanded(
              child: AppButton(
                key: const Key('order_detail_return_btn'),
                label: 'Return items',
                variant: AppButtonVariant.secondary,
                onTap: () => context.push(
                  '${AppRoutes.returnRequest}?orderId=${order.id}',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: AppButton(
              key: const Key('order_detail_help_btn'),
              label: 'Need help?',
              leadingIcon: const Icon(Icons.support_agent_rounded),
              onTap: () => context.push(AppRoutes.help),
            ),
          ),
        ],
      ),
    );
  }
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
    final style = AppTextStyles.labelMd.copyWith(
      fontSize: 12.5,
      color: AppColors.accentDark,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      button: true,
      label: _busy ? 'Downloading invoice' : 'Download invoice',
      excludeSemantics: true,
      child: PressableScale(
        pressedScale: 0.94,
        child: InkWell(
          key: const Key('order_detail_invoice_btn'),
          onTap: _busy ? null : _download,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_busy)
                    const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        strokeCap: StrokeCap.round,
                        valueColor: AlwaysStoppedAnimation(
                          AppColors.accentDark,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.download_rounded,
                      size: 16,
                      color: AppColors.accentDark,
                    ),
                  const SizedBox(width: 5),
                  Text(_busy ? 'Downloading…' : 'Invoice', style: style),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Return & refund
// ─────────────────────────────────────────────────────────────────────────────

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

/// Shared layout for the return and refund cards: a tinted glyph tile beside
/// a coloured title and the explanation.
class _NoticeCard extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color color;
  final String title;
  final List<Widget> children;
  const _NoticeCard({
    required this.icon,
    required this.tint,
    required this.color,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 1),
                Text(
                  title,
                  style: AppTextStyles.titleMd.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A shipment or bank code in mono on a recessed strip.
class _CodeLine extends StatelessWidget {
  final String label;
  final String value;
  const _CodeLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm + 2),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Text(label, style: AppTextStyles.bodySm.copyWith(fontSize: 11.5)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.mono.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress of the return raised on this order.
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
    final (Color tint, Color color) = rejected
        ? (AppColors.errorSurface, AppColors.error)
        : done
            ? (AppColors.successSurface, AppColors.success)
            : (AppColors.accentSurface, AppColors.accentDark);
    final body = rejected
        ? (ret.notes?.isNotEmpty == true
              ? 'Reason: ${ret.notes}'
              : 'Your return request could not be approved.')
        : _body();
    return _NoticeCard(
      icon: rejected
          ? Icons.cancel_outlined
          : done
              ? Icons.check_circle_outline_rounded
              : Icons.assignment_return_outlined,
      tint: tint,
      color: color,
      title: ret.statusLabel.isNotEmpty
          ? ret.statusLabel
          : 'Return ${ret.status}',
      children: [
        const SizedBox(height: 2),
        Text('Reason: ${ret.reason}', style: AppTextStyles.bodySm),
        if (body.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm - 2),
          Text(body, style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
        ],
        if (bankReference != null &&
            bankReference!.isNotEmpty &&
            ret.status == 'refunded')
          _CodeLine(label: 'Bank reference', value: bankReference!),
        if (showPickup) ...[
          _CodeLine(label: 'Return AWB', value: pickup.awb),
          if (pickup.trackingUrl != null && pickup.trackingUrl!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              key: const Key('order_detail_track_return_btn'),
              label: 'Track pickup',
              size: AppButtonSize.small,
              variant: AppButtonVariant.secondary,
              fullWidth: false,
              trailingIcon: const Icon(Icons.open_in_new_rounded),
              onTap: () => _openUrl(context, pickup.trackingUrl!),
            ),
          ],
        ],
      ],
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
    final (String title, String body, Color tint, Color color, IconData icon) =
        switch (refund.status) {
          'processed' => (
            manual ? 'Refunded' : 'Refund processed',
            manual
                ? '$amount refunded to you by bank / UPI transfer.'
                : '$amount refund processed by Razorpay to your original payment method. It reaches your bank in 5–7 working days.',
            AppColors.successSurface,
            AppColors.success,
            Icons.check_circle_outline_rounded,
          ),
          'failed' => (
            'Refund delayed',
            'Your $amount refund is delayed. Our team is on it.',
            AppColors.errorSurface,
            AppColors.error,
            Icons.error_outline_rounded,
          ),
          _ => (
            'Refund initiated',
            '$amount refund initiated. Razorpay is processing it.',
            AppColors.accentSurface,
            AppColors.accentDark,
            Icons.currency_rupee_rounded,
          ),
        };
    final ref = refund.bankReference;
    return _NoticeCard(
      icon: icon,
      tint: tint,
      color: color,
      title: title,
      children: [
        const SizedBox(height: AppSpacing.xs),
        Text(body, style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
        if (ref != null && ref.isNotEmpty && refund.status == 'processed')
          _CodeLine(label: 'Bank reference', value: ref),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading
// ─────────────────────────────────────────────────────────────────────────────

/// Loading placeholder shaped like the detail: hero, timeline, items.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget title() => const Padding(
          padding: EdgeInsets.fromLTRB(4, AppSpacing.xxxl - 4, 0, AppSpacing.md),
          child: HhShimmerBox(width: 130, height: 16),
        );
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
              Row(
                children: [
                  HhShimmerBox(
                    width: 48,
                    height: 48,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  const SizedBox(width: AppSpacing.md + 2),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HhShimmerBox(width: 80, height: 10),
                      SizedBox(height: 8),
                      HhShimmerBox(width: 140, height: 20),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const HhShimmerBox(width: 200, height: 14),
              const SizedBox(height: AppSpacing.lg),
              HhShimmerBox(
                height: 46,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ],
          ),
        ),
        title(),
        HhCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              for (var i = 0; i < 4; i++) ...[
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
                    const SizedBox(width: 80),
                  ],
                ),
              ],
            ],
          ),
        ),
        title(),
        HhCard(
          child: Row(
            children: [
              HhShimmerBox(
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HhShimmerBox(width: 60, height: 10),
                    SizedBox(height: 6),
                    HhShimmerBox(height: 14),
                    SizedBox(height: 6),
                    HhShimmerBox(width: 90, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

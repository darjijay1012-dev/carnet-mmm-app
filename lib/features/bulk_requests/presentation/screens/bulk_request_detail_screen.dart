import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../data/bulk_requests_repository.dart';
import '../../domain/bulk_request_models.dart';
import '../providers/bulk_requests_provider.dart';
import '../widgets/bulk_widgets.dart';

/// One bulk request: what was asked for, the team's quote and invoice once
/// issued, and where payment stands. Everything here is read-only.
class BulkRequestDetailScreen extends ConsumerWidget {
  final String requestId;
  const BulkRequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bulkRequestDetailProvider(requestId));
    final number = async.valueOrNull?.requestNumber ?? '';

    Future<void> refresh() async {
      ref.invalidate(bulkRequestDetailProvider(requestId));
      try {
        await ref.read(bulkRequestDetailProvider(requestId).future);
      } catch (_) {}
      // Keep My bulk requests in step with what was just loaded.
      ref.read(bulkRequestsProvider.notifier).refresh();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(fallback: AppRoutes.bulkRequests),
        ),
        title: Text(
          number.isEmpty ? 'Bulk request' : 'Request #$number',
          style: AppTextStyles.titleLg,
        ),
      ),
      body: HhNetworkAware(
        child: async.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => HhConnectionState(
            issue: err is Failure && isConnectivityFailure(err)
                ? ConnectionIssue.offline
                : ConnectionIssue.serverDown,
            detail: err is Failure && !isConnectivityFailure(err)
                ? err.message
                : "We couldn't load this request.",
            onRetry: refresh,
          ),
          data: (r) => RefreshIndicator(
            color: AppColors.primary,
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _StatusCard(request: r),
                const SizedBox(height: AppSpacing.md),
                _ItemsCard(request: r),
                if (r.notes != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  HhCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BulkCardTitle('Your notes'),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          r.notes!,
                          style: AppTextStyles.bodyMd.copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
                if (r.quote != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _QuoteCard(quote: r.quote!),
                ],
                if (r.invoice != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _InvoiceCard(requestId: r.id, invoice: r.invoice!),
                ],
                const SizedBox(height: AppSpacing.md),
                _PaymentCard(request: r),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _date(DateTime? d) => d == null ? '' : DateFormat('d MMM yyyy').format(d);

class _StatusCard extends StatelessWidget {
  final BulkRequest request;
  const _StatusCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final r = request;
    final contact = [
      if (r.email != null) r.email!,
      if (r.phone != null) r.phone!,
    ].join(' · ');
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BulkCardTitle(
            'Status',
            trailing: BulkPill.status(r.status, r.statusLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          if (r.businessName.isNotEmpty)
            Text(
              r.businessName,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 14,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (contact.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(contact, style: AppTextStyles.bodySm.copyWith(fontSize: 12)),
          ],
          if (r.createdAt != null) ...[
            const SizedBox(height: 6),
            Text(
              'Sent on ${_date(r.createdAt)}',
              style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final BulkRequest request;
  const _ItemsCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final items = request.items;
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BulkCardTitle(
            'Requested items',
            trailing: Text(
              '${request.totalQty} units',
              style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            Text('No items on this request.', style: AppTextStyles.bodyMd),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.lg),
            Row(
              children: [
                BulkItemIcon(
                  name: items[i].name,
                  imageUrl: items[i].imageUrl,
                  isCustom: items[i].isCustom,
                  isProduct: items[i].isProduct,
                  index: i,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        items[i].subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  '× ${items[i].qty}',
                  style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final BulkQuote quote;
  const _QuoteCard({required this.quote});

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    final style = bold
        ? AppTextStyles.titleMd.copyWith(fontSize: 15, fontWeight: FontWeight.w700)
        : AppTextStyles.bodyMd.copyWith(fontSize: 13);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style.copyWith(color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = quote;
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BulkCardTitle(
            'Quote',
            trailing: q.validUntil == null
                ? null
                : Text(
                    'Valid until ${_date(q.validUntil)}',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final l in q.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.name,
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${l.qty} × ${CurrencyFormatter.precise(l.unitPrice)}',
                          style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.precise(l.lineTotal),
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: AppSpacing.lg),
          _row('Subtotal', CurrencyFormatter.precise(q.subtotal)),
          if (q.discount > 0)
            _row(
              'Discount',
              '−${CurrencyFormatter.precise(q.discount)}',
              color: AppColors.success,
            ),
          _row(
            'Delivery',
            q.delivery > 0 ? CurrencyFormatter.precise(q.delivery) : 'Free',
          ),
          const Divider(height: AppSpacing.lg),
          _row('Total', CurrencyFormatter.precise(q.total), bold: true),
          if (q.notes != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              q.notes!,
              style: AppTextStyles.bodySm.copyWith(fontSize: 12, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvoiceCard extends ConsumerStatefulWidget {
  final String requestId;
  final BulkInvoice invoice;
  const _InvoiceCard({required this.requestId, required this.invoice});

  @override
  ConsumerState<_InvoiceCard> createState() => _InvoiceCardState();
}

class _InvoiceCardState extends ConsumerState<_InvoiceCard> {
  bool _opening = false;

  Future<void> _open() async {
    setState(() => _opening = true);
    final messenger = ScaffoldMessenger.of(context);
    void say(String m) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));

    final res = await ref
        .read(bulkRequestsRepositoryProvider)
        .invoiceUrl(widget.requestId);
    if (!mounted) return;
    setState(() => _opening = false);
    await res.fold(
      (f) async => say(
        f.code == 'NO_INVOICE' ? "The invoice isn't ready yet." : f.message,
      ),
      (url) async {
        final uri = Uri.tryParse(url);
        var ok = false;
        if (uri != null) {
          try {
            ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
          } catch (_) {}
        }
        if (!ok) say("Couldn't open the invoice. Please try again.");
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = widget.invoice;
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BulkCardTitle('Invoice'),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.number.isEmpty ? 'Invoice' : 'Invoice ${inv.number}',
                      style: AppTextStyles.mono.copyWith(fontSize: 13),
                    ),
                    if (inv.issuedAt != null)
                      Text(
                        'Issued ${_date(inv.issuedAt)}',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                      ),
                  ],
                ),
              ),
              if (inv.total != null)
                Text(
                  CurrencyFormatter.precise(inv.total!),
                  style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            key: const Key('bulk_request_view_invoice_btn'),
            label: 'View invoice',
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.medium,
            leadingIcon: const Icon(Icons.open_in_new_rounded),
            isLoading: _opening,
            onTap: _open,
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final BulkRequest request;
  const _PaymentCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BulkCardTitle(
            'Payment',
            trailing: BulkPill.payment(
              request.paymentStatus,
              request.paymentLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            request.paymentStatus == 'paid'
                ? 'Payment received — thank you.'
                : "Payment is handled by our team — we'll contact you.",
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.45),
          ),
        ],
      ),
    );
  }
}

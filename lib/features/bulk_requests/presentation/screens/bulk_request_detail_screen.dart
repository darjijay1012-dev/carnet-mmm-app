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
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/reveal.dart';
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

    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: number.isEmpty ? 'Bulk request' : 'Request #$number',
        backFallback: AppRoutes.bulkRequests,
      ),
      body: HhNetworkAware(
        child: async.when(
          skipLoadingOnRefresh: true,
          loading: () => ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.gutter,
            ),
            children: [
              for (final h in const [150.0, 190.0, 110.0]) ...[
                HhShimmerBox(
                  height: h,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ],
          ),
          error: (err, _) => HhConnectionState(
            issue: err is Failure && isConnectivityFailure(err)
                ? ConnectionIssue.offline
                : ConnectionIssue.serverDown,
            detail: err is Failure && !isConnectivityFailure(err)
                ? err.message
                : "We couldn't load this request.",
            onRetry: refresh,
          ),
          data: (r) {
            var i = 0; // stagger index for the cards
            Widget card(Widget child) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Reveal(index: i++, child: child),
                );
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: refresh,
              child: RevealScope(
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.md,
                    AppSpacing.gutter,
                    bottomPad + AppSpacing.xl,
                  ),
                  children: [
                    card(_StatusCard(request: r)),
                    card(_ItemsCard(request: r)),
                    if (r.notes != null)
                      card(HhCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BulkCardTitle('Your notes'),
                            const SizedBox(height: AppSpacing.sm),
                            Text(r.notes!, style: AppTextStyles.bodyMd),
                          ],
                        ),
                      )),
                    if (r.quote != null) card(_QuoteCard(quote: r.quote!)),
                    if (r.invoice != null)
                      card(_InvoiceCard(requestId: r.id, invoice: r.invoice!)),
                    card(_PaymentCard(request: r)),
                  ],
                ),
              ),
            );
          },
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
    final facts = <(String, String)>[
      if (r.businessName.isNotEmpty) ('Business', r.businessName),
      if (r.email != null) ('Email', r.email!),
      if (r.phone != null) ('Phone', r.phone!),
      if (r.createdAt != null) ('Sent on', _date(r.createdAt)),
    ];
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BulkCardTitle(
            'Status',
            trailing: BulkPill.status(r.status, r.statusLabel),
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (var f = 0; f < facts.length; f++)
              HhKeyValueRow(
                label: facts[f].$1,
                value: facts[f].$2,
                divider: f < facts.length - 1,
                padding: const EdgeInsets.symmetric(vertical: 10),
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
              style: AppTextStyles.bodySm,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            Text('No items on this request.', style: AppTextStyles.bodyMd),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.xl, indent: 52),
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
                        style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  '× ${items[i].qty}',
                  style: AppTextStyles.priceMd.copyWith(fontSize: 14.5),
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
                    style: AppTextStyles.bodySm,
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final l in q.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.name,
                          style: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l.qty} × ${CurrencyFormatter.precise(l.unitPrice)}',
                          style: AppTextStyles.bodySm.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    CurrencyFormatter.precise(l.lineTotal),
                    style: AppTextStyles.priceMd.copyWith(fontSize: 13.5),
                  ),
                ],
              ),
            ),
          const Divider(height: AppSpacing.md),
          HhKeyValueRow(
            label: 'Subtotal',
            value: CurrencyFormatter.precise(q.subtotal),
          ),
          if (q.discount > 0)
            HhKeyValueRow(
              label: 'Discount',
              value: '−${CurrencyFormatter.precise(q.discount)}',
              valueColor: AppColors.success,
            ),
          HhKeyValueRow(
            label: 'Delivery',
            value: q.delivery > 0
                ? CurrencyFormatter.precise(q.delivery)
                : 'Free',
            valueColor: q.delivery > 0 ? null : AppColors.success,
          ),
          const Divider(height: AppSpacing.lg),
          HhKeyValueRow(
            label: 'Total',
            value: CurrencyFormatter.precise(q.total),
            emphasize: true,
          ),
          if (q.notes != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                q.notes!,
                style: AppTextStyles.bodySm.copyWith(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  size: 19,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.number.isEmpty ? 'Invoice' : 'Invoice ${inv.number}',
                      style: AppTextStyles.mono.copyWith(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (inv.issuedAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Issued ${_date(inv.issuedAt)}',
                        style: AppTextStyles.bodySm,
                      ),
                    ],
                  ],
                ),
              ),
              if (inv.total != null)
                Text(
                  CurrencyFormatter.precise(inv.total!),
                  style: AppTextStyles.priceMd.copyWith(fontSize: 15),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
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
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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
import '../../domain/bulk_request_models.dart';
import '../providers/bulk_requests_provider.dart';
import '../widgets/bulk_widgets.dart';

/// My bulk requests — every request the customer has sent, with its status
/// and, once priced, the quote total.
class BulkRequestsScreen extends ConsumerStatefulWidget {
  const BulkRequestsScreen({super.key});

  @override
  ConsumerState<BulkRequestsScreen> createState() => _BulkRequestsScreenState();
}

class _BulkRequestsScreenState extends ConsumerState<BulkRequestsScreen> {
  @override
  void initState() {
    super.initState();
    // The list is kept for the session; refresh it quietly on open so a status
    // the team changed meanwhile is not shown stale.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(bulkRequestsProvider).hasValue) {
        ref.read(bulkRequestsProvider.notifier).refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(bulkRequestsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(fallback: AppRoutes.profile),
        ),
        title: Text('My bulk requests', style: AppTextStyles.titleLg),
      ),
      body: HhNetworkAware(
        child: requests.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => HhConnectionState(
            issue: err is Failure && isConnectivityFailure(err)
                ? ConnectionIssue.offline
                : ConnectionIssue.serverDown,
            detail: "We couldn't load your bulk requests.",
            onRetry: () => ref.read(bulkRequestsProvider.notifier).refresh(),
          ),
          data: (rows) {
            if (rows.isEmpty) return const _NoRequests();
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ref.read(bulkRequestsProvider.notifier).refresh(),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: rows.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm + 2),
                itemBuilder: (_, i) => BulkRequestCard(
                  key: Key('bulk_request_${i}_card'),
                  request: rows[i],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NoRequests extends StatelessWidget {
  const _NoRequests();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.accentSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inventory_outlined,
                color: AppColors.accent,
                size: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('No bulk requests yet', style: AppTextStyles.titleMd),
            const SizedBox(height: 6),
            Text(
              "Need items in bulk? Send us a request and we'll email you a "
              'quote and invoice.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 220,
              child: AppButton(
                key: const Key('bulk_requests_start_btn'),
                label: 'Start a bulk order',
                onTap: () => context.push(AppRoutes.bulkOrder),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BulkRequestCard extends StatelessWidget {
  final BulkRequest request;
  const BulkRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final r = request;
    final count = r.items.length;
    final quote = r.quote;
    return HhCard(
      onTap: r.id.isEmpty
          ? null
          : () => context.push('${AppRoutes.bulkRequestDetail}/${r.id}'),
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.requestNumber.isEmpty
                            ? 'Bulk request'
                            : 'Request #${r.requestNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    BulkPill.status(r.status, r.statusLabel),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (r.businessName.isNotEmpty) r.businessName,
                    if (r.createdAt != null)
                      DateFormat('d MMM yyyy').format(r.createdAt!),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                ),
                if (r.items.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _FirstItemPreview(items: r.items),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$count ${count == 1 ? 'item' : 'items'} · ${r.totalQty} units',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12.5),
                      ),
                    ),
                    if (quote != null)
                      Text(
                        'Quote ${CurrencyFormatter.precise(quote.total)}',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The first requested line — picture, name and (for a product) brand — plus
/// how many more lines the request has.
class _FirstItemPreview extends StatelessWidget {
  final List<BulkRequestItem> items;
  const _FirstItemPreview({required this.items});

  @override
  Widget build(BuildContext context) {
    final first = items.first;
    final more = items.length - 1;
    return Row(
      children: [
        BulkItemIcon(
          name: first.name,
          imageUrl: first.imageUrl,
          isCustom: first.isCustom,
          isProduct: first.isProduct,
          size: 28,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: first.name,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (first.isProduct && first.brand != null)
                  TextSpan(text: ' · ${first.brand}'),
                if (more > 0) TextSpan(text: '  +$more more'),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

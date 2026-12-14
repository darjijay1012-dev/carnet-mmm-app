import 'dart:math' as math;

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
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/reveal.dart';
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
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.md,
      AppSpacing.gutter,
      MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(
        title: 'My bulk requests',
        backFallback: AppRoutes.profile,
      ),
      body: HhNetworkAware(
        child: requests.when(
          skipLoadingOnRefresh: true,
          loading: () => ListView.separated(
            padding: padding,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, _) => HhShimmerBox(
              height: 150,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
          ),
          error: (err, _) => HhConnectionState(
            issue: err is Failure && isConnectivityFailure(err)
                ? ConnectionIssue.offline
                : ConnectionIssue.serverDown,
            detail: "We couldn't load your bulk requests.",
            onRetry: () => ref.read(bulkRequestsProvider.notifier).refresh(),
          ),
          data: (rows) {
            if (rows.isEmpty) {
              return HhEmptyView(
                icon: Icons.inventory_outlined,
                title: 'No bulk requests yet',
                message: "Need items in bulk? Send us a request and we'll "
                    'email you a quote and invoice.',
                action: AppButton(
                  key: const Key('bulk_requests_start_btn'),
                  label: 'Start a bulk order',
                  fullWidth: false,
                  size: AppButtonSize.medium,
                  onTap: () => context.push(AppRoutes.bulkOrder),
                ),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () => ref.read(bulkRequestsProvider.notifier).refresh(),
              child: RevealScope(
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: padding,
                  itemCount: rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) => Reveal(
                    index: math.min(i, 8),
                    child: BulkRequestCard(
                      key: Key('bulk_request_${i}_card'),
                      request: rows[i],
                    ),
                  ),
                ),
              ),
            );
          },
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
    final meta = [
      if (r.businessName.isNotEmpty) r.businessName,
      if (r.createdAt != null) DateFormat('d MMM yyyy').format(r.createdAt!),
    ].join(' · ');
    return HhCard(
      onTap: r.id.isEmpty
          ? null
          : () => context.push('${AppRoutes.bulkRequestDetail}/${r.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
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
                        style: AppTextStyles.labelLg.copyWith(fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    BulkPill.status(r.status, r.statusLabel),
                  ],
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySm,
                  ),
                ],
                if (r.items.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _FirstItemPreview(items: r.items),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$count ${count == 1 ? 'item' : 'items'} · ${r.totalQty} units',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                  ),
                ),
                if (quote != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Quote  ',
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextSpan(
                          text: CurrencyFormatter.precise(quote.total),
                          style: AppTextStyles.priceMd.copyWith(fontSize: 15),
                        ),
                      ],
                    ),
                  )
                else if (r.id.isNotEmpty)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
              ],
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          BulkItemIcon(
            name: first.name,
            imageUrl: first.imageUrl,
            isCustom: first.isCustom,
            isProduct: first.isProduct,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.md - 2),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: first.name,
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (first.isProduct && first.brand != null)
                    TextSpan(text: ' · ${first.brand}'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySm,
            ),
          ),
          if (more > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              '+$more more',
              style: AppTextStyles.labelMd.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

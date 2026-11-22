import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../categories/presentation/screens/sub_category_screen.dart';
import '../../../products/presentation/providers/products_providers.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query =
        GoRouterState.of(context).uri.queryParameters['q']?.trim() ?? '';
    final provider = productListControllerProvider(
      search: query.isEmpty ? null : query,
    );
    final state = ref.watch(provider);
    final count = state.valueOrNull?.items.length ?? 0;
    final hasMore = state.valueOrNull?.hasMore ?? false;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Semantics(
                    label: 'Back',
                    child: HhBackButton(key: const Key('searchResults_backButton')),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.divider, width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 16,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              query.isEmpty ? 'All products' : query,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Semantics(
                    label: 'Filter',
                    child: HhIconButton(
                      key: const Key('search_results_filter_btn'),
                      icon: Icons.tune_rounded,
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const FilterSheet(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$count${hasMore ? '+' : ''}',
                          style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                        ),
                        TextSpan(
                          text: query.isEmpty
                              ? ' results'
                              : " results for '$query'",
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    key: const Key('search_results_sort_btn'),
                    children: [
                      Text(
                        'Sort: Relevance',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                      ),
                      const Icon(
                        Icons.expand_more_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  // Two hardcoded "active" filter chips (School Stationery,
                  // ₹0–₹500) used to sit here on every search although no
                  // filter was applied; removed so results aren't misdescribed.
                  const HhChip(
                    key: Key('search_results_more_filters_chip'),
                    label: 'More Filters',
                    variant: HhChipVariant.outline,
                    leadingIcon: Icons.tune_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: AsyncStateView<ProductListState>(
                value: state,
                onRetry: () => ref.invalidate(provider),
                isEmpty: (s) => s.items.isEmpty,
                emptyIcon: Icons.search_off_rounded,
                emptyTitle: 'No results found',
                emptyMessage: query.isEmpty
                    ? 'Start typing to search the catalogue.'
                    : 'No products match "$query". Try a different search.',
                loading: (_) => GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => const HhShimmerBox(
                    height: double.infinity,
                    borderRadius:
                        BorderRadius.all(Radius.circular(AppRadius.lg)),
                  ),
                ),
                // Results used to stop at the first page. Fetch the next one
                // as the user scrolls near the end, like the product listing
                // (loadMore is re-entrancy guarded by `loadingMore`).
                data: (s) => NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (s.hasMore && n.metrics.extentAfter < 600) {
                      ref.read(provider.notifier).loadMore();
                    }
                    return false;
                  },
                  child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: s.items.length,
                  itemBuilder: (_, i) {
                    final p = s.items[i];
                    return ProductCard(
                      key: ValueKey('searchResults_productCard_${p.id}'),
                      product: p,
                      onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                    );
                  },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

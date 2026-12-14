import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../categories/presentation/screens/sub_category_screen.dart';
import '../../../products/presentation/providers/products_providers.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  static const double _barHeight = 66;

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.search);
    }
  }

  Future<void> _quickAdd(BuildContext context, WidgetRef ref, Product p) async {
    final res = await ref.read(cartProvider.notifier).addProduct(p);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        res.fold(
          (f) => SnackBar(
            backgroundColor: AppColors.error,
            content: Text(f.message),
          ),
          (_) => SnackBar(
            content: Text('${p.name} added to cart'),
            action: SnackBarAction(
              label: 'View',
              onPressed: () => context.go(AppRoutes.cart),
            ),
          ),
        ),
      );
  }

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
    final top = MediaQuery.paddingOf(context).top;
    final headerH = top + _barHeight;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: AsyncStateView<ProductListState>(
              value: state,
              onRetry: () => ref.invalidate(provider),
              isEmpty: (s) => s.items.isEmpty,
              emptyIcon: Icons.search_off_rounded,
              emptyTitle: 'No results found',
              emptyMessage: query.isEmpty
                  ? 'Start typing to search the catalogue.'
                  : 'Nothing matches “$query”. Try a shorter or different word.',
              loading: (_) => _ResultsGrid(
                topInset: headerH,
                header: const SizedBox(height: 20),
                itemCount: 6,
                itemBuilder: (_, w) => _CardSkeleton(size: w),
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
                child: RevealScope(
                  child: _ResultsGrid(
                    topInset: headerH,
                    header: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$count${hasMore ? '+' : ''}',
                            style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                          ),
                          TextSpan(
                            text: query.isEmpty
                                ? ' results'
                                : ' results for “$query”',
                            style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    itemCount: s.items.length,
                    itemBuilder: (i, _) {
                      final p = s.items[i];
                      return Reveal(
                        index: math.min(i, 8),
                        child: ProductCard(
                          key: ValueKey('searchResults_productCard_${p.id}'),
                          product: p,
                          onAddToCart: () => _quickAdd(context, ref, p),
                          onTap: () =>
                              context.push('${AppRoutes.product}/${p.id}'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          // Frosted header; results scroll beneath it.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Glass(
              tone: GlassTone.canvas,
              border: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  top + AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: SizedBox(
                  height: _barHeight - AppSpacing.md,
                  child: Row(
                    children: [
                      Expanded(
                        child: _QueryPill(
                          query: query,
                          onBack: () => _back(context),
                          onEdit: () => _back(context),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Semantics(
                        label: 'Filter',
                        child: HhIconButton(
                          key: const Key('search_results_filter_btn'),
                          icon: Icons.tune_rounded,
                          size: 50,
                          circle: false,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The current query in a pill, with back inside it on the left and a clear
/// button on the right that returns to the search field.
class _QueryPill extends StatelessWidget {
  final String query;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  const _QueryPill({
    required this.query,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Semantics(
            label: 'Back',
            button: true,
            child: HhIconButton(
              key: const Key('searchResults_backButton'),
              icon: Icons.arrow_back_ios_new_rounded,
              iconSize: 16,
              background: Colors.transparent,
              onTap: onBack,
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onEdit,
              child: Text(
                query.isEmpty ? 'All products' : query,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: AppTextStyles.labelLg.copyWith(fontSize: 15),
              ),
            ),
          ),
          if (query.isNotEmpty)
            Semantics(
              button: true,
              label: 'Change search',
              child: PressableScale(
                pressedScale: 0.85,
                onTap: onEdit,
                child: Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grid of square-photo product cards below a header line, offset to clear
/// the frosted bar.
class _ResultsGrid extends StatelessWidget {
  final double topInset;
  final Widget header;
  final int itemCount;
  final Widget Function(int index, double itemWidth) itemBuilder;

  const _ResultsGrid({
    required this.topInset,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.gridColumns(context);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final itemW =
            (c.maxWidth - AppSpacing.gutter * 2 - gap * (cols - 1)) / cols;
        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                topInset + AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.lg,
              ),
              sliver: SliverToBoxAdapter(child: header),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: AppSpacing.lg,
                  mainAxisExtent: itemW + 112,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => itemBuilder(i, itemW),
                  childCount: itemCount,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  final double size;
  const _CardSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HhShimmerBox(
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        ),
        const SizedBox(height: 12),
        const HhShimmerBox(width: 60, height: 10),
        const SizedBox(height: 8),
        const HhShimmerBox(width: double.infinity, height: 12),
        const SizedBox(height: 10),
        const HhShimmerBox(width: 70, height: 16),
      ],
    );
  }
}

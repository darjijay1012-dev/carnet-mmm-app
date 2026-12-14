import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../categories/presentation/screens/sub_category_screen.dart';
import '../../../products/presentation/providers/products_providers.dart';

/// Sort orders offered as chips above the results; `null` keeps the
/// server's relevance order.
const _sorts = <(String?, String)>[
  (null, 'Best match'),
  ('price_asc', 'Price: low'),
  ('price_desc', 'Price: high'),
  ('rating', 'Top rated'),
  ('newest', 'Newest'),
];

/// Results for a query: the field stays where it was on Search (navy header),
/// sort chips and a count sit at the top of the paper sheet, then the grid.
class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  String? _sort;

  void _back() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.search);
    }
  }

  Future<void> _quickAdd(Product p) async {
    final res = await ref.read(cartProvider.notifier).addProduct(p);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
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

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query =
        GoRouterState.of(context).uri.queryParameters['q']?.trim() ?? '';
    final provider = productListControllerProvider(
      search: query.isEmpty ? null : query,
      sort: _sort,
    );
    final state = ref.watch(provider);
    final count = state.valueOrNull?.items.length ?? 0;
    final hasMore = state.valueOrNull?.hasMore ?? false;
    final top = MediaQuery.paddingOf(context).top;

    final countLine = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$count${hasMore ? '+' : ''}',
            style: AppTextStyles.labelMd.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          TextSpan(
            text: query.isEmpty ? ' products' : ' results for “$query”',
            style: AppTextStyles.labelMd.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // Navy header: the query in the same white field as on Search,
            // so moving between the two screens doesn't shift it.
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: RuledPaper()),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      top + AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl + AppSpacing.xxl,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _QueryPill(
                            query: query,
                            onBack: _back,
                            onEdit: _back,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        GlassIconButton(
                          key: const Key('search_results_filter_btn'),
                          icon: Icons.tune_rounded,
                          tone: GlassTone.onNavy,
                          size: 50,
                          semanticLabel: 'Filter',
                          onTap: _openFilters,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -AppSpacing.xxl),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.sheet),
                  ),
                  child: ColoredBox(
                    color: AppColors.background,
                    child: Column(
                      children: [
                        _SortRow(
                          selected: _sort,
                          onSelect: (s) => setState(() => _sort = s),
                        ),
                        Expanded(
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
                              header: const HhShimmerBox(
                                width: 150,
                                height: 12,
                              ),
                              itemCount: 6,
                              itemBuilder: (_, w) => _CardSkeleton(size: w),
                            ),
                            // Fetch the next page as the user nears the end
                            // (loadMore is re-entrancy guarded).
                            data: (s) => NotificationListener<ScrollNotification>(
                              onNotification: (n) {
                                if (s.hasMore && n.metrics.extentAfter < 600) {
                                  ref.read(provider.notifier).loadMore();
                                }
                                return false;
                              },
                              child: RevealScope(
                                child: _ResultsGrid(
                                  header: countLine,
                                  itemCount: s.items.length,
                                  itemBuilder: (i, _) {
                                    final p = s.items[i];
                                    return Reveal(
                                      index: math.min(i, 8),
                                      child: ProductCard(
                                        key: ValueKey(
                                          'searchResults_productCard_${p.id}',
                                        ),
                                        product: p,
                                        hero: true,
                                        onAddToCart: () => _quickAdd(p),
                                        onTap: () => context.push(
                                          '${AppRoutes.product}/${p.id}',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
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
      ),
    );
  }
}

/// Horizontal row of sort chips at the top of the results sheet.
class _SortRow extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelect;
  const _SortRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34 + AppSpacing.lg + AppSpacing.sm,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.lg,
          AppSpacing.gutter,
          AppSpacing.sm,
        ),
        itemCount: _sorts.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final (key, label) = _sorts[i];
          return HhChip(
            key: Key('search_results_sort_${key ?? 'relevance'}_chip'),
            label: label,
            variant: key == selected
                ? HhChipVariant.active
                : HhChipVariant.outline,
            onTap: () => onSelect(key),
          );
        },
      ),
    );
  }
}

/// The current query in the white field, with back inside it on the left and
/// a clear button on the right that returns to the search field.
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
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 10),
            spreadRadius: -10,
          ),
        ],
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
              color: AppColors.textPrimary,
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
                style: AppTextStyles.bodyLg.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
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
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      gradient: AppColors.inkButton,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.textOnPrimary,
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

/// Grid of square-photo product cards below a header line.
class _ResultsGrid extends StatelessWidget {
  final Widget header;
  final int itemCount;
  final Widget Function(int index, double itemWidth) itemBuilder;

  const _ResultsGrid({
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
                AppSpacing.sm,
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

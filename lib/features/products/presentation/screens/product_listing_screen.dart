import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/products_providers.dart';

const _sortOptions = <String, String>{
  'popular': 'Popularity',
  'price_asc': 'Price: low to high',
  'price_desc': 'Price: high to low',
  'rating': 'Rating',
  'newest': 'Newest',
};

/// Grid spacing; the card extent is its width plus the details block under
/// the square photo (see `ProductCard`).
const double _gap = 14;
const double _detailsExtent = 112;

class ProductListingScreen extends ConsumerStatefulWidget {
  const ProductListingScreen({super.key});

  @override
  ConsumerState<ProductListingScreen> createState() =>
      _ProductListingScreenState();
}

class _ProductListingScreenState extends ConsumerState<ProductListingScreen> {
  final _scroll = ScrollController();
  String? _category;
  String? _search;
  String _title = 'Products';
  String _sort = 'popular';
  bool _readParams = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readParams) return;
    final q = GoRouterState.of(context).uri.queryParameters;
    _category = q['category'];
    _search = q['search'];
    _title =
        q['title'] ?? (q['search'] != null ? 'Search results' : 'Products');
    _readParams = true;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _quickAdd(Product p) async {
    final res = await ref.read(cartProvider.notifier).addProduct(p);
    if (!mounted) return;
    res.fold(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            content: Text(
              failure.message,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            content: Text(
              '${p.name} added to cart',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
    );
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent * 0.8) {
      ref
          .read(
            productListControllerProvider(
              category: _category,
              search: _search,
              sort: _sort,
            ).notifier,
          )
          .loadMore();
    }
  }

  void _openSort() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => _SortSheet(
        selected: _sort,
        onSelect: (key) {
          setState(() => _sort = key);
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  String _subtitle(ProductListState? s) {
    final sort = _sortOptions[_sort] ?? 'Sort';
    if (s == null) return sort;
    final n = s.items.length;
    final noun = n == 1 && !s.hasMore ? 'product' : 'products';
    return '$n${s.hasMore ? '+' : ''} $noun · $sort';
  }

  @override
  Widget build(BuildContext context) {
    final provider = productListControllerProvider(
      category: _category,
      search: _search,
      sort: _sort,
    );
    final state = ref.watch(provider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: _title,
        subtitle: _subtitle(state.valueOrNull),
        actions: [
          Semantics(
            label: 'Sort',
            button: true,
            child: HhIconButton(
              key: const Key('product_listing_sort_btn'),
              icon: Icons.swap_vert_rounded,
              onTap: _openSort,
            ),
          ),
        ],
      ),
      body: AsyncStateView<ProductListState>(
        value: state,
        onRetry: () => ref.invalidate(provider),
        isEmpty: (s) => s.items.isEmpty,
        emptyIcon: Icons.search_off_rounded,
        emptyTitle: 'No products found',
        emptyMessage: _search != null
            ? 'No results for "$_search". Try a different search.'
            : 'There are no products in this list yet.',
        loading: (_) => const _GridSkeleton(),
        data: (s) => RevealScope(
          child: LayoutBuilder(
            builder: (context, c) {
              final cols = Responsive.gridColumns(context);
              final itemW = _itemWidth(c.maxWidth, cols);
              return GridView.builder(
                controller: _scroll,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
                ),
                gridDelegate: _gridDelegate(cols, itemW),
                itemCount: s.items.length + (s.loadingMore ? cols : 0),
                itemBuilder: (_, i) {
                  if (i >= s.items.length) {
                    return _CardSkeleton(size: itemW);
                  }
                  final p = s.items[i];
                  return Reveal(
                    index: math.min(i, 8),
                    child: ProductCard(
                      product: p,
                      onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                      onAddToCart: () => _quickAdd(p),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

double _itemWidth(double maxWidth, int cols) =>
    (maxWidth - AppSpacing.gutter * 2 - _gap * (cols - 1)) / cols;

SliverGridDelegate _gridDelegate(int cols, double itemW) =>
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: cols,
      crossAxisSpacing: _gap,
      mainAxisSpacing: AppSpacing.lg,
      mainAxisExtent: itemW + _detailsExtent,
    );

/// "Sort by" sheet: one selectable row per order; choosing one applies it.
class _SortSheet extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _SortSheet({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.md,
              ),
              child: Text('Sort by', style: AppTextStyles.titleLg),
            ),
            for (final e in _sortOptions.entries)
              _SortRow(
                label: e.value,
                selected: selected == e.key,
                onTap: () => onSelect(e.key),
              ),
          ],
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SortRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs + 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AnimatedContainer(
              duration: AppMotion.base,
              curve: AppMotion.emphasized,
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              decoration: BoxDecoration(
                color: selected ? AppColors.primarySurface : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyles.labelLg.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.base,
                    switchInCurve: AppMotion.spring,
                    transitionBuilder: (child, a) =>
                        ScaleTransition(scale: a, child: child),
                    child: selected
                        ? Container(
                            key: const ValueKey('on'),
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: AppColors.textOnPrimary,
                            ),
                          )
                        : const SizedBox(key: ValueKey('off'), width: 22),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.gridColumns(context);
    return LayoutBuilder(
      builder: (context, c) {
        final itemW = _itemWidth(c.maxWidth, cols);
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            0,
          ),
          gridDelegate: _gridDelegate(cols, itemW),
          itemCount: cols * 3,
          itemBuilder: (_, _) => _CardSkeleton(size: itemW),
        );
      },
    );
  }
}

/// A product card's shape in shimmer: square photo, brand, name, price.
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

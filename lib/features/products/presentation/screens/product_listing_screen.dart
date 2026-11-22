import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/models/product.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/products_providers.dart';

const _sortOptions = <String, String>{
  'popular': 'Popularity',
  'price_asc': 'Price: Low to High',
  'price_desc': 'Price: High to Low',
  'rating': 'Rating',
  'newest': 'Newest',
};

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
    _title = q['title'] ?? (q['search'] != null ? 'Search results' : 'Products');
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
        ..showSnackBar(SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            failure.message,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textOnPrimary),
          ),
        )),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          content: Text(
            '${p.name} added to cart',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textOnPrimary),
          ),
        )),
    );
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent * 0.8) {
      ref
          .read(productListControllerProvider(
            category: _category,
            search: _search,
            sort: _sort,
          ).notifier)
          .loadMore();
    }
  }

  void _openSort() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text('Sort by', style: AppTextStyles.titleMd),
            const SizedBox(height: AppSpacing.sm),
            for (final e in _sortOptions.entries)
              ListTile(
                title: Text(
                  e.value,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                trailing: _sort == e.key
                    ? const Icon(Icons.check_rounded, color: AppColors.accent)
                    : null,
                onTap: () {
                  setState(() => _sort = e.key);
                  Navigator.of(context).pop();
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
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
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text(
          _title,
          style: AppTextStyles.labelLg.copyWith(fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          HhIconButton(
            key: const Key('product_listing_sort_btn'),
            icon: Icons.swap_vert_rounded,
            onTap: _openSort,
          ),
          const SizedBox(width: AppSpacing.sm),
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
        data: (s) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
              child: Row(
                children: [
                  Text(
                    '${s.items.length}${s.hasMore ? '+' : ''} ${s.items.length == 1 && !s.hasMore ? 'product' : 'products'}',
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _openSort,
                    child: Row(
                      children: [
                        Text(
                          _sortOptions[_sort] ?? 'Sort',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                        ),
                        const Icon(Icons.expand_more_rounded,
                            size: 16, color: AppColors.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                itemCount: s.items.length + (s.loadingMore ? 2 : 0),
                itemBuilder: (_, i) {
                  if (i >= s.items.length) {
                    return const HhShimmerBox(
                      height: double.infinity,
                      borderRadius:
                          BorderRadius.all(Radius.circular(AppRadius.lg)),
                    );
                  }
                  final p = s.items[i];
                  return ProductCard(
                    product: p,
                    onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                    onAddToCart: () => _quickAdd(p),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.62,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => const HhShimmerBox(
          height: double.infinity,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      );
}

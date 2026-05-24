import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/models/product.dart';
import '../../../../core/network/network_providers.dart';
import '../../data/products_repository.dart';
import '../../domain/product_models.dart';

part 'products_providers.g.dart';

@riverpod
ProductsRepository productsRepository(ProductsRepositoryRef ref) =>
    ProductsRepository(ref.watch(dioProvider));

/// Home-screen collections (best sellers / new arrivals / back to school).
@riverpod
Future<List<ProductCollection>> homeCollections(HomeCollectionsRef ref) async {
  final res = await ref.watch(productsRepositoryProvider).collections();
  return res.fold((failure) => throw failure, (data) => data);
}

/// Full product detail for the PDP, keyed by id or slug.
@riverpod
Future<ProductDetail> productDetail(
  ProductDetailRef ref,
  String idOrSlug,
) async {
  final res = await ref.watch(productsRepositoryProvider).getProduct(idOrSlug);
  return res.fold((failure) => throw failure, (data) => data);
}

/// Accumulated state for the cursor-paginated product listing.
class ProductListState {
  final List<Product> items;
  final String? cursor;
  final bool hasMore;
  final bool loadingMore;

  const ProductListState({
    this.items = const [],
    this.cursor,
    this.hasMore = false,
    this.loadingMore = false,
  });

  ProductListState copyWith({
    List<Product>? items,
    String? cursor,
    bool? hasMore,
    bool? loadingMore,
  }) =>
      ProductListState(
        items: items ?? this.items,
        cursor: cursor ?? this.cursor,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

/// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
/// appends the next cursor page. Filters are passed as provider-family args.
@riverpod
class ProductListController extends _$ProductListController {
  String? _category;
  String? _subcategory;
  String? _search;
  String? _sort;

  @override
  Future<ProductListState> build({
    String? category,
    String? subcategory,
    String? search,
    String? sort,
  }) async {
    _category = category;
    _subcategory = subcategory;
    _search = search;
    _sort = sort;
    final res = await ref.watch(productsRepositoryProvider).listProducts(
          category: category,
          subcategory: subcategory,
          search: search,
          sort: sort,
        );
    return res.fold(
      (failure) => throw failure,
      (page) => ProductListState(
        items: page.items,
        cursor: page.cursor,
        hasMore: page.hasMore,
      ),
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    final res = await ref.read(productsRepositoryProvider).listProducts(
          category: _category,
          subcategory: _subcategory,
          search: _search,
          sort: _sort,
          cursor: current.cursor,
        );
    state = AsyncData(
      res.fold(
        (failure) => current.copyWith(loadingMore: false),
        (page) => ProductListState(
          items: [...current.items, ...page.items],
          cursor: page.cursor,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      ),
    );
  }
}

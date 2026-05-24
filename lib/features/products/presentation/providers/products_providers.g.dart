// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'products_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$productsRepositoryHash() =>
    r'74034c0148f2efbb8102aebe01d13012c3299738';

/// See also [productsRepository].
@ProviderFor(productsRepository)
final productsRepositoryProvider =
    AutoDisposeProvider<ProductsRepository>.internal(
  productsRepository,
  name: r'productsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$productsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ProductsRepositoryRef = AutoDisposeProviderRef<ProductsRepository>;
String _$homeCollectionsHash() => r'699ec2bee078f8fe1c1cc893129cf9cd060ab471';

/// Home-screen collections (best sellers / new arrivals / back to school).
///
/// Copied from [homeCollections].
@ProviderFor(homeCollections)
final homeCollectionsProvider =
    AutoDisposeFutureProvider<List<ProductCollection>>.internal(
  homeCollections,
  name: r'homeCollectionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$homeCollectionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef HomeCollectionsRef
    = AutoDisposeFutureProviderRef<List<ProductCollection>>;
String _$productDetailHash() => r'808f75e69b2ec5d20d3d53d682d10a48c43b6f52';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Full product detail for the PDP, keyed by id or slug.
///
/// Copied from [productDetail].
@ProviderFor(productDetail)
const productDetailProvider = ProductDetailFamily();

/// Full product detail for the PDP, keyed by id or slug.
///
/// Copied from [productDetail].
class ProductDetailFamily extends Family<AsyncValue<ProductDetail>> {
  /// Full product detail for the PDP, keyed by id or slug.
  ///
  /// Copied from [productDetail].
  const ProductDetailFamily();

  /// Full product detail for the PDP, keyed by id or slug.
  ///
  /// Copied from [productDetail].
  ProductDetailProvider call(
    String idOrSlug,
  ) {
    return ProductDetailProvider(
      idOrSlug,
    );
  }

  @override
  ProductDetailProvider getProviderOverride(
    covariant ProductDetailProvider provider,
  ) {
    return call(
      provider.idOrSlug,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'productDetailProvider';
}

/// Full product detail for the PDP, keyed by id or slug.
///
/// Copied from [productDetail].
class ProductDetailProvider extends AutoDisposeFutureProvider<ProductDetail> {
  /// Full product detail for the PDP, keyed by id or slug.
  ///
  /// Copied from [productDetail].
  ProductDetailProvider(
    String idOrSlug,
  ) : this._internal(
          (ref) => productDetail(
            ref as ProductDetailRef,
            idOrSlug,
          ),
          from: productDetailProvider,
          name: r'productDetailProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$productDetailHash,
          dependencies: ProductDetailFamily._dependencies,
          allTransitiveDependencies:
              ProductDetailFamily._allTransitiveDependencies,
          idOrSlug: idOrSlug,
        );

  ProductDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.idOrSlug,
  }) : super.internal();

  final String idOrSlug;

  @override
  Override overrideWith(
    FutureOr<ProductDetail> Function(ProductDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProductDetailProvider._internal(
        (ref) => create(ref as ProductDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        idOrSlug: idOrSlug,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<ProductDetail> createElement() {
    return _ProductDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductDetailProvider && other.idOrSlug == idOrSlug;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, idOrSlug.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProductDetailRef on AutoDisposeFutureProviderRef<ProductDetail> {
  /// The parameter `idOrSlug` of this provider.
  String get idOrSlug;
}

class _ProductDetailProviderElement
    extends AutoDisposeFutureProviderElement<ProductDetail>
    with ProductDetailRef {
  _ProductDetailProviderElement(super.provider);

  @override
  String get idOrSlug => (origin as ProductDetailProvider).idOrSlug;
}

String _$productListControllerHash() =>
    r'14dbb68c4df365bba1ec37805aedef1171ae0bb8';

abstract class _$ProductListController
    extends BuildlessAutoDisposeAsyncNotifier<ProductListState> {
  late final String? category;
  late final String? subcategory;
  late final String? search;
  late final String? sort;

  FutureOr<ProductListState> build({
    String? category,
    String? subcategory,
    String? search,
    String? sort,
  });
}

/// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
/// appends the next cursor page. Filters are passed as provider-family args.
///
/// Copied from [ProductListController].
@ProviderFor(ProductListController)
const productListControllerProvider = ProductListControllerFamily();

/// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
/// appends the next cursor page. Filters are passed as provider-family args.
///
/// Copied from [ProductListController].
class ProductListControllerFamily extends Family<AsyncValue<ProductListState>> {
  /// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
  /// appends the next cursor page. Filters are passed as provider-family args.
  ///
  /// Copied from [ProductListController].
  const ProductListControllerFamily();

  /// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
  /// appends the next cursor page. Filters are passed as provider-family args.
  ///
  /// Copied from [ProductListController].
  ProductListControllerProvider call({
    String? category,
    String? subcategory,
    String? search,
    String? sort,
  }) {
    return ProductListControllerProvider(
      category: category,
      subcategory: subcategory,
      search: search,
      sort: sort,
    );
  }

  @override
  ProductListControllerProvider getProviderOverride(
    covariant ProductListControllerProvider provider,
  ) {
    return call(
      category: provider.category,
      subcategory: provider.subcategory,
      search: provider.search,
      sort: provider.sort,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'productListControllerProvider';
}

/// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
/// appends the next cursor page. Filters are passed as provider-family args.
///
/// Copied from [ProductListController].
class ProductListControllerProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ProductListController,
        ProductListState> {
  /// Infinite-scroll product listing. The first page loads in `build`; `loadMore`
  /// appends the next cursor page. Filters are passed as provider-family args.
  ///
  /// Copied from [ProductListController].
  ProductListControllerProvider({
    String? category,
    String? subcategory,
    String? search,
    String? sort,
  }) : this._internal(
          () => ProductListController()
            ..category = category
            ..subcategory = subcategory
            ..search = search
            ..sort = sort,
          from: productListControllerProvider,
          name: r'productListControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$productListControllerHash,
          dependencies: ProductListControllerFamily._dependencies,
          allTransitiveDependencies:
              ProductListControllerFamily._allTransitiveDependencies,
          category: category,
          subcategory: subcategory,
          search: search,
          sort: sort,
        );

  ProductListControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.category,
    required this.subcategory,
    required this.search,
    required this.sort,
  }) : super.internal();

  final String? category;
  final String? subcategory;
  final String? search;
  final String? sort;

  @override
  FutureOr<ProductListState> runNotifierBuild(
    covariant ProductListController notifier,
  ) {
    return notifier.build(
      category: category,
      subcategory: subcategory,
      search: search,
      sort: sort,
    );
  }

  @override
  Override overrideWith(ProductListController Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProductListControllerProvider._internal(
        () => create()
          ..category = category
          ..subcategory = subcategory
          ..search = search
          ..sort = sort,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        category: category,
        subcategory: subcategory,
        search: search,
        sort: sort,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ProductListController,
      ProductListState> createElement() {
    return _ProductListControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductListControllerProvider &&
        other.category == category &&
        other.subcategory == subcategory &&
        other.search == search &&
        other.sort == sort;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, category.hashCode);
    hash = _SystemHash.combine(hash, subcategory.hashCode);
    hash = _SystemHash.combine(hash, search.hashCode);
    hash = _SystemHash.combine(hash, sort.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProductListControllerRef
    on AutoDisposeAsyncNotifierProviderRef<ProductListState> {
  /// The parameter `category` of this provider.
  String? get category;

  /// The parameter `subcategory` of this provider.
  String? get subcategory;

  /// The parameter `search` of this provider.
  String? get search;

  /// The parameter `sort` of this provider.
  String? get sort;
}

class _ProductListControllerProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ProductListController,
        ProductListState> with ProductListControllerRef {
  _ProductListControllerProviderElement(super.provider);

  @override
  String? get category => (origin as ProductListControllerProvider).category;
  @override
  String? get subcategory =>
      (origin as ProductListControllerProvider).subcategory;
  @override
  String? get search => (origin as ProductListControllerProvider).search;
  @override
  String? get sort => (origin as ProductListControllerProvider).sort;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$categoriesRepositoryHash() =>
    r'7aaf6fb413790a5e13badc058693d65b9b01b6c8';

/// See also [categoriesRepository].
@ProviderFor(categoriesRepository)
final categoriesRepositoryProvider =
    AutoDisposeProvider<CategoriesRepository>.internal(
  categoriesRepository,
  name: r'categoriesRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoriesRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CategoriesRepositoryRef = AutoDisposeProviderRef<CategoriesRepository>;
String _$categoriesListHash() => r'063f2aea0716b9a20d35e72242f4131bbc5ae813';

/// See also [categoriesList].
@ProviderFor(categoriesList)
final categoriesListProvider =
    AutoDisposeFutureProvider<List<CategoryItem>>.internal(
  categoriesList,
  name: r'categoriesListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoriesListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CategoriesListRef = AutoDisposeFutureProviderRef<List<CategoryItem>>;
String _$categoryDetailHash() => r'458105a24e910fb978b659ef5e7a0024ee0e4bc4';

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

/// See also [categoryDetail].
@ProviderFor(categoryDetail)
const categoryDetailProvider = CategoryDetailFamily();

/// See also [categoryDetail].
class CategoryDetailFamily extends Family<AsyncValue<CategoryItem>> {
  /// See also [categoryDetail].
  const CategoryDetailFamily();

  /// See also [categoryDetail].
  CategoryDetailProvider call(
    String slug,
  ) {
    return CategoryDetailProvider(
      slug,
    );
  }

  @override
  CategoryDetailProvider getProviderOverride(
    covariant CategoryDetailProvider provider,
  ) {
    return call(
      provider.slug,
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
  String? get name => r'categoryDetailProvider';
}

/// See also [categoryDetail].
class CategoryDetailProvider extends AutoDisposeFutureProvider<CategoryItem> {
  /// See also [categoryDetail].
  CategoryDetailProvider(
    String slug,
  ) : this._internal(
          (ref) => categoryDetail(
            ref as CategoryDetailRef,
            slug,
          ),
          from: categoryDetailProvider,
          name: r'categoryDetailProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$categoryDetailHash,
          dependencies: CategoryDetailFamily._dependencies,
          allTransitiveDependencies:
              CategoryDetailFamily._allTransitiveDependencies,
          slug: slug,
        );

  CategoryDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.slug,
  }) : super.internal();

  final String slug;

  @override
  Override overrideWith(
    FutureOr<CategoryItem> Function(CategoryDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CategoryDetailProvider._internal(
        (ref) => create(ref as CategoryDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        slug: slug,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<CategoryItem> createElement() {
    return _CategoryDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryDetailProvider && other.slug == slug;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, slug.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin CategoryDetailRef on AutoDisposeFutureProviderRef<CategoryItem> {
  /// The parameter `slug` of this provider.
  String get slug;
}

class _CategoryDetailProviderElement
    extends AutoDisposeFutureProviderElement<CategoryItem>
    with CategoryDetailRef {
  _CategoryDetailProviderElement(super.provider);

  @override
  String get slug => (origin as CategoryDetailProvider).slug;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member

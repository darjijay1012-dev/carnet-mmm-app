import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:carnet/core/models/product.dart';
import 'package:carnet/core/network/api_failure.dart';
import 'package:carnet/features/bulk_requests/domain/bulk_request_draft.dart';
import 'package:carnet/features/bulk_requests/presentation/widgets/bulk_item_picker_sheet.dart';
import 'package:carnet/features/categories/domain/category_models.dart';
import 'package:carnet/features/categories/presentation/providers/categories_providers.dart';
import 'package:carnet/features/products/data/products_repository.dart';
import 'package:carnet/features/products/domain/product_models.dart';
import 'package:carnet/features/products/presentation/providers/products_providers.dart';

Product _p(String id, String name, String brand, String categoryId) => Product(
      id: id,
      name: name,
      brand: brand,
      mrp: 50,
      salePrice: 45,
      stock: 10,
      rating: 4,
      imageLabel: brand.toUpperCase(),
    );

/// Serves a tiny catalogue: search by name, or a category's products.
class FakeProductsRepository implements ProductsRepository {
  final searches = <String>[];
  final Map<String, List<Product>> byCategory = {
    'c_pen': [_p('p_pen', 'Gel Pen Blue', 'Cello', 'c_pen')],
    'c_nb': [_p('p_nb', 'Long Notebook', 'Classmate', 'c_nb')],
  };

  @override
  Future<Either<Failure, ProductPage>> listProducts({
    String? category,
    String? subcategory,
    List<String>? brands,
    num? minPrice,
    num? maxPrice,
    int? rating,
    String? sort,
    String? search,
    String? cursor,
    int limit = 20,
  }) async {
    final all = byCategory.values.expand((e) => e).toList();
    if (search != null) searches.add(search);
    final items = category != null
        ? byCategory[category] ?? const <Product>[]
        : all
            .where((p) =>
                p.name.toLowerCase().contains((search ?? '').toLowerCase()))
            .toList();
    return Right(ProductPage(items: items, hasMore: false));
  }

  @override
  Future<Either<Failure, List<ProductCollection>>> collections() async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ProductDetail>> getProduct(String idOrSlug) async =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late FakeProductsRepository repo;
  BulkDraftLine? picked;

  Future<void> open(WidgetTester tester) async {
    repo = FakeProductsRepository();
    picked = null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(repo),
          categoriesListProvider.overrideWith(
            (ref) async => const [
              CategoryItem(id: 'c_pen', slug: 'pens', name: 'Pens'),
              CategoryItem(id: 'c_nb', slug: 'notebooks', name: 'Notebooks'),
            ],
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  picked = await showBulkItemPicker(
                    context,
                    current: const BulkLineList(),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('searching the catalogue picks a product line (no price shown)',
      (tester) async {
    await open(tester);
    await tester.enterText(
        find.byKey(const Key('bulk_product_search_field')), 'gel');
    await tester.pump(const Duration(milliseconds: 200));
    expect(repo.searches, isEmpty, reason: 'debounced');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(repo.searches, ['gel']);

    expect(find.text('Gel Pen Blue'), findsOneWidget);
    expect(find.text('Cello'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
    expect(find.textContaining('45'), findsNothing);

    await tester.tap(find.byKey(const Key('bulk_product_p_pen_row')));
    await tester.pumpAndSettle();
    expect(picked?.key, 'prod:p_pen');
    expect(picked?.brand, 'Cello');
    expect(picked?.toJson(), {'productId': 'p_pen', 'qty': 1});
  });

  testWidgets('no match offers the typed text as a custom item',
      (tester) async {
    await open(tester);
    await tester.enterText(
        find.byKey(const Key('bulk_product_search_field')), 'stapler');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No products match "stapler".'), findsOneWidget);
    expect(find.text('Add "stapler" as a custom item'), findsOneWidget);
  });

  testWidgets('a category row adds the category, or opens its products',
      (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('bulk_category_c_nb_add')));
    await tester.pumpAndSettle();
    expect(picked?.key, 'cat:c_nb');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bulk_category_c_pen_row')));
    await tester.pumpAndSettle();
    expect(find.text('Gel Pen Blue'), findsOneWidget);
    expect(find.text('Long Notebook'), findsNothing);
    await tester.tap(find.byKey(const Key('bulk_product_p_pen_row')));
    await tester.pumpAndSettle();
    expect(picked?.key, 'prod:p_pen');
  });
}

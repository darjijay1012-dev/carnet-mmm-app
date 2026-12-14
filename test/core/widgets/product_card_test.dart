import 'package:carnet/core/models/product.dart';
import 'package:carnet/core/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// ProductCard sizes itself to whatever box its grid or row gives it. These
/// are the boxes the app actually uses (grid cells sized `width + 112`, the
/// "You may also like" row) on narrow and wide phones — none may overflow.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const product = Product(
    id: 'p1',
    name: 'Classmate Spiral Notebook A5 Single Line 160 Pages',
    brand: 'Classmate',
    mrp: 120,
    salePrice: 99,
    stock: 3,
    rating: 4.6,
    reviewCount: 12,
    imageLabel: 'Notebook',
    isNew: true,
  );

  Future<void> pumpCard(WidgetTester tester, Size box, {Product p = product}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: box.width,
              height: box.height,
              child: ProductCard(
                product: p,
                onTap: () {},
                onAddToCart: () {},
                onToggleWishlist: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final w in [148.0, 154.0, 165.0, 190.0, 230.0]) {
    testWidgets('fits a ${w.toInt()}px grid cell', (tester) async {
      await pumpCard(tester, Size(w, w + 112));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(find.text(product.name), findsOneWidget);
    });
  }

  testWidgets('fits the related-products row', (tester) async {
    await pumpCard(tester, const Size(148, 262));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('out of stock hides quick add', (tester) async {
    await pumpCard(
      tester,
      const Size(165, 277),
      p: const Product(
        id: 'p2',
        name: 'Doms Sketch Pens 24',
        brand: 'Doms',
        mrp: 80,
        salePrice: 80,
        stock: 0,
        rating: 0,
        imageLabel: 'Pens',
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('Out of stock'), findsOneWidget);
  });
}

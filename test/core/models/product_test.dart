import 'package:flutter_test/flutter_test.dart';

import 'package:carnet/core/models/product.dart';
import 'package:carnet/core/widgets/hh_product_placeholder.dart';

Product productWith({String name = 'Spiral Notebook A5', String brand = 'Classmate', int stock = 50}) {
  return Product(
    id: 'p_test',
    name: name,
    brand: brand,
    mrp: 120,
    salePrice: 85,
    stock: stock,
    rating: 4.2,
    reviewCount: 124,
    imageLabel: 'NOTEBOOK',
    imageVariant: HhPlaceholderVariant.cream,
  );
}

void main() {
  group('displayTitle', () {
    test('does not repeat a brand the name already starts with', () {
      // The catalogue name already leads with the brand, which is what produced
      // "Classmate Classmate Spiral Notebook A5" on the product page.
      final p = productWith(name: 'Classmate Spiral Notebook A5');
      expect(p.displayTitle, 'Classmate Spiral Notebook A5');
    });

    test('prepends the brand when the name does not carry it', () {
      final p = productWith(name: 'Spiral Notebook A5');
      expect(p.displayTitle, 'Classmate Spiral Notebook A5');
    });

    test('matches the brand case-insensitively', () {
      final p = productWith(name: 'CLASSMATE Spiral Notebook', brand: 'Classmate');
      expect(p.displayTitle, 'CLASSMATE Spiral Notebook');
    });

    test('does not treat a longer word that merely starts with the brand as a match', () {
      // "Classmates" is a different word; the brand should still be prepended.
      final p = productWith(name: 'Classmates Combo Pack', brand: 'Classmate');
      expect(p.displayTitle, 'Classmate Classmates Combo Pack');
    });

    test('handles the name being exactly the brand', () {
      final p = productWith(name: 'Classmate', brand: 'Classmate');
      expect(p.displayTitle, 'Classmate');
    });

    test('falls back cleanly when either side is empty', () {
      expect(productWith(brand: '').displayTitle, 'Spiral Notebook A5');
      expect(productWith(name: '').displayTitle, 'Classmate');
    });
  });

  group('stockState', () {
    test('reports out of stock at zero or below', () {
      expect(productWith(stock: 0).stockState(), StockState.outOfStock);
      expect(productWith(stock: -1).stockState(), StockState.outOfStock);
    });

    test('reports low stock at or below the threshold', () {
      expect(productWith(stock: 1).stockState(), StockState.low);
      expect(productWith(stock: 5).stockState(), StockState.low);
    });

    test('reports in stock above the threshold', () {
      expect(productWith(stock: 6).stockState(), StockState.inStock);
      expect(productWith(stock: 500).stockState(), StockState.inStock);
    });

    test('honours a custom threshold', () {
      expect(productWith(stock: 8).stockState(lowStockThreshold: 10), StockState.low);
      expect(productWith(stock: 11).stockState(lowStockThreshold: 10), StockState.inStock);
    });
  });
}

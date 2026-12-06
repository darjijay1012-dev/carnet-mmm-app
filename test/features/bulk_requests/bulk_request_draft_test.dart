import 'package:flutter_test/flutter_test.dart';

import 'package:carnet/core/models/product.dart';
import 'package:carnet/features/bulk_requests/domain/bulk_request_draft.dart';
import 'package:carnet/features/bulk_requests/presentation/widgets/bulk_item_picker_sheet.dart';
import 'package:carnet/features/categories/domain/category_models.dart';

BulkDraftLine cat(String id, {String name = 'Notebooks', int qty = 1}) =>
    BulkDraftLine.category(categoryId: id, name: name, qty: qty);

BulkDraftLine prod(String id,
        {String name = 'Gel Pen Blue', String? brand = 'Cello', int qty = 1}) =>
    BulkDraftLine.product(
      productId: id,
      name: name,
      brand: brand,
      imageUrl: 'https://cdn.test/$id.png',
      qty: qty,
    );

void main() {
  group('form validation', () {
    test('business name is required, 2–120 chars', () {
      expect(BulkValidators.businessName(''), isNotNull);
      expect(BulkValidators.businessName('   '), isNotNull);
      expect(BulkValidators.businessName('A'), isNotNull);
      expect(BulkValidators.businessName('A' * 121), isNotNull);
      expect(BulkValidators.businessName('Sharma Traders'), isNull);
    });

    test('email is required and must look like an email', () {
      expect(BulkValidators.email(null), isNotNull);
      expect(BulkValidators.email(''), isNotNull);
      expect(BulkValidators.email('nope'), isNotNull);
      expect(BulkValidators.email('a@b'), isNotNull);
      expect(BulkValidators.email(' buyer@shop.in '), isNull);
    });

    test('phone is optional but must be dialable when given', () {
      expect(BulkValidators.phone(''), isNull);
      expect(BulkValidators.phone(null), isNull);
      expect(BulkValidators.phone('12345'), isNotNull);
      expect(BulkValidators.phone('98765 43210'), isNull);
    });

    test('details are valid only with name and email (phone optional)', () {
      expect(
        BulkValidators.detailsValid(businessName: '', email: 'a@b.in', phone: ''),
        isFalse,
      );
      expect(
        BulkValidators.detailsValid(businessName: 'Shop', email: '', phone: ''),
        isFalse,
      );
      expect(
        BulkValidators.detailsValid(
            businessName: 'Shop', email: 'a@b.in', phone: '123'),
        isFalse,
      );
      expect(
        BulkValidators.detailsValid(businessName: 'Shop', email: 'a@b.in', phone: ''),
        isTrue,
      );
    });

    test('custom item and notes limits', () {
      expect(BulkValidators.customName('A'), isNotNull);
      expect(BulkValidators.customName('A4 printer paper 75 GSM'), isNull);
      expect(BulkValidators.customName('x' * 121), isNotNull);
      expect(BulkValidators.notes('x' * 1000), isNull);
      expect(BulkValidators.notes('x' * 1001), isNotNull);
    });
  });

  group('item list', () {
    test('adds a category line', () {
      final l = const BulkLineList().add(cat('c1'));
      expect(l.length, 1);
      expect(l.lines.single.categoryId, 'c1');
      expect(l.lines.single.qty, 1);
      expect(l.lines.single.isCustom, isFalse);
    });

    test('same category twice bumps qty instead of duplicating', () {
      final l = const BulkLineList().add(cat('c1', qty: 10)).add(cat('c1'));
      expect(l.length, 1);
      expect(l.lines.single.qty, 11);
    });

    test('custom lines: trimmed, deduped case-insensitively', () {
      final l = const BulkLineList()
          .add(BulkDraftLine.custom('  A4  paper '))
          .add(BulkDraftLine.custom('a4 PAPER'));
      expect(l.length, 1);
      expect(l.lines.single.name, 'A4 paper');
      expect(l.lines.single.qty, 2);
      expect(l.lines.single.isCustom, isTrue);
    });

    test('qty is clamped to 1..100000', () {
      var l = const BulkLineList().add(cat('c1'));
      final key = l.lines.single.key;
      l = l.decrement(key);
      expect(l.lines.single.qty, 1);
      l = l.setQty(key, 0);
      expect(l.lines.single.qty, 1);
      l = l.setQty(key, 250000);
      expect(l.lines.single.qty, 100000);
      l = l.increment(key);
      expect(l.lines.single.qty, 100000);
      l = l.setQty(key, 42).increment(key);
      expect(l.lines.single.qty, 43);
    });

    test('remove drops the line', () {
      var l = const BulkLineList().add(cat('c1')).add(cat('c2'));
      l = l.remove('cat:c1');
      expect(l.lines.map((e) => e.categoryId), ['c2']);
    });

    test('no more than 50 lines', () {
      var l = const BulkLineList();
      for (var i = 0; i < 60; i++) {
        l = l.add(cat('c$i'));
      }
      expect(l.length, BulkLimits.maxLines);
      expect(l.isFull, isTrue);
    });

    test('category search filters by name, case-insensitive', () {
      const cats = [
        CategoryItem(id: '1', slug: 'a', name: 'Office Supplies'),
        CategoryItem(id: '2', slug: 'b', name: 'Art & Craft'),
        CategoryItem(id: '3', slug: 'c', name: 'School Notebooks'),
      ];
      expect(filterCategories(cats, '').length, 3);
      expect(filterCategories(cats, 'OFF').map((c) => c.id), ['1']);
      expect(filterCategories(cats, ' note ').map((c) => c.id), ['3']);
      expect(filterCategories(cats, 'zzz'), isEmpty);
    });
  });

  group('product lines', () {
    test('adds a product line keyed by product id', () {
      final l = const BulkLineList().add(prod('p1', qty: 25));
      final line = l.lines.single;
      expect(line.key, 'prod:p1');
      expect(line.productId, 'p1');
      expect(line.name, 'Gel Pen Blue');
      expect(line.brand, 'Cello');
      expect(line.imageUrl, 'https://cdn.test/p1.png');
      expect(line.qty, 25);
      expect(line.isProduct, isTrue);
      expect(line.isCategory, isFalse);
      expect(line.isCustom, isFalse);
      expect(line.subtitle, 'Cello');
    });

    test('same product again bumps qty (clamped), other products are new lines', () {
      var l = const BulkLineList()
          .add(prod('p1', qty: 10))
          .add(prod('p2'))
          .add(prod('p1', qty: 5));
      expect(l.length, 2);
      expect(l.byKey('prod:p1')!.qty, 15);
      expect(l.byKey('prod:p2')!.qty, 1);
      l = l.add(prod('p1', qty: 100000));
      expect(l.byKey('prod:p1')!.qty, BulkLimits.maxQty);
    });

    test('a product and its category are separate lines; qty and remove work', () {
      var l = const BulkLineList().add(prod('p1')).add(cat('p1'));
      expect(l.length, 2);
      l = l.increment('prod:p1').increment('prod:p1');
      expect(l.byKey('prod:p1')!.qty, 3);
      expect(l.byKey('prod:p1')!.brand, 'Cello'); // kept across qty changes
      l = l.remove('prod:p1');
      expect(l.lines.map((e) => e.key), ['cat:p1']);
    });

    test('blank brand reads as "Product"', () {
      expect(prod('p1', brand: '  ').brand, isNull);
      expect(prod('p1', brand: null).subtitle, 'Product');
      expect(cat('c1').subtitle, 'Category');
      expect(BulkDraftLine.custom('Chart paper').subtitle, 'Custom item');
    });

    test('a catalogue product maps to a line without its price', () {
      const p = Product(
        id: 'p9',
        name: 'Long Notebook',
        brand: 'Classmate',
        mrp: 80,
        salePrice: 72,
        stock: 10,
        rating: 4.5,
        imageLabel: 'CLASSMATE',
        imageUrl: 'https://cdn.test/nb.png',
      );
      final line = bulkLineForProduct(p);
      expect(line.key, 'prod:p9');
      expect(line.name, 'Long Notebook');
      expect(line.brand, 'Classmate');
      expect(line.imageUrl, 'https://cdn.test/nb.png');
      expect(line.toJson(), {'productId': 'p9', 'qty': 1});
    });

    test('a category maps to a category line', () {
      const c = CategoryItem(id: 'c7', slug: 'pens', name: 'Pens', icon: 'pen');
      final line = bulkLineForCategory(c);
      expect(line.key, 'cat:c7');
      expect(line.isCategory, isTrue);
      expect(line.toJson(), {'categoryId': 'c7', 'qty': 1});
    });
  });

  group('request body', () {
    test('product lines send only productId and qty', () {
      final lines = const BulkLineList()
          .add(prod('p1', qty: 300))
          .add(cat('c1', qty: 20))
          .add(BulkDraftLine.custom('Chart paper', qty: 40))
          .add(prod('p1', qty: 200));
      final body = BulkRequestDraft.fromForm(
        businessName: 'Shop',
        email: 'a@b.in',
        phone: '',
        lines: lines,
      ).toJson();
      expect(body['items'], [
        {'productId': 'p1', 'qty': 500},
        {'categoryId': 'c1', 'qty': 20},
        {'customName': 'Chart paper', 'qty': 40},
      ]);
    });

    test('builds the API body with E.164 phone and one of categoryId/customName', () {
      final lines = const BulkLineList()
          .add(cat('c1', qty: 200))
          .add(BulkDraftLine.custom('A4 printer paper 75 GSM', qty: 50));
      final body = BulkRequestDraft.fromForm(
        businessName: '  Sharma Traders ',
        email: ' buyer@shop.in ',
        phone: '98765 43210',
        lines: lines,
        notes: '  Deliver by March ',
      ).toJson();

      expect(body, {
        'businessName': 'Sharma Traders',
        'email': 'buyer@shop.in',
        'phone': '+919876543210',
        'items': [
          {'categoryId': 'c1', 'qty': 200},
          {'customName': 'A4 printer paper 75 GSM', 'qty': 50},
        ],
        'notes': 'Deliver by March',
      });
    });

    test('leaves out empty optional fields', () {
      final body = BulkRequestDraft.fromForm(
        businessName: 'Shop',
        email: 'a@b.in',
        phone: '',
        lines: const BulkLineList().add(cat('c1')),
        notes: '   ',
      ).toJson();
      expect(body.containsKey('phone'), isFalse);
      expect(body.containsKey('notes'), isFalse);
      final item = (body['items'] as List).single as Map;
      expect(item.containsKey('customName'), isFalse);
    });

    test('normalises the other accepted phone forms', () {
      for (final p in ['09876543210', '919876543210', '+91 98765 43210']) {
        final body = BulkRequestDraft.fromForm(
          businessName: 'Shop',
          email: 'a@b.in',
          phone: p,
          lines: const BulkLineList(),
        ).toJson();
        expect(body['phone'], '+919876543210', reason: p);
      }
    });
  });
}

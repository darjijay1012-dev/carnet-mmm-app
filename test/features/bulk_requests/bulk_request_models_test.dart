import 'package:flutter_test/flutter_test.dart';

import 'package:carnet/features/bulk_requests/domain/bulk_request_models.dart';

void main() {
  test('parses a full request', () {
    final r = BulkRequest.fromJson({
      'id': 'br1',
      'requestNumber': 'BLK-000123',
      'businessName': 'Sharma Traders',
      'email': 'buyer@shop.in',
      'phone': '+919876543210',
      'status': 'quoted',
      'statusLabel': 'Quote ready',
      'items': [
        {
          'id': 'i1',
          'kind': 'category',
          'categoryId': 'c1',
          'name': 'Notebooks',
          'icon': 'book',
          'imageUrl': 'https://x/y.png',
          'qty': 200,
        },
        {'id': 'i2', 'kind': 'custom', 'name': 'A4 paper', 'qty': '50'},
      ],
      'notes': 'Deliver by March',
      'quote': {
        'lines': [
          {'name': 'Notebooks', 'qty': 200, 'unitPrice': 25, 'lineTotal': 5000},
          {'name': 'A4 paper', 'qty': 50, 'unitPrice': '240.5', 'lineTotal': 12025},
        ],
        'subtotal': 17025,
        'discount': 1025,
        'delivery': 0,
        'total': 16000,
        'notes': 'GST included',
        'validUntil': '2026-12-31T00:00:00.000Z',
      },
      'invoice': {
        'number': 'INV-42',
        'issuedAt': '2026-12-01T10:00:00.000Z',
        'total': 16000,
      },
      'payment': {'status': 'partial'},
      'createdAt': '2026-11-30T10:00:00.000Z',
      'updatedAt': '2026-12-01T10:00:00.000Z',
    });

    expect(r.id, 'br1');
    expect(r.requestNumber, 'BLK-000123');
    expect(r.statusLabel, 'Quote ready');
    expect(r.items, hasLength(2));
    expect(r.items.first.isCustom, isFalse);
    expect(r.items.first.imageUrl, 'https://x/y.png');
    expect(r.items.last.isCustom, isTrue);
    expect(r.items.last.qty, 50);
    expect(r.totalQty, 250);
    expect(r.quote!.lines.last.unitPrice, 240.5);
    expect(r.quote!.total, 16000);
    expect(r.quote!.discount, 1025);
    expect(r.quote!.validUntil, isNotNull);
    expect(r.invoice!.number, 'INV-42');
    expect(r.paymentStatus, 'partial');
    expect(r.paymentLabel, 'Partly paid');
    expect(r.createdAt, isNotNull);
  });

  test('missing optional fields fall back safely', () {
    final r = BulkRequest.fromJson({
      '_id': 'br2',
      'status': 'in_review',
      'quote': null,
      'invoice': null,
    });
    expect(r.id, 'br2');
    expect(r.requestNumber, '');
    expect(r.businessName, '');
    expect(r.email, isNull);
    expect(r.phone, isNull);
    expect(r.statusLabel, 'In review');
    expect(r.items, isEmpty);
    expect(r.notes, isNull);
    expect(r.quote, isNull);
    expect(r.invoice, isNull);
    expect(r.paymentStatus, 'unpaid');
    expect(r.createdAt, isNull);
  });

  test('tolerates wrong types and unknown values', () {
    final r = BulkRequest.fromJson({
      'id': 7,
      'status': 'on_hold',
      'items': [
        'garbage',
        {'categoryId': 'c9', 'name': 'Pens', 'qty': 'lots'},
        {'customName': 'Staplers', 'qty': 3},
      ],
      'quote': {
        'lines': [
          {'name': 'Pens', 'qty': 10, 'unitPrice': 5},
        ],
      },
      'invoice': 'not-a-map',
      'payment': 'paid',
      'createdAt': 'not a date',
    });
    expect(r.id, '7');
    expect(r.statusLabel, 'On hold');
    expect(r.items, hasLength(2));
    expect(r.items.first.kind, 'category');
    expect(r.items.first.qty, 0);
    expect(r.items.last.kind, 'custom');
    expect(r.items.last.name, 'Staplers');
    // Derived when the server leaves totals out.
    expect(r.quote!.lines.single.lineTotal, 50);
    expect(r.quote!.subtotal, 50);
    expect(r.quote!.total, 50);
    expect(r.invoice, isNull);
    expect(r.paymentStatus, 'paid');
    expect(r.createdAt, isNull);
  });

  test('parses product lines (and infers the kind from productId)', () {
    final r = BulkRequest.fromJson({
      'id': 'br2',
      'status': 'received',
      'items': [
        {
          'id': 'i1',
          'kind': 'product',
          'productId': 'p_pen',
          'categoryId': 'cat_pen',
          'name': 'Gel Pen Blue',
          'brand': 'Cello',
          'icon': null,
          'imageUrl': 'https://cdn.test/pen.png',
          'qty': 300,
        },
        {'id': 'i2', 'productId': 'p_book', 'name': 'Notebook', 'qty': 5},
        {'id': 'i3', 'kind': 'product', 'productId': 'p_x', 'name': 'Ruler', 'brand': '', 'qty': 1},
        {'id': 'i4', 'kind': 'category', 'categoryId': 'c1', 'name': 'Pens', 'qty': 2},
      ],
    });
    final pen = r.items.first;
    expect(pen.kind, 'product');
    expect(pen.isProduct, isTrue);
    expect(pen.isCustom, isFalse);
    expect(pen.productId, 'p_pen');
    expect(pen.categoryId, 'cat_pen');
    expect(pen.name, 'Gel Pen Blue');
    expect(pen.brand, 'Cello');
    expect(pen.imageUrl, 'https://cdn.test/pen.png');
    expect(pen.subtitle, 'Cello');
    expect(r.items[1].kind, 'product');
    expect(r.items[1].isProduct, isTrue);
    expect(r.items[2].brand, isNull);
    expect(r.items[2].subtitle, 'Product');
    expect(r.items[3].isProduct, isFalse);
    expect(r.items[3].subtitle, 'Category');
    expect(r.totalQty, 308);
  });
}

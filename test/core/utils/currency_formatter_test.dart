import 'package:flutter_test/flutter_test.dart';

import 'package:carnet/core/utils/currency_formatter.dart';

void main() {
  group('format', () {
    test('renders whole rupees with Indian grouping', () {
      expect(CurrencyFormatter.format(170), '₹170');
      expect(CurrencyFormatter.format(1000), '₹1,000');
      // Indian grouping: lakhs break after two digits, not three.
      expect(CurrencyFormatter.format(100000), '₹1,00,000');
    });
  });

  group('precise', () {
    test('keeps the paise on a figure that has them', () {
      // GST is extracted per line in integer paise: a ₹170 basket at 18% is
      // 17000 - round(17000*100/118) = 2593 paise. Rounding that to ₹26 made
      // the app disagree with the tax invoice it is meant to match.
      expect(CurrencyFormatter.precise(25.93), '₹25.93');
      expect(CurrencyFormatter.precise(12.97), '₹12.97');
    });

    test('drops a pointless .00 on a whole amount', () {
      expect(CurrencyFormatter.precise(26), '₹26');
      expect(CurrencyFormatter.precise(1000), '₹1,000');
    });

    test('rounds to the nearest paisa rather than truncating', () {
      expect(CurrencyFormatter.precise(25.934), '₹25.93');
      expect(CurrencyFormatter.precise(25.936), '₹25.94');
    });

    test('keeps Indian grouping on large precise amounts', () {
      expect(CurrencyFormatter.precise(123456.78), '₹1,23,456.78');
    });

    test('handles zero', () {
      expect(CurrencyFormatter.precise(0), '₹0');
    });
  });
}

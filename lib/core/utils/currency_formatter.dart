import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inr = NumberFormat('#,##,###', 'en_IN');

  static String format(num amount) => '₹${_inr.format(amount)}';

  static String discount(num mrp, num salePrice) {
    if (mrp <= 0 || salePrice >= mrp) return '';
    final pct = ((mrp - salePrice) / mrp * 100).round();
    return '$pct% off';
  }
}

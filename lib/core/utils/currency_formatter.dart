import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inr = NumberFormat('#,##,###', 'en_IN');
  static final NumberFormat _inrPrecise =
      NumberFormat('#,##,##0.00', 'en_IN');

  static String format(num amount) => '₹${_inr.format(amount)}';

  /// Like [format], but keeps the paise when there are any.
  ///
  /// Used for figures the customer may reconcile against a document — GST is
  /// extracted per line in integer paise, so a ₹170 basket at 18% is ₹25.93,
  /// not ₹26. Rounding it to the rupee made the app disagree with the tax
  /// invoice it is supposed to match. Whole amounts still render without a
  /// trailing ".00".
  static String precise(num amount) {
    final paise = (amount * 100).round();
    if (paise % 100 == 0) return format(amount);
    return '₹${_inrPrecise.format(amount)}';
  }

  static String discount(num mrp, num salePrice) {
    if (mrp <= 0 || salePrice >= mrp) return '';
    final pct = ((mrp - salePrice) / mrp * 100).round();
    return '$pct% off';
  }
}

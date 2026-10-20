/// The GST contained in a total, as the backend calculated it.
///
/// Never recomputed in the app. The invoice extracts tax per line, in integer
/// paise, after apportioning the discount, with per-line rounding — deriving
/// it here from a total would drift by a rupee on exactly the orders a
/// customer would check against their invoice. The server sends the figure it
/// will print.
///
/// Indian retail prices are GST-inclusive (Legal Metrology MRP), so this is
/// tax *contained in* the total, never added to it. Delivery is not taxed.
class TaxLine {
  /// Rupees of GST inside the total.
  final num amount;

  /// The single GST rate, when every line shares one. Null for a mixed basket,
  /// where no one percentage would be truthful.
  final int? rate;

  /// Always true today; kept explicit so a future exclusive-pricing mode
  /// cannot silently change what the label means.
  final bool inclusive;

  const TaxLine({required this.amount, this.rate, this.inclusive = true});

  static const TaxLine none = TaxLine(amount: 0);

  bool get isVisible => amount > 0;

  /// "Includes GST (18%)" or "Includes GST" for a mixed-rate basket.
  String get label {
    final suffix = rate == null ? '' : ' ($rate%)';
    return inclusive ? 'Includes GST$suffix' : 'GST$suffix';
  }

  factory TaxLine.fromJson(Map<String, dynamic>? j) {
    if (j == null) return none;
    return TaxLine(
      amount: (j['amount'] as num?) ?? 0,
      rate: (j['rate'] as num?)?.toInt(),
      inclusive: j['inclusive'] as bool? ?? true,
    );
  }
}

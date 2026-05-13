enum DealRating {
  losing,      // ROI < 0
  breakEven,   // ROI 0–5%
  marginal,    // ROI 5–15%
  profitable,  // ROI 15–30%
  strongDeal,  // ROI 30–50%
  exceptional, // ROI 50%+
}

class FlipModel {
  final double purchasePrice;
  final double salePrice;
  final double expenses;
  final double taxRate;  // Platform fee or tax % charged on the sale amount
  final double flatFee;  // Fixed fee charged regardless of sale price (e.g. StockX $5)

  const FlipModel({
    this.purchasePrice = 0.0,
    this.salePrice = 0.0,
    this.expenses = 0.0,
    this.taxRate = 0.0,
    this.flatFee = 0.0,
  });

  double get totalCost => purchasePrice + expenses;

  double get grossProfit => salePrice - totalCost;

  double get taxAmount => salePrice * (taxRate / 100) + flatFee;

  double get netProfit => grossProfit - taxAmount;

  double get roi => totalCost > 0 ? (netProfit / totalCost) * 100 : 0.0;
  double get margin => salePrice > 0 ? (netProfit / salePrice) * 100 : 0.0;

  double get breakEvenPrice {
    if (taxRate >= 100) return double.infinity;
    return (totalCost + flatFee) / (1 - taxRate / 100);
  }

  DealRating get dealRating {
    if (roi < 0) return DealRating.losing;
    if (roi < 5) return DealRating.breakEven;
    if (roi < 15) return DealRating.marginal;
    if (roi < 30) return DealRating.profitable;
    if (roi < 50) return DealRating.strongDeal;
    return DealRating.exceptional;
  }

  bool get isValid => purchasePrice > 0 && salePrice > 0;

  FlipModel copyWith({
    double? purchasePrice,
    double? salePrice,
    double? expenses,
    double? taxRate,
    double? flatFee,
  }) {
    return FlipModel(
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      expenses: expenses ?? this.expenses,
      taxRate: taxRate ?? this.taxRate,
      flatFee: flatFee ?? this.flatFee,
    );
  }
}

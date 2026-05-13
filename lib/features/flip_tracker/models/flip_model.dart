enum DealRating {
  losingMoney,  // ROI < 0
  breakEven,    // ROI 0–5%
  okayDeal,     // ROI 5–15%
  goodFlip,     // ROI 15–30%
  amazingDeal,  // ROI 30–50%
  jackpot,      // ROI 50%+
}

enum FlipCategory {
  vehicles,
  realEstate,
  sneakers,
  electronics,
  jewelry,
  gaming,
  clothing,
  tools,
  other,
}

extension FlipCategoryInfo on FlipCategory {
  String get emoji {
    switch (this) {
      case FlipCategory.vehicles:    return '🚗';
      case FlipCategory.realEstate:  return '🏠';
      case FlipCategory.sneakers:    return '👟';
      case FlipCategory.electronics: return '📱';
      case FlipCategory.jewelry:     return '💎';
      case FlipCategory.gaming:      return '🎮';
      case FlipCategory.clothing:    return '👕';
      case FlipCategory.tools:       return '🛠️';
      case FlipCategory.other:       return '📦';
    }
  }

  String get label {
    switch (this) {
      case FlipCategory.vehicles:    return 'Vehicles';
      case FlipCategory.realEstate:  return 'Real Estate';
      case FlipCategory.sneakers:    return 'Sneakers';
      case FlipCategory.electronics: return 'Electronics';
      case FlipCategory.jewelry:     return 'Jewelry';
      case FlipCategory.gaming:      return 'Gaming';
      case FlipCategory.clothing:    return 'Clothing';
      case FlipCategory.tools:       return 'Tools';
      case FlipCategory.other:       return 'Other';
    }
  }
}

class FlipModel {
  final double purchasePrice;
  final double salePrice;
  final double expenses;
  final double taxRate;  // Platform fee or tax % charged on the sale amount
  final double flatFee;  // Fixed fee charged regardless of sale price (e.g. StockX $5)
  final FlipCategory category;

  const FlipModel({
    this.purchasePrice = 0.0,
    this.salePrice = 0.0,
    this.expenses = 0.0,
    this.taxRate = 0.0,
    this.flatFee = 0.0,
    this.category = FlipCategory.other,
  });

  double get totalCost => purchasePrice + expenses;

  // Profit before fees
  double get grossProfit => salePrice - totalCost;

  // All fees: percentage of sale + any flat fee
  double get taxAmount => salePrice * (taxRate / 100) + flatFee;

  // Final money in pocket
  double get netProfit => grossProfit - taxAmount;

  double get roi => totalCost > 0 ? (netProfit / totalCost) * 100 : 0.0;
  double get margin => salePrice > 0 ? (netProfit / salePrice) * 100 : 0.0;

  // Minimum sale price to cover all costs including platform fees
  double get breakEvenPrice {
    if (taxRate >= 100) return double.infinity;
    return (totalCost + flatFee) / (1 - taxRate / 100);
  }

  DealRating get dealRating {
    if (roi < 0) return DealRating.losingMoney;
    if (roi < 5) return DealRating.breakEven;
    if (roi < 15) return DealRating.okayDeal;
    if (roi < 30) return DealRating.goodFlip;
    if (roi < 50) return DealRating.amazingDeal;
    return DealRating.jackpot;
  }

  bool get isValid => purchasePrice > 0 && salePrice > 0;

  FlipModel copyWith({
    double? purchasePrice,
    double? salePrice,
    double? expenses,
    double? taxRate,
    double? flatFee,
    FlipCategory? category,
  }) {
    return FlipModel(
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      expenses: expenses ?? this.expenses,
      taxRate: taxRate ?? this.taxRate,
      flatFee: flatFee ?? this.flatFee,
      category: category ?? this.category,
    );
  }
}

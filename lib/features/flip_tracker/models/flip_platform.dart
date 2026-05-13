class FlipPlatform {
  final String name;
  final double percentFee;
  final double flatFee;
  final bool isCustom;

  const FlipPlatform({
    required this.name,
    required this.percentFee,
    this.flatFee = 0.0,
    this.isCustom = false,
  });

  String get feeLabel {
    if (isCustom) return 'Enter manually';
    if (flatFee > 0) {
      return '${percentFee.toStringAsFixed(0)}% + \$${flatFee.toStringAsFixed(0)} flat';
    }
    return '${percentFee.toStringAsFixed(0)}%';
  }
}

class FlipPlatforms {
  static const ebay =
      FlipPlatform(name: 'eBay', percentFee: 13.0);
  static const stockX =
      FlipPlatform(name: 'StockX', percentFee: 9.0, flatFee: 5.0);
  static const mercari =
      FlipPlatform(name: 'Mercari', percentFee: 10.0);
  static const facebookMarketplace =
      FlipPlatform(name: 'Facebook Marketplace', percentFee: 5.0);
  static const copart =
      FlipPlatform(name: 'Copart / IAAI', percentFee: 10.0);
  static const custom =
      FlipPlatform(name: 'Custom', percentFee: 0.0, isCustom: true);

  static const List<FlipPlatform> all = [
    ebay,
    stockX,
    mercari,
    facebookMarketplace,
    copart,
    custom,
  ];
}

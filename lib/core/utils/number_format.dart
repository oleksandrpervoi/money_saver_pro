/// Formats a double as a US currency string with comma separators.
/// Examples: 1149.43 → "$1,149.43", -18665.0 → "-$18,665.00"
String formatCurrency(double value) {
  if (value == double.infinity) return 'N/A';
  final isNegative = value < 0;
  final cents = (value.abs() * 100).round();
  final dollars = cents ~/ 100;
  final centsStr = (cents % 100).toString().padLeft(2, '0');
  final dollarsStr = dollars.toString();

  final buffer = StringBuffer();
  for (int i = 0; i < dollarsStr.length; i++) {
    if (i > 0 && (dollarsStr.length - i) % 3 == 0) buffer.write(',');
    buffer.write(dollarsStr[i]);
  }

  final formatted = '\$${buffer.toString()}.$centsStr';
  return isNegative ? '-$formatted' : formatted;
}

/// Formats a double as a percentage string.
/// Example: 13.5 → "13.5%"
String formatPercent(double value) => '${value.toStringAsFixed(1)}%';

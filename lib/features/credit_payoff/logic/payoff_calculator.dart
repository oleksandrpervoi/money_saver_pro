import 'dart:math';

class PayoffCalculator {
  // Given term in months → monthly payment
  static double calculateMonthlyPayment(double principal, double annualRate, int months) {
    if (annualRate <= 0) return principal / months;
    final monthlyRate = annualRate / 100 / 12;
    final factor = pow(1 + monthlyRate, months).toDouble();
    return principal * monthlyRate * factor / (factor - 1);
  }

  // Given monthly payment → how many months to pay off
  static int calculatePayoffMonths(double principal, double annualRate, double monthlyPayment) {
    if (annualRate <= 0) {
      return (principal / monthlyPayment).ceil();
    }
    final monthlyRate = annualRate / 100 / 12;
    // n = -log(1 - r*P/M) / log(1+r)
    final ratio = monthlyRate * principal / monthlyPayment;
    if (ratio >= 1) return 9999; // payment too small to ever pay off
    return (-log(1 - ratio) / log(1 + monthlyRate)).ceil();
  }

  static DateTime calculateEndDate(DateTime startDate, int months) {
    return DateTime(startDate.year, startDate.month + months, startDate.day);
  }

  static String formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
  }
}

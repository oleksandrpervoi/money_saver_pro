import 'dart:math';

class PayoffCalculator {
  static double calculateMonthlyPayment(double principal, double annualRate, int months) {
    if (annualRate <= 0) return principal / months;
    final monthlyRate = annualRate / 100 / 12;
    final factor = pow(1 + monthlyRate, months).toDouble();
    return principal * monthlyRate * factor / (factor - 1);
  }

  static DateTime calculateEndDate(DateTime startDate, int months) {
    return DateTime(startDate.year, startDate.month + months, startDate.day);
  }

  static String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}";
  }
}

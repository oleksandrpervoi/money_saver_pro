import 'package:flutter_test/flutter_test.dart';
import 'package:money_saver/features/credit_payoff/logic/payoff_calculator.dart';

void main() {
  group('PayoffCalculator', () {
    // ── calculateMonthlyPayment ───────────────────────────────────────────────

    group('calculateMonthlyPayment', () {
      test('calculates standard amortization payment', () {
        // $10,000 at 12% annual (1%/month) over 12 months ≈ $888.49
        final payment =
            PayoffCalculator.calculateMonthlyPayment(10000, 12, 12);
        expect(payment, closeTo(888.49, 0.01));
      });

      test('divides principal evenly when interest rate is zero', () {
        final payment = PayoffCalculator.calculateMonthlyPayment(1200, 0, 12);
        expect(payment, closeTo(100.0, 0.001));
      });

      test('higher rate means higher monthly payment', () {
        final low = PayoffCalculator.calculateMonthlyPayment(10000, 5, 24);
        final high = PayoffCalculator.calculateMonthlyPayment(10000, 20, 24);
        expect(high, greaterThan(low));
      });

      test('longer term means lower monthly payment', () {
        final short = PayoffCalculator.calculateMonthlyPayment(10000, 10, 12);
        final long = PayoffCalculator.calculateMonthlyPayment(10000, 10, 60);
        expect(long, lessThan(short));
      });
    });

    // ── calculateEndDate ─────────────────────────────────────────────────────

    group('calculateEndDate', () {
      test('adds months to start date', () {
        final start = DateTime(2024, 1, 15);
        final end = PayoffCalculator.calculateEndDate(start, 3);
        expect(end, equals(DateTime(2024, 4, 15)));
      });

      test('handles year rollover', () {
        final start = DateTime(2024, 11, 1);
        final end = PayoffCalculator.calculateEndDate(start, 3);
        expect(end, equals(DateTime(2025, 2, 1)));
      });

      test('single month returns next month', () {
        final start = DateTime(2025, 6, 10);
        final end = PayoffCalculator.calculateEndDate(start, 1);
        expect(end, equals(DateTime(2025, 7, 10)));
      });
    });

    // ── formatDate ───────────────────────────────────────────────────────────

    group('formatDate', () {
      test('formats date as DD.MM.YYYY', () {
        final date = DateTime(2024, 3, 15);
        expect(PayoffCalculator.formatDate(date), equals('15.03.2024'));
      });

      test('pads single-digit day and month with leading zero', () {
        final date = DateTime(2025, 1, 9);
        expect(PayoffCalculator.formatDate(date), equals('09.01.2025'));
      });

      test('formats last day of year correctly', () {
        final date = DateTime(2026, 12, 31);
        expect(PayoffCalculator.formatDate(date), equals('31.12.2026'));
      });
    });
  });
}

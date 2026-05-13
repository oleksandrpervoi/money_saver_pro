import 'package:flutter_test/flutter_test.dart';
import 'package:money_saver/features/flip_tracker/models/flip_model.dart';

void main() {
  group('FlipModel', () {
    // ── totalCost ────────────────────────────────────────────────────────────

    group('totalCost', () {
      test('sums purchase price and expenses', () {
        const model = FlipModel(purchasePrice: 100, expenses: 25);
        expect(model.totalCost, equals(125.0));
      });

      test('equals purchase price when expenses are zero', () {
        const model = FlipModel(purchasePrice: 500);
        expect(model.totalCost, equals(500.0));
      });
    });

    // ── taxAmount ────────────────────────────────────────────────────────────

    group('taxAmount', () {
      test('is charged on sale price, not on profit', () {
        // Regression test for the original bug (screenshot case):
        // losing money, but platform still charges fee on the sale amount
        const model = FlipModel(
          purchasePrice: 20000,
          salePrice: 1500,
          expenses: 150,
          taxRate: 1,
        );
        expect(model.taxAmount, closeTo(15.0, 0.001)); // 1500 * 1%
      });

      test('applies even when losing money', () {
        const model = FlipModel(purchasePrice: 500, salePrice: 100, taxRate: 10);
        expect(model.taxAmount, closeTo(10.0, 0.001)); // 100 * 10%
      });

      test('is zero when taxRate is zero', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 150, taxRate: 0);
        expect(model.taxAmount, equals(0.0));
      });
    });

    // ── grossProfit & netProfit ───────────────────────────────────────────────

    group('grossProfit', () {
      test('is salePrice minus totalCost', () {
        const model = FlipModel(purchasePrice: 100, expenses: 20, salePrice: 150);
        expect(model.grossProfit, equals(30.0)); // 150 - 120
      });

      test('is negative when losing money', () {
        const model = FlipModel(purchasePrice: 1000, salePrice: 500);
        expect(model.grossProfit, equals(-500.0));
      });
    });

    group('netProfit', () {
      test('subtracts tax from gross profit', () {
        // grossProfit = 150 - 100 = 50, taxAmount = 150 * 10% = 15 → net = 35
        const model = FlipModel(purchasePrice: 100, salePrice: 150, taxRate: 10);
        expect(model.netProfit, closeTo(35.0, 0.001));
      });

      test('screenshot case: -18665', () {
        const model = FlipModel(
          purchasePrice: 20000,
          salePrice: 1500,
          expenses: 150,
          taxRate: 1,
        );
        expect(model.netProfit, closeTo(-18665.0, 0.001));
      });
    });

    // ── roi & margin ─────────────────────────────────────────────────────────

    group('roi', () {
      test('calculates return on investment', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 160, taxRate: 0);
        expect(model.roi, closeTo(60.0, 0.001)); // (60 / 100) * 100
      });

      test('is negative when losing money', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 50, taxRate: 0);
        expect(model.roi, lessThan(0));
      });

      test('is zero when totalCost is zero', () {
        const model = FlipModel(purchasePrice: 0, salePrice: 100);
        expect(model.roi, equals(0.0));
      });
    });

    group('margin', () {
      test('calculates profit margin on sale price', () {
        // netProfit = 160 - 100 = 60, margin = (60 / 160) * 100 = 37.5%
        const model = FlipModel(purchasePrice: 100, salePrice: 160, taxRate: 0);
        expect(model.margin, closeTo(37.5, 0.001));
      });

      test('is zero when salePrice is zero', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 0);
        expect(model.margin, equals(0.0));
      });
    });

    // ── breakEvenPrice ───────────────────────────────────────────────────────

    group('breakEvenPrice', () {
      test('equals totalCost when there are no fees', () {
        const model = FlipModel(purchasePrice: 800, expenses: 200, taxRate: 0);
        expect(model.breakEvenPrice, closeTo(1000.0, 0.001));
      });

      test('accounts for eBay 13% fee', () {
        // Must sell for $1149.43 so that after 13% fee you recover $1000
        const model = FlipModel(purchasePrice: 1000, taxRate: 13);
        expect(model.breakEvenPrice, closeTo(1149.43, 0.01));
      });

      test('selling at break-even price yields zero net profit', () {
        const taxRate = 13.0;
        const totalCost = 1000.0;
        final breakEven = totalCost / (1 - taxRate / 100);
        final model = FlipModel(
          purchasePrice: totalCost,
          salePrice: breakEven,
          taxRate: taxRate,
        );
        expect(model.netProfit, closeTo(0.0, 0.01));
      });

      test('returns infinity when taxRate is 100%', () {
        const model = FlipModel(purchasePrice: 100, taxRate: 100);
        expect(model.breakEvenPrice, equals(double.infinity));
      });
    });

    // ── dealRating ───────────────────────────────────────────────────────────

    group('dealRating', () {
      // taxRate=0 throughout for clean ROI = (salePrice - purchasePrice) / purchasePrice * 100

      test('losing when ROI < 0', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 50, taxRate: 0);
        expect(model.dealRating, equals(DealRating.losing));
      });

      test('breakEven when ROI is 0–5%', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 103, taxRate: 0);
        expect(model.dealRating, equals(DealRating.breakEven));
      });

      test('marginal when ROI is 5–15%', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 110, taxRate: 0);
        expect(model.dealRating, equals(DealRating.marginal));
      });

      test('profitable when ROI is 15–30%', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 120, taxRate: 0);
        expect(model.dealRating, equals(DealRating.profitable));
      });

      test('strongDeal when ROI is 30–50%', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 140, taxRate: 0);
        expect(model.dealRating, equals(DealRating.strongDeal));
      });

      test('exceptional when ROI >= 50%', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 160, taxRate: 0);
        expect(model.dealRating, equals(DealRating.exceptional));
      });

      test('exceptional boundary is exactly 50%', () {
        // ROI = (50 / 100) * 100 = 50% → exceptional
        const model = FlipModel(purchasePrice: 100, salePrice: 150, taxRate: 0);
        expect(model.dealRating, equals(DealRating.exceptional));
      });
    });

    // ── isValid ──────────────────────────────────────────────────────────────

    group('isValid', () {
      test('true when both prices are positive', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 200);
        expect(model.isValid, isTrue);
      });

      test('false when purchasePrice is zero', () {
        const model = FlipModel(purchasePrice: 0, salePrice: 200);
        expect(model.isValid, isFalse);
      });

      test('false when salePrice is zero', () {
        const model = FlipModel(purchasePrice: 100, salePrice: 0);
        expect(model.isValid, isFalse);
      });
    });

    // ── copyWith ─────────────────────────────────────────────────────────────

    group('copyWith', () {
      test('updates only the specified field', () {
        const original =
            FlipModel(purchasePrice: 100, salePrice: 200, taxRate: 5);
        final updated = original.copyWith(salePrice: 300);
        expect(updated.purchasePrice, equals(100));
        expect(updated.salePrice, equals(300));
        expect(updated.taxRate, equals(5));
      });
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/analytics/domain/analytics.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';

void main() {
  test('previousPeriodRange computes equal-length preceding window', () {
    final current = clampRangeForPlan(
      const ReportDateRange(
        startDate: '2026-12-10',
        endDate: '2026-12-16',
        preset: ReportPreset.last7Days,
      ),
      today: DateTime(2026, 12, 16),
      isPremium: true,
    );
    final prev = previousPeriodRange(current);
    expect(prev.startDate, '2026-12-03');
    expect(prev.endDate, '2026-12-09');
  });

  test(
    'percentChange handles positive, negative, and zero previous safely',
    () {
      expect(percentChange(12000, 10000), closeTo(20.0, 0.001));
      expect(percentChange(8000, 10000), closeTo(-20.0, 0.001));
      expect(percentChange(5000, 0), isNull);
    },
  );

  test('buildContinuousDailyTrend gap-fills missing days with zero', () {
    final points = buildContinuousDailyTrend(
      startIso: '2026-12-14',
      endIso: '2026-12-16',
      byDate: {
        '2026-12-14': (salesTotal: 5000, knownProfit: 1200, saleCount: 2),
        '2026-12-16': (salesTotal: 9000, knownProfit: 2500, saleCount: 3),
      },
    );
    expect(points.length, 3);
    expect(points[0].dateKey, '2026-12-14');
    expect(points[0].salesTotal, 5000);
    expect(points[1].dateKey, '2026-12-15');
    expect(points[1].salesTotal, 0);
    expect(points[1].saleCount, 0);
    expect(points[2].dateKey, '2026-12-16');
    expect(points[2].salesTotal, 9000);
  });

  test('ProductAnalyticsRow never invents margin when cost is missing', () {
    const known = ProductAnalyticsRow(
      productKey: 'p1',
      productId: 'p1',
      productName: 'Coffee',
      piecesSold: 10,
      revenue: 13000,
      knownCogs: 10000,
      knownProfit: 3000,
      unknownCostRevenue: 0,
    );
    expect(known.knownMarginPercent, closeTo(23.076, 0.01));

    const partialUnknown = ProductAnalyticsRow(
      productKey: 'p2',
      productId: 'p2',
      productName: 'Quick Item',
      piecesSold: 2,
      revenue: 5000,
      knownCogs: 0,
      knownProfit: 0,
      unknownCostRevenue: 5000,
    );
    expect(partialUnknown.hasMissingCost, isTrue);
    expect(partialUnknown.knownMarginPercent, isNull);
  });

  test('buildPaymentMix, buildCategoryBreakdown, and formatHourLabel', () {
    final mix = buildPaymentMix(cash: 6000, gcash: 3000, maya: 0, utang: 1000);
    expect(mix.length, 3);
    expect(mix[0].method, 'cash');
    expect(mix[0].sharePercent, closeTo(60.0, 0.01));
    expect(mix[2].method, 'utang');
    expect(mix[2].sharePercent, closeTo(10.0, 0.01));

    final cats = buildCategoryBreakdown(const [
      ProductAnalyticsRow(
        productKey: 'p1',
        productId: 'p1',
        productName: 'Coffee',
        category: 'Drinks',
        piecesSold: 5,
        revenue: 6500,
        knownCogs: 5000,
        knownProfit: 1500,
        unknownCostRevenue: 0,
      ),
      ProductAnalyticsRow(
        productKey: 'quick:Ice',
        productName: 'Ice',
        piecesSold: 3,
        revenue: 1500,
        knownCogs: 0,
        knownProfit: 0,
        unknownCostRevenue: 1500,
      ),
    ]);
    expect(cats.length, 2);
    expect(cats.first.category, 'Drinks');
    expect(cats.last.category, 'Quick Sale');

    expect(formatHourLabel(0), '12 AM');
    expect(formatHourLabel(7), '7 AM');
    expect(formatHourLabel(12), '12 PM');
    expect(formatHourLabel(19), '7 PM');
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/reports/domain/report_export.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';

void main() {
  test('POS-020 date presets and free-plan cutoff on January 15, 2027', () {
    final jan15 = DateTime(2027, 1, 15);
    expect(freeReportCutoffDate(jan15), '2026-12-01');

    expect(
      resolvePresetRange(ReportPreset.today, jan15).startDate,
      '2027-01-15',
    );
    expect(
      resolvePresetRange(ReportPreset.yesterday, jan15).startDate,
      '2027-01-14',
    );
    expect(
      resolvePresetRange(ReportPreset.last7Days, jan15).startDate,
      '2027-01-09',
    );
    expect(
      resolvePresetRange(ReportPreset.thisWeek, jan15).startDate,
      '2027-01-11',
    );
    expect(
      resolvePresetRange(ReportPreset.thisMonth, jan15).startDate,
      '2027-01-01',
    );
    final lastMonth = resolvePresetRange(ReportPreset.lastMonth, jan15);
    expect(
      (lastMonth.startDate, lastMonth.endDate),
      ('2026-12-01', '2026-12-31'),
    );

    // Free custom range crossing Nov 30 is clamped to Dec 1, 2026.
    final freeCrossing = clampRangeForPlan(
      const ReportDateRange(startDate: '2026-11-25', endDate: '2027-01-15'),
      today: jan15,
      isPremium: false,
    );
    expect(freeCrossing.clampedByFreePlan, isTrue);
    expect(freeCrossing.emptyBeforeCutoff, isFalse);
    expect(freeCrossing.effectiveStart, '2026-12-01');
    expect(freeCrossing.effectiveEnd, '2027-01-15');

    // Free custom range strictly before cutoff is empty.
    final freeOld = clampRangeForPlan(
      const ReportDateRange(startDate: '2026-11-01', endDate: '2026-11-30'),
      today: jan15,
      isPremium: false,
    );
    expect(freeOld.emptyBeforeCutoff, isTrue);

    // Premium includes November cleanly.
    final prem = clampRangeForPlan(
      const ReportDateRange(startDate: '2026-11-25', endDate: '2027-01-15'),
      today: jan15,
      isPremium: true,
    );
    expect(prem.clampedByFreePlan, isFalse);
    expect(prem.effectiveStart, '2026-11-25');
  });

  test('POS-016/020 offline CSV and PDF exports preserve dates, totals, and missing-cost warnings', () {
    final report = StoreReport(
      range: clampRangeForPlan(
        const ReportDateRange(startDate: '2026-12-15', endDate: '2026-12-15'),
        today: DateTime(2026, 12, 15),
        isPremium: false,
      ),
      saleCount: 2,
      salesTotal: 45000,
      knownCogs: 19500,
      knownGrossProfit: 5500,
      unknownCostSales: 20000,
      expensesTotal: 3000,
      inventoryLosses: 1500,
      cashSales: 45000,
      gcashSales: 0,
      mayaSales: 0,
      newUtangSales: 0,
      cashRepaymentsNet: 0,
      digitalRepaymentsNet: 0,
      expensesByCategory: const [
        ExpenseCategorySummary(
          category: 'Utilities',
          count: 1,
          cashTotal: 3000,
          digitalTotal: 0,
          total: 3000,
        ),
      ],
      currentTotalUtang: 0,
      customerBalances: const [],
      cashPurchases: 0,
      cashExpenses: 3000,
      ownerCapitalIn: 0,
      ownerCashWithdrawals: 0,
      withdrawalInKind: 0,
      productSales: const [
        ProductSalesRow(productName: 'Coffee', piecesSold: 2, revenue: 2600),
      ],
      inventory: const [
        InventoryReportRow(
          productId: 'p1',
          productName: 'Coffee',
          available: 98,
        ),
      ],
    );

    final csv = generateReportCsv(report);
    expect(csv, contains('2026-12-15'));
    expect(csv, contains('PHP 450.00'));
    expect(csv, contains('WARNING: Incomplete Cost Data'));
    expect(csv, contains('PHP 200.00'));
    expect(csv, contains('Coffee,2 pcs,PHP 26.00'));

    final pdfBytes = generateReportPdfBytes(report);
    final pdfText = latin1.decode(pdfBytes);
    expect(pdfText.startsWith('%PDF-1.4'), isTrue);
    expect(pdfText.trimRight().endsWith('%%EOF'), isTrue);
    expect(pdfText, contains('2026-12-15 to 2026-12-15'));
    expect(pdfText, contains('WARNING: Missing cost on PHP 200.00'));
    expect(pdfText, contains('Operating profit: PHP 10.00'));
  });
}

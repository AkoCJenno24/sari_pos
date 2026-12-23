import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/analytics/presentation/analytics_page.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/history/domain/phase3_extensions.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/features/reports/presentation/reports_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart' hide Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapPage(Widget child, {bool filipino = false, bool dark = false}) =>
    Language(
      filipino: filipino,
      toggle: () {},
      child: MaterialApp(theme: dark ? darkTheme : lightTheme, home: child),
    );

void main() {
  test('Phase 7 ledger reconciliation: dailySummary, buildReport, and buildAnalytics match before and after cost correction', () async {
    final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 23, 4, 0); // 12:00 PHT
    final store = LocalSales(db, clock: () => now);
    addTearDown(store.close);

    final coffee = await store.addProduct(
      const NewProductInput(
        name: 'Coffee 3in1',
        price: 1500,
        unitCost: 1000,
        tracked: true,
        openingStock: 5,
        lowStockThreshold: 4,
        category: 'Coffee',
      ),
    );
    final candy = await store.addProduct(
      const NewProductInput(
        name: 'Ice Candy',
        price: 2000,
        tracked: false,
        category: 'Snacks',
      ),
    );

    // Sale 1: 2 × Coffee = ₱30.00 (COGS ₱20.00, known profit ₱10.00)
    await store.save(
      'p7-sale-1',
      Sale.empty()
          .adjust(coffee.toSaleProduct())
          .adjust(coffee.toSaleProduct())
          .exactAmount(),
    );
    // Sale 2: 1 × Ice Candy = ₱20.00 (missing cost)
    await store.save(
      'p7-sale-2',
      Sale.empty().adjust(candy.toSaleProduct()).exactAmount(),
    );
    // Expense: ₱5.00 cash
    await store.recordExpense(
      const ExpenseInput(amount: 500, category: 'Utilities', method: 'cash'),
    );
    // Expired loss: 1 × Coffee = ₱10.00 loss
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: coffee.id,
        reason: StockAdjustmentReason.expired,
        piecesDelta: -1,
      ),
    );

    final range = resolvePresetRange(ReportPreset.today, now);
    final summary = await store.dailySummary();
    final report = await store.buildReport(range, isPremium: true);
    final analytics = await store.buildAnalytics(range, isPremium: true);

    // Reconcile totals across all 3 views of the local ledger.
    expect(summary.salesTotal, 5000);
    expect(report.salesTotal, summary.salesTotal);
    expect(analytics.salesTotal, summary.salesTotal);
    expect(report.saleCount, 2);
    expect(analytics.saleCount, 2);

    expect(summary.knownProfit, 1000);
    expect(report.knownGrossProfit, summary.knownProfit);
    expect(analytics.knownProfit, summary.knownProfit);

    expect(summary.unknownCostSales, 2000);
    expect(report.unknownCostSales, summary.unknownCostSales);
    expect(analytics.unknownCostSales, summary.unknownCostSales);

    expect(report.expensesTotal, 500);
    expect(report.inventoryLosses, 1000);
    expect(report.operatingProfit, -500); // 1000 - 500 - 1000
    expect(summary.operatingProfit, report.operatingProfit);

    // Payment mix and category totals reconcile with salesTotal.
    final mixTotal = analytics.paymentMix.fold<int>(
      0,
      (s, slice) => s + slice.total,
    );
    expect(mixTotal, analytics.salesTotal);
    final catTotal = analytics.categoryBreakdown.fold<int>(
      0,
      (s, c) => s + c.revenue,
    );
    expect(catTotal, analytics.salesTotal);

    // Apply historical cost correction to Ice Candy (₱12.00 cost -> ₱8.00 profit).
    final unknownParts = await store.listUnknownCostParts();
    expect(unknownParts, hasLength(1));
    await store.applyCostRevision(
      CostRevisionInput(
        partIds: [unknownParts.single.partId],
        unitCostPerPiece: 1200,
        reason: CostRevisionReason.lateSupplierReceipt,
      ),
    );

    final revisedReport = await store.buildReport(range, isPremium: true);
    final revisedAnalytics = await store.buildAnalytics(range, isPremium: true);
    expect(revisedReport.unknownCostSales, 0);
    expect(revisedAnalytics.unknownCostSales, 0);
    expect(revisedReport.knownGrossProfit, 1800);
    expect(revisedAnalytics.knownProfit, 1800);
  });

  testWidgets(
    'Phase 7 ReportsPage consolidates date presets, section filters, profit explanation, and Fix Costs link',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 23, 4, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      final candy = await store.addProduct(
        const NewProductInput(name: 'Ice Candy', price: 2000, tracked: false),
      );
      await store.save(
        'p7-rep-sale',
        Sale.empty().adjust(candy.toSaleProduct()).exactAmount(),
      );

      await tester.pumpWidget(
        _wrapPage(ReportsPage(store, clock: () => now, isPremium: true)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('report-profit-explanation')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('report-missing-cost-warning')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('report-fix-costs-button')),
        findsOneWidget,
      );

      // Section navigation filters to Payments only, then back to All.
      final paymentsChip = find.byKey(
        const ValueKey('report-section-payments'),
      );
      await tester.ensureVisible(paymentsChip);
      await tester.pumpAndSettle();
      await tester.tap(paymentsChip);
      await tester.pumpAndSettle();
      expect(find.text('3. Payment Breakdown'), findsOneWidget);
      expect(find.text('1. Sales & 2. Profit and Loss'), findsNothing);

      final allChip = find.byKey(const ValueKey('report-section-all'));
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('1. Sales & 2. Profit and Loss'), findsOneWidget);
    },
  );

  testWidgets(
    'Phase 7 AnalyticsPage shows reconciled subtitles, Fix Costs link, and distinct restock priority badges',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 23, 4, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee 3in1',
          price: 1500,
          tracked: true,
          openingStock: 2,
          lowStockThreshold: 5,
          category: 'Coffee',
        ),
      );
      await store.save(
        'p7-ana-sale',
        Sale.empty().adjust(coffee.toSaleProduct()).exactAmount(),
      );

      await tester.pumpWidget(
        _wrapPage(
          AnalyticsPage(
            store,
            gateway: const UnavailableCloudGateway(),
            clock: () => now,
            isPremiumOverride: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final salesScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('Reconciled total: ₱15.00'),
        150,
        scrollable: salesScroll,
      );
      expect(find.textContaining('Reconciled total: ₱15.00'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('analytics-fix-costs-button')),
        150,
        scrollable: salesScroll,
      );
      expect(
        find.byKey(const ValueKey('analytics-fix-costs-button')),
        findsOneWidget,
      );

      // Switch to Products tab and verify category total & restock priority.
      await tester.tap(find.byKey(const ValueKey('analytics-tab-products')));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 products · 1 pcs sold'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('1 categories · ₱15.00'),
        150,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.textContaining('1 categories · ₱15.00'), findsOneWidget);
    },
  );
}

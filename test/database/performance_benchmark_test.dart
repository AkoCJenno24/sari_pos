import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/infrastructure/database/database.dart'
    hide Product, Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:uuid/uuid.dart';

void main() {
  test('AUD-010 & AUD-020: SQLite indexes exist and large dataset (150 products, 500 sales) queries complete quickly', () async {
    final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 18, 2, 0);
    final store = LocalSales(db, clock: () => now);
    addTearDown(store.close);
    const uuid = Uuid();

    // Verify all 8 audit performance indexes were created in beforeOpen.
    final idxRows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='index' AND name IN ("
          "'cost_revisions_part','return_lines_sale_line','return_lines_return',"
          "'returns_sale','stock_moves_op','debt_entries_op','price_changes_op',"
          "'operations_kind_seq')",
        )
        .get();
    expect(idxRows.length, 8);

    // Verify EXPLAIN QUERY PLAN uses cost_revisions_part index.
    final plan = await db
        .customSelect(
          "EXPLAIN QUERY PLAN SELECT * FROM cost_revisions WHERE part_id = 'p1'",
        )
        .get();
    final planText = plan.map((r) => r.data.values.join(' ')).join(' ');
    expect(planText, contains('cost_revisions_part'));

    // Seed 150 products and 500 sales.
    final products = <StoreProduct>[];
    for (var i = 0; i < 150; i++) {
      products.add(
        await store.addProduct(
          NewProductInput(
            name: 'Item $i',
            price: 1500 + (i % 10) * 100,
            tracked: true,
            openingStock: 100,
            unitCost: 1000,
            category: i.isEven ? 'Drinks' : 'Snacks',
          ),
        ),
      );
    }
    for (var i = 0; i < 500; i++) {
      final p = products[i % products.length];
      await store.save(
        uuid.v4(),
        Sale.empty().adjust(p.toSaleProduct()).exactAmount(),
      );
    }

    const today = ReportDateRange(
      preset: ReportPreset.today,
      startDate: '2026-12-18',
      endDate: '2026-12-18',
    );

    final sw = Stopwatch()..start();
    final summary = await store.dailySummary();
    final report = await store.buildReport(today, isPremium: true);
    final analytics = await store.buildAnalytics(today, isPremium: true);
    final history = await store.listFinancialHistory();
    sw.stop();

    expect(summary.saleCount, 500);
    expect(report.saleCount, 500);
    expect(analytics.saleCount, 500);
    expect(history.length, greaterThanOrEqualTo(500));
    // Combined Dashboard + 8 Reports + Analytics + History must stay well under 5s even in Dart VM tests.
    expect(sw.elapsedMilliseconds, lessThan(5000));
  });
}

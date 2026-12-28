import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/history/presentation/history_page.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/money/presentation/cash_drawer_page.dart';
import 'package:sari_pos/features/money/presentation/expenses_page.dart';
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
  test(
    'filterHistoryEntries and groupHistoryByDay preserve order and kinds',
    () {
      const entries = [
        FinancialHistoryEntry(
          operationId: 'op1',
          sequence: 3,
          kind: 'sale_return',
          businessDate: '2026-12-23',
          recordedAt: 300,
          title: 'Return #3',
          summary: 'Damaged',
          amount: 1300,
        ),
        FinancialHistoryEntry(
          operationId: 'op2',
          sequence: 2,
          kind: 'expense',
          businessDate: '2026-12-23',
          recordedAt: 200,
          title: 'Expense · Utilities',
          summary: 'Method: cash',
          amount: 3000,
        ),
        FinancialHistoryEntry(
          operationId: 'op3',
          sequence: 1,
          kind: 'sale',
          businessDate: '2026-12-22',
          recordedAt: 100,
          title: 'Sale #1',
          summary: 'Cash',
          amount: 4500,
        ),
      ];

      final groups = groupHistoryByDay(entries);
      expect(groups.map((g) => g.businessDate), ['2026-12-23', '2026-12-22']);
      expect(groups[0].entries, hasLength(2));
      expect(groups[1].entries, hasLength(1));

      expect(
        filterHistoryEntries(
          entries,
          HistoryFilter.sales,
        ).map((e) => e.sequence),
        [1],
      );
      expect(
        filterHistoryEntries(
          entries,
          HistoryFilter.corrections,
        ).map((e) => e.sequence),
        [3],
      );
      expect(
        filterHistoryEntries(
          entries,
          HistoryFilter.money,
        ).map((e) => e.sequence),
        [2],
      );
    },
  );

  testWidgets(
    'Phase 6 ExpensesPage puts amount and payment source before category and lists corrections',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      await tester.pumpWidget(_wrapPage(ExpensesPage(store)));
      await tester.pumpAndSettle();

      final amountY = tester
          .getTopLeft(find.byKey(const ValueKey('expense-amount')))
          .dy;
      final methodY = tester
          .getTopLeft(find.byKey(const ValueKey('expense-method-cash')))
          .dy;
      final categoryY = tester
          .getTopLeft(find.byKey(const ValueKey('expense-cat-Utilities')))
          .dy;

      expect(amountY, lessThan(methodY));
      expect(methodY, lessThan(categoryY));

      await tester.enterText(
        find.byKey(const ValueKey('expense-amount')),
        '30',
      );
      await tester.tap(find.byKey(const ValueKey('expense-cat-Utilities')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Utilities (cash)'), findsOneWidget);
    },
  );

  testWidgets(
    'Phase 6 CashDrawerPage explains expected cash and separates cash counts from owner moves',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      await store.setOpeningCash(50000);
      await store.recordExpense(
        const ExpenseInput(
          amount: 10000,
          category: 'Utilities',
          method: 'cash',
        ),
      );

      await tester.pumpWidget(_wrapPage(CashDrawerPage(store)));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('drawer-expected-summary')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('drawer-formula-breakdown')),
        findsOneWidget,
      );
      expect(find.text('₱400.00'), findsOneWidget);
      expect(find.text('Drawer Cash Counts'), findsOneWidget);
      final owner = find.byKey(const ValueKey('drawer-tab-owner'));
      await tester.ensureVisible(owner);
      await tester.tap(owner);
      await tester.pumpAndSettle();
      expect(find.text('Drawer Cash Counts'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Capital, Withdrawals & Personal Stock'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Capital, Withdrawals & Personal Stock'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Phase 6 HistoryPage groups by day with filters and SaleCorrectionPage distinguishes item returns from full voids',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee 3in1',
          price: 1300,
          tracked: true,
          openingStock: 10,
        ),
      );
      final savedSale = await store.save(
        'p6-sale-1',
        Sale.empty()
            .adjust(coffee.toSaleProduct())
            .adjust(coffee.toSaleProduct())
            .exactAmount(),
      );
      await store.recordExpense(
        const ExpenseInput(amount: 3000, category: 'Utilities', method: 'cash'),
      );

      await tester.pumpWidget(_wrapPage(HistoryPage(store)));
      await tester.pumpAndSettle();

      // Day group header is visible.
      expect(find.textContaining('20'), findsWidgets);

      // Filter by Sales only.
      await tester.tap(find.byKey(const ValueKey('history-filter-sales')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey('history-entry-${savedSale.sequence}')),
        findsOneWidget,
      );
      expect(find.textContaining('Expense · Utilities'), findsNothing);

      // Open Sale Details -> distinguishes Items & Item Returns vs Full Sale Void.
      await tester.tap(
        find.byKey(ValueKey('history-entry-${savedSale.sequence}')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Items & Item Returns'), findsOneWidget);
      expect(find.text('Full Sale Void'), findsOneWidget);

      // Open Return dialog -> shows live stock/value effect confirmation.
      await tester.tap(find.byKey(const ValueKey('return-line-Coffee 3in1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('return-effect-summary')),
        findsOneWidget,
      );
      expect(find.textContaining('Return value: ₱13.00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-return-line')));
      await tester.pumpAndSettle();

      expect(find.text('Has returns'), findsOneWidget);
    },
  );
}

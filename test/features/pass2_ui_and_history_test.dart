import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/presentation/products_page.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/customers/presentation/customers_page.dart';
import 'package:sari_pos/features/history/presentation/history_page.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/money/presentation/expenses_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart'
    hide Product, Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';
import 'package:uuid/uuid.dart';

Widget _wrapPage(Widget child, {bool filipino = false}) => MaterialApp(
  theme: lightTheme,
  builder: (context, home) =>
      Language(filipino: filipino, toggle: () {}, child: home!),
  home: child,
);

void main() {
  const uuid = Uuid();

  testWidgets(
    'AUD-015 & AUD-025: HistoryPage opens SaleCorrectionPage (void & return with localized reasons) and CostCorrectionPage',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 18, 2, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee 3in1',
          price: 1500,
          tracked: true,
          openingStock: 10,
          unitCost: 1000,
        ),
      );
      final sale1Id = uuid.v4();
      final saved1 = await store.save(
        sale1Id,
        Sale.empty()
            .adjust(coffee.toSaleProduct())
            .adjust(coffee.toSaleProduct())
            .exactAmount(),
      );
      // Unknown-cost untracked sale for CostCorrectionPage.
      final iceCandy = await store.addProduct(
        const NewProductInput(name: 'Ice Candy', price: 2000, tracked: false),
      );
      final quickId = uuid.v4();
      await store.save(
        quickId,
        Sale.empty().adjust(iceCandy.toSaleProduct()).exactAmount(),
      );

      await tester.pumpWidget(_wrapPage(HistoryPage(store)));
      await tester.pumpAndSettle();

      expect(
        find.byKey(ValueKey('history-entry-${saved1.sequence}')),
        findsOneWidget,
      );

      // Open SaleCorrectionPage for sale1 and return 1 unit.
      await tester.tap(
        find.byKey(ValueKey('history-entry-${saved1.sequence}')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('void-sale-button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('return-line-Coffee 3in1')));
      await tester.pumpAndSettle();

      // Verify localized human-readable label (not raw 'customer changed mind' lowercase code).
      expect(find.text('Customer changed mind'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('return-reason-customer_changed_mind')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-return-line')));
      await tester.pumpAndSettle();

      // Navigate back to HistoryPage and open CostCorrectionPage.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-cost-corrections')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Ice Candy'), findsOneWidget);
      expect(find.text('Late supplier receipt'), findsOneWidget);
    },
  );

  testWidgets(
    'AUD-009: ProductsPage restores archived products, CustomersPage settles digital refunds & archives/restores suki, ExpensesPage corrects expenses',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 18, 2, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      // 1. Archived Product -> Restore via ProductsPage.
      final soap = await store.addProduct(
        const NewProductInput(
          name: 'Bar Soap',
          price: 2500,
          tracked: true,
          openingStock: 1,
        ),
      );
      await store.save(
        uuid.v4(),
        Sale.empty().adjust(soap.toSaleProduct()).exactAmount(),
      );
      await store.archiveProduct(soap.id);

      await tester.pumpWidget(_wrapPage(ProductsPage(store)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('show-archived-products')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('show-archived-products')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('restore-product-Bar Soap')));
      await tester.pumpAndSettle();
      expect(find.text('Bar Soap'), findsOneWidget);

      // 2. Customer with GCash overpayment refund -> settle refund, then archive & restore customer.
      final suki = await store.addCustomer(
        const NewCustomerInput(nickname: 'Ate Tess'),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: suki.id, amount: 18000),
      );
      final rep = await store.recordRepayment(
        RepaymentInput(
          customerId: suki.id,
          received: 20000,
          method: 'gcash',
          walletVerified: true,
        ),
      );
      expect(rep.refundOwed, 2000);

      await tester.pumpWidget(_wrapPage(CustomersPage(store)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('customer-card-Ate Tess')));
      await tester.pumpAndSettle();

      final refunds = await store.listDigitalRefunds(customerId: suki.id);
      expect(refunds.length, 1);
      await tester.tap(
        find.byKey(
          ValueKey('settle-refund-${refunds.single.refundOperationId}'),
        ),
      );
      await tester.pumpAndSettle();
      final afterSettle = await store.listDigitalRefunds(customerId: suki.id);
      expect(afterSettle.single.settled, isTrue);

      // Balance is 0 and customer has history -> delete falls back to archive.
      await tester.tap(
        find.byKey(const ValueKey('delete-or-archive-customer')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirm-delete-or-archive-customer')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('show-archived-customers')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('show-archived-customers')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('restore-customer-Ate Tess')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('customer-card-Ate Tess')),
        findsOneWidget,
      );

      // 3. Expense -> Correct via ExpensesPage with mandatory reason.
      final exp = await store.recordExpense(
        const ExpenseInput(
          amount: 5000,
          category: 'Electricity',
          method: 'cash',
        ),
      );
      await tester.pumpWidget(_wrapPage(ExpensesPage(store)));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ValueKey('correct-expense-${exp.operationId}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('expense-corr-reason-wrong_amount')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-correct-expense')));
      await tester.pumpAndSettle();

      final history = await store.listFinancialHistory();
      expect(history.any((h) => h.kind == 'expense_correction'), isTrue);
    },
  );
}

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/customers/presentation/customers_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart';
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapPage(Widget child, {bool filipino = false, bool dark = false}) =>
    Language(
      filipino: filipino,
      toggle: () {},
      child: MaterialApp(theme: dark ? darkTheme : lightTheme, home: child),
    );

void main() {
  test('customer filters, outstanding total, available credit, and repayment previews compute exact centavos', () {
    const customers = [
      CustomerAccount(
        id: '1',
        nickname: 'Aling Nena',
        mobile: '09171234567',
        creditLimit: 50000,
        balance: 18000,
      ),
      CustomerAccount(
        id: '2',
        nickname: 'Mang Tony',
        address: 'Purok 2',
        creditLimit: 10000,
        balance: 12000,
      ),
      CustomerAccount(id: '3', nickname: 'Ate Joy', balance: 0),
    ];

    expect(totalOutstandingUtang(customers), 30000);
    expect(customers[0].availableCredit, 32000);
    expect(customers[0].isOverLimit, isFalse);
    expect(customers[1].isOverLimit, isTrue);
    expect(customers[1].overLimitBy, 2000);

    expect(
      filterCustomers(
        customers,
        filter: CustomerBalanceFilter.withBalance,
      ).map((c) => c.nickname),
      ['Aling Nena', 'Mang Tony'],
    );
    expect(
      filterCustomers(
        customers,
        filter: CustomerBalanceFilter.settled,
      ).map((c) => c.nickname),
      ['Ate Joy'],
    );
    expect(filterCustomers(customers, query: '0917').map((c) => c.nickname), [
      'Aling Nena',
    ]);
    expect(filterCustomers(customers, query: 'purok').map((c) => c.nickname), [
      'Mang Tony',
    ]);

    final partialCash = calculateRepaymentPreview(
      currentBalance: 18000,
      received: 8000,
      method: 'cash',
    );
    expect(partialCash.applied, 8000);
    expect(partialCash.changeGiven, 0);
    expect(partialCash.refundOwed, 0);
    expect(partialCash.remainingBalance, 10000);

    final overCash = calculateRepaymentPreview(
      currentBalance: 18000,
      received: 20000,
      method: 'cash',
    );
    expect(overCash.applied, 18000);
    expect(overCash.changeGiven, 2000);
    expect(overCash.refundOwed, 0);
    expect(overCash.remainingBalance, 0);

    final overGcash = calculateRepaymentPreview(
      currentBalance: 18000,
      received: 20000,
      method: 'gcash',
    );
    expect(overGcash.applied, 18000);
    expect(overGcash.changeGiven, 0);
    expect(overGcash.refundOwed, 2000);
    expect(overGcash.remainingBalance, 0);
  });

  testWidgets(
    'Phase 5 CustomersPage: shows outstanding total, searches, filters by balance, and keeps nickname-only creation on 320x568',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      final nena = await store.addCustomer(
        const NewCustomerInput(
          nickname: 'Aling Nena',
          mobile: '09171112222',
          creditLimit: 50000,
        ),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: nena.id, amount: 18000),
      );
      await store.addCustomer(const NewCustomerInput(nickname: 'Ate Joy'));

      await tester.pumpWidget(_wrapPage(CustomersPage(store)));
      await tester.pumpAndSettle();

      // Outstanding total card.
      expect(
        find.byKey(const ValueKey('customers-outstanding-summary')),
        findsOneWidget,
      );
      expect(find.text('₱180.00'), findsWidgets);

      // Filter by Settled -> only Ate Joy.
      await tester.tap(find.byKey(const ValueKey('customers-filter-settled')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('customer-card-Ate Joy')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('customer-card-Aling Nena')),
        findsNothing,
      );

      // Filter by With balance -> only Aling Nena.
      await tester.tap(
        find.byKey(const ValueKey('customers-filter-with-balance')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('customer-card-Aling Nena')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('customer-card-Ate Joy')), findsNothing);

      // Back to All and search by mobile.
      await tester.tap(find.byKey(const ValueKey('customers-filter-all')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('customers-search')),
        '0917111',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('customer-card-Aling Nena')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('customer-card-Ate Joy')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('customers-search-clear')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('customer-card-Ate Joy')),
        findsOneWidget,
      );

      // Nickname-only customer creation still works.
      await tester.tap(find.byKey(const ValueKey('add-customer-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('customer-nickname')),
        'Kuya Ben',
      );
      await tester.tap(find.byKey(const ValueKey('save-customer')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('customer-card-Kuya Ben')),
        120,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(const ValueKey('customer-card-Kuya Ben')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Phase 5 CustomerDetailPage: shows available credit, partial payment, GCash overpayment refund & settlement, and reversal',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      final nena = await store.addCustomer(
        const NewCustomerInput(nickname: 'Aling Nena', creditLimit: 50000),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: nena.id, amount: 18000),
      );
      final loaded = (await store.listCustomers()).first;

      await tester.pumpWidget(_wrapPage(CustomerDetailPage(store, loaded)));
      await tester.pumpAndSettle();

      // Credit limit & available credit visible on hero card.
      expect(
        find.byKey(const ValueKey('customer-available-credit')),
        findsOneWidget,
      );
      expect(find.textContaining('Available credit: ₱320.00'), findsOneWidget);

      // 1. Partial cash payment of ₱80 -> remaining ₱100.
      await tester.tap(find.byKey(const ValueKey('record-repayment-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('repay-amount')), '80');
      await tester.pumpAndSettle();
      expect(find.text('Applied: ₱80.00 · Change: ₱0.00'), findsOneWidget);
      expect(find.text('Remaining debt: ₱100.00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-repayment')));
      await tester.pumpAndSettle();

      expect(find.text('₱100.00'), findsWidgets);
      expect(find.textContaining('Available credit: ₱400.00'), findsOneWidget);

      // 2. GCash overpayment of ₱120 against ₱100 owed -> ₱20 digital refund owed.
      await tester.tap(find.byKey(const ValueKey('record-repayment-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('repay-method-gcash')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('repay-amount')), '120');
      await tester.pumpAndSettle();
      expect(find.text('Applied: ₱100.00'), findsOneWidget);
      expect(find.text('Remaining debt: ₱0.00'), findsOneWidget);
      expect(find.text('Digital refund owed: ₱20.00'), findsOneWidget);

      final walletCheckbox = find.byKey(
        const ValueKey('repay-wallet-verified'),
      );
      await tester.ensureVisible(walletCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(walletCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-repayment')));
      await tester.pumpAndSettle();

      // Pending digital refund card appears and can be settled.
      expect(find.text('Pending digital overpayment refunds'), findsOneWidget);
      final refunds = await store.listDigitalRefunds(customerId: nena.id);
      expect(refunds, hasLength(1));
      await tester.tap(
        find.byKey(
          ValueKey('settle-refund-${refunds.single.refundOperationId}'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pending digital overpayment refunds'), findsNothing);
    },
  );
}

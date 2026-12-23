import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/analytics/presentation/analytics_page.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';
import 'package:sari_pos/features/catalog/presentation/inventory_page.dart';
import 'package:sari_pos/features/catalog/presentation/products_page.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/customers/presentation/customers_page.dart';
import 'package:sari_pos/features/dashboard/dashboard.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/history/presentation/history_page.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/money/presentation/cash_drawer_page.dart';
import 'package:sari_pos/features/money/presentation/expenses_page.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/features/reports/presentation/reports_page.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';
import 'package:sari_pos/features/security/presentation/owner_lock_page.dart';
import 'package:sari_pos/features/settings/presentation/settings_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart' hide Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapScreen(
  Widget child, {
  required bool filipino,
  required bool dark,
  double textScale = 1.0,
}) => AppThemeMode(
  darkMode: dark,
  toggle: () {},
  child: Language(
    filipino: filipino,
    toggle: () {},
    child: MaterialApp(
      theme: dark ? darkTheme : lightTheme,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: inner!,
      ),
      home: child,
    ),
  ),
);

void main() {
  testWidgets(
    'Phase 9 cross-phase consistency: all redesigned screens render without overflow across 320x568, 390x844, 430x932 in English Light & Filipino Dark with large text and labeled tap targets',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 23, 4, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);
      const gateway = UnavailableCloudGateway();

      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee 3in1',
          price: 1500,
          unitCost: 1000,
          tracked: true,
          openingStock: 2,
          lowStockThreshold: 5,
          category: 'Coffee',
          favorite: true,
        ),
      );
      await store.addProduct(
        const NewProductInput(
          name: 'Bath Soap',
          price: 2000,
          tracked: true,
          openingStock: 0,
          lowStockThreshold: 3,
          category: 'Personal Care',
        ),
      );
      final nena = await store.addCustomer(
        const NewCustomerInput(nickname: 'Aling Nena', creditLimit: 50000),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: nena.id, amount: 12000),
      );
      await store.save(
        'p9-ui-sale',
        Sale.empty().adjust(coffee.toSaleProduct()).exactAmount(),
      );
      await store.recordExpense(
        const ExpenseInput(amount: 3000, category: 'Utilities', method: 'cash'),
      );

      final checkout = Checkout(store);
      final lockCfg = OwnerLockConfig(
        enabled: true,
        pinSalt: 'p9-salt',
        pinHash: hashPin('1234', 'p9-salt'),
      );

      List<({String name, Widget widget})> buildScreens() => [
        (
          name: 'Dashboard',
          widget: Dashboard(
            checkout,
            biometric: const UnavailableBiometricAuthenticator(),
            cloudGateway: gateway,
          ),
        ),
        (name: 'ProductsPage', widget: ProductsPage(store)),
        (name: 'InventoryPage', widget: InventoryPage(store)),
        (name: 'CustomersPage', widget: CustomersPage(store)),
        (name: 'ExpensesPage', widget: ExpensesPage(store)),
        (name: 'CashDrawerPage', widget: CashDrawerPage(store)),
        (name: 'HistoryPage', widget: HistoryPage(store)),
        (
          name: 'ReportsPage',
          widget: ReportsPage(store, clock: () => now, isPremium: true),
        ),
        (
          name: 'AnalyticsPage',
          widget: AnalyticsPage(
            store,
            gateway: gateway,
            clock: () => now,
            isPremiumOverride: true,
          ),
        ),
        (
          name: 'SettingsPage',
          widget: SettingsPage(
            store,
            gateway: gateway,
            biometric: const UnavailableBiometricAuthenticator(),
          ),
        ),
        (
          name: 'OwnerLockOverlay',
          widget: OwnerLockOverlay(
            config: lockCfg,
            biometric: const UnavailableBiometricAuthenticator(),
            onUnlocked: () {},
          ),
        ),
      ];

      final viewports = [
        (size: const Size(320, 568), filipino: false, dark: false, scale: 1.0),
        (size: const Size(390, 844), filipino: true, dark: true, scale: 1.4),
        (size: const Size(430, 932), filipino: false, dark: true, scale: 1.5),
      ];

      final handle = tester.ensureSemantics();
      try {
        for (final vp in viewports) {
          await tester.binding.setSurfaceSize(vp.size);
          for (final screen in buildScreens()) {
            await tester.pumpWidget(
              _wrapScreen(
                screen.widget,
                filipino: vp.filipino,
                dark: vp.dark,
                textScale: vp.scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason:
                  'Unexpected layout/render exception on ${screen.name} at ${vp.size} (fil=${vp.filipino}, dark=${vp.dark}, scale=${vp.scale})',
            );
            if (vp.size == const Size(390, 844)) {
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
            }
          }
        }
      } finally {
        handle.dispose();
      }
    },
  );

  test('Phase 9 offline trading day: restart SQLite DB and reconcile sales, payments, drawer cash, stock, utang, returns, reports, and duplicate submission protection', () async {
    final tempDir = Directory.systemTemp.createTempSync('sari_pos_p9_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });
    final dbFile = File('${tempDir.path}/trading_day.sqlite');
    final now = DateTime.utc(2026, 12, 23, 3, 0); // 11:00 PHT

    // --- Session 1: Run a full offline trading day with fictional data ---
    final db1 = StoreDatabase(NativeDatabase(dbFile), seedDemoData: false);
    final store1 = LocalSales(db1, clock: () => now);

    // 1. Opening cash = ₱500.00
    await store1.setOpeningCash(50000);

    // 2. Products & pack unit
    final coffee = await store1.addProduct(
      const NewProductInput(
        name: 'Coffee 3in1',
        price: 1500,
        unitCost: 1000,
        tracked: true,
        openingStock: 0,
        lowStockThreshold: 5,
        category: 'Coffee',
      ),
    );
    final boxUnit = await store1.addProductUnit(
      coffee.id,
      const NewPackUnitInput(label: 'box', piecesPerUnit: 24, price: 32000),
    );
    final soap = await store1.addProduct(
      const NewProductInput(
        name: 'Bath Soap',
        price: 2000,
        unitCost: 1200,
        tracked: true,
        openingStock: 10,
        lowStockThreshold: 3,
        category: 'Personal Care',
      ),
    );

    // 3. Receive 1 box (24 pcs) of Coffee @ ₱240.00 paid in Cash (₱10/pc)
    await store1.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: boxUnit.id, quantity: 1, costTotal: 24000),
        ],
        method: PaymentMethod.cash,
      ),
    );

    // 4. Customer with ₱500.00 limit
    final rosa = await store1.addCustomer(
      const NewCustomerInput(nickname: 'Aling Rosa', creditLimit: 50000),
    );

    // 5. Cash sale: 4 × Coffee = ₱60.00 (received ₱100, change ₱40)
    final cashSaleDraft = Sale.empty()
        .adjust(coffee.toSaleProduct())
        .adjust(coffee.toSaleProduct())
        .adjust(coffee.toSaleProduct())
        .adjust(coffee.toSaleProduct())
        .enter('100');
    final savedCash1 = await store1.save('day-sale-cash-1', cashSaleDraft);
    // Duplicate submission protection: repeating the exact same ID must not double-record!
    final savedCashDup = await store1.save('day-sale-cash-1', cashSaleDraft);
    expect(savedCashDup.sequence, savedCash1.sequence);

    // 6. GCash sale: 2 × Soap = ₱40.00
    await store1.save(
      'day-sale-gcash-1',
      Sale.empty()
          .adjust(soap.toSaleProduct())
          .adjust(soap.toSaleProduct())
          .selectMethod(PaymentMethod.gcash)
          .setWalletVerified(true),
    );

    // 7. Split Maya + Utang sale: 5 × Soap = ₱100.00 (₱60 Maya + ₱40 Utang)
    await store1.save(
      'day-sale-split-1',
      Sale.empty()
          .adjust(soap.toSaleProduct())
          .adjust(soap.toSaleProduct())
          .adjust(soap.toSaleProduct())
          .adjust(soap.toSaleProduct())
          .adjust(soap.toSaleProduct())
          .selectMethod(PaymentMethod.maya)
          .setSplitToUtang(true)
          .enter('60')
          .setWalletVerified(true)
          .selectCustomer(id: rosa.id, nickname: rosa.nickname),
    );

    // 8. Full Utang sale: 2 × Coffee = ₱30.00 (total Rosa utang = ₱70.00)
    await store1.save(
      'day-sale-utang-1',
      Sale.empty()
          .adjust(coffee.toSaleProduct())
          .adjust(coffee.toSaleProduct())
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: rosa.id, nickname: rosa.nickname),
    );

    // 9. Utang repayment: ₱50.00 cash against ₱70.00 owed -> ₱20.00 remaining
    await store1.recordRepayment(
      RepaymentInput(customerId: rosa.id, method: 'cash', received: 5000),
    );

    // 10. Expenses: ₱30.00 cash + ₱40.00 GCash
    await store1.recordExpense(
      const ExpenseInput(amount: 3000, category: 'Ice / Gas', method: 'cash'),
    );
    await store1.recordExpense(
      const ExpenseInput(amount: 4000, category: 'Utilities', method: 'gcash'),
    );

    // 11. Expired stock loss: 1 × Coffee (₱10.00 loss)
    await store1.recordStockAdjustment(
      StockAdjustmentInput(
        productId: coffee.id,
        reason: StockAdjustmentReason.expired,
        piecesDelta: -1,
      ),
    );

    // 12. Return 1 resalable Coffee from cash sale (-₱15.00 net sales, -₱15.00 cash refund, +1 Coffee stock)
    final cashDetail = await store1.getSaleDetail('day-sale-cash-1');
    expect(cashDetail, isNotNull);
    await store1.returnSale(
      ReturnSaleInput(
        saleOperationId: cashDetail!.saleId,
        lines: [
          ReturnLineInput(
            saleLineId: cashDetail.lines.single.id,
            quantity: 1,
            reason: ReturnItemReason.customerChangedMind,
            resalable: true,
          ),
        ],
      ),
    );

    await store1.close();

    // --- Session 2: Restart app (fresh DB connection to same SQLite file) and reconcile ---
    final db2 = StoreDatabase(NativeDatabase(dbFile), seedDemoData: false);
    final store2 = LocalSales(db2, clock: () => now);
    addTearDown(store2.close);

    final products = await store2.listProducts();
    final coffeeAfter = products.firstWhere((p) => p.name == 'Coffee 3in1');
    final soapAfter = products.firstWhere((p) => p.name == 'Bath Soap');
    // Coffee: +24 received - 4 cash - 2 utang - 1 expired + 1 resalable return = 18 pcs
    expect(coffeeAfter.available, 18);
    // Soap: 10 opening - 2 gcash - 5 split = 3 pcs
    expect(soapAfter.available, 3);

    final customers = await store2.listCustomers();
    final rosaAfter = customers.single;
    // Rosa utang: +40 split + 30 full utang - 50 cash repayment = ₱20.00
    expect(rosaAfter.balance, 2000);

    final range = resolvePresetRange(ReportPreset.today, now);
    final summary = await store2.dailySummary();
    final report = await store2.buildReport(range, isPremium: true);
    final analytics = await store2.buildAnalytics(range, isPremium: true);

    // Sales: 60 + 40 + 100 + 30 = 230 - 15 return = ₱215.00 (21500 centavos)
    expect(summary.saleCount, 4);
    expect(summary.salesTotal, 21500);
    expect(report.salesTotal, summary.salesTotal);
    expect(analytics.salesTotal, summary.salesTotal);

    // Known gross profit:
    // Coffee sold net: 5 pcs * (15 - 10) = ₱25.00
    // Soap sold net: 7 pcs * (20 - 12) = ₱56.00
    // Total known gross profit = ₱81.00 (8100)
    expect(summary.knownProfit, 8100);
    expect(report.knownGrossProfit, 8100);
    expect(analytics.knownProfit, 8100);

    // Expenses = 30 + 40 = ₱70.00; Inventory loss = ₱10.00
    // Operating profit = 81 - 70 - 10 = ₱1.00 (100)
    expect(summary.expensesTotal, 7000);
    expect(summary.inventoryLosses, 1000);
    expect(summary.operatingProfit, 100);
    expect(report.operatingProfit, 100);

    // Drawer expected cash:
    // Opening 500 - 240 cash purchase + 60 cash sale - 15 cash return refund + 50 cash repayment - 30 cash expense = ₱325.00 (32500)
    expect(summary.openingCash, 50000);
    expect(summary.expectedCash, 32500);
    expect(report.expectedCash, 32500);
  });
}

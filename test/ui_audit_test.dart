import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/cloud/domain/backup_and_account.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/infrastructure/database/database.dart' hide Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/main.dart';

void main() {
  testWidgets('Compact dashboard shortcuts open the correct store tools', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    final db = StoreDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(SariPos(store: LocalSales(db)));
    await tester.pumpAndSettle();
    final connectivity = find.byKey(const ValueKey('connectivity-indicator'));
    expect(
      find.descendant(of: connectivity, matching: find.byType(Icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: connectivity, matching: find.byType(Text)),
      findsNothing,
    );
    for (final (key, title) in [
      ('quick-collect', 'Customers & Utang'),
      ('quick-expense', 'Expenses'),
      ('quick-receive', 'Receive Stock'),
    ]) {
      final action = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        action,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.text(title), findsWidgets);
      if (key != 'quick-receive') {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets(
    'UI Audit: global bottom nav, tappable metric cards, sub-page hiding, and Dark Mode contrast',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = LocalSales(db);

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // 1. Dashboard header, business date, connectivity indicator, 2x2 grid, global bottom bar.
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.byKey(const ValueKey('dashboard-header')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('connectivity-indicator')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nav-dashboard')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-products')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-customers')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-more')), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsOneWidget);
      expect(find.text('Sell'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('dashboard-analytics-cue')),
        findsOneWidget,
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Suki'), findsOneWidget);

      // Tap connectivity indicator cleanly without errors.
      await tester.tap(find.byKey(const ValueKey('connectivity-indicator')));
      await tester.pumpAndSettle();

      // 2. Verify strong & amount have null color so they adapt to Dark Mode.
      expect(strong.color, isNull);
      expect(amount.color, isNull);

      // 3. Global bottom bar navigation: Products -> Add Product (bottom nav hidden).
      await tester.tap(find.byKey(const ValueKey('nav-products')));
      await tester.pumpAndSettle();
      expect(find.text('Products'), findsWidgets);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-product-button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('filter-favorite-products')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('add-product-button')));
      await tester.pumpAndSettle();
      expect(find.text('Add Product'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 4. Global bottom bar: Customers -> Add Customer (bottom nav hidden).
      await tester.tap(find.byKey(const ValueKey('nav-customers')));
      await tester.pumpAndSettle();
      expect(find.text('Customers & Utang'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('add-customer-button')));
      await tester.pumpAndSettle();
      expect(find.text('Add Customer'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 5. Global bottom bar: More -> Settings -> toggle Dark Mode and verify ThemeData.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.text('More'), findsWidgets);
      final settings = find.byKey(const ValueKey('shortcut-settings'));
      await tester.scrollUntilVisible(
        settings,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsWidgets);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-dark-mode-toggle')),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-dark-mode-toggle')));
      await tester.pumpAndSettle();

      final scaffoldContext = tester.element(find.byType(Scaffold).last);
      expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
      expect(scaffoldContext.colors.background, const Color(0xff0f172a));
      expect(scaffoldContext.colors.surface, const Color(0xff1e293b));
      expect(scaffoldContext.colors.primary, const Color(0xff10b981));
      expect(scaffoldContext.colors.heroBg, const Color(0xff065f46));
      expect(scaffoldContext.colors.onHero, const Color(0xfff8fafc));
      expect(scaffoldContext.colors.textMuted, const Color(0xff94a3b8));

      // 6. Global bottom bar: Home returns to Dashboard cleanly in Dark Mode.
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);

      // 7. Tappable 2x2 metric cards: Expenses -> ExpensesPage.
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.text('Record expense'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();

      // 8. Center Sell button opens New Sale with bottom nav hidden.
      await tester.tap(find.byKey(const ValueKey('fab-new-sale')));
      await tester.pumpAndSettle();
      expect(find.text('New Sale'), findsOneWidget);
      expect(find.byKey(const ValueKey('fab-new-sale')), findsNothing);
    },
  );

  test('Financial integrity: voidSale blocks sales with returns & buildReport excludes voided sales from product breakdown', () async {
    final db = StoreDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.utc(2026, 12, 16, 4);
    final sales = LocalSales(db, clock: () => now);

    final product = await sales.addProduct(
      const NewProductInput(
        name: 'Sardines',
        price: 2500,
        tracked: true,
        openingStock: 10,
      ),
    );
    final saleProduct = product.toSaleProduct();

    // Sale 1: 2x Sardines (₱50.00), then voided.
    final s1 = Sale.empty()
        .adjust(saleProduct)
        .adjust(saleProduct)
        .exactAmount();
    await sales.save('sale-void-test-1', s1);
    await sales.voidSale(
      const VoidSaleInput(
        saleOperationId: 'sale-void-test-1',
        reason: VoidSaleReason.wrongItems,
      ),
    );

    // Sale 2: 2x Sardines (₱50.00), 1 returned, then attempting void must fail with hasReturns.
    final s2 = Sale.empty()
        .adjust(saleProduct)
        .adjust(saleProduct)
        .exactAmount();
    await sales.save('sale-return-test-2', s2);
    final detail = await sales.getSaleDetail('sale-return-test-2');
    await sales.returnSale(
      ReturnSaleInput(
        saleOperationId: 'sale-return-test-2',
        lines: [
          ReturnLineInput(
            saleLineId: detail!.lines.first.id,
            quantity: 1,
            reason: ReturnItemReason.damaged,
            resalable: false,
          ),
        ],
      ),
    );

    await expectLater(
      sales.voidSale(
        const VoidSaleInput(
          saleOperationId: 'sale-return-test-2',
          reason: VoidSaleReason.wrongItems,
        ),
      ),
      throwsA(SaleCorrectionConflict.hasReturns),
    );

    // Report productSales must exclude the voided sale AND deduct the 1 returned item (1 pc / ₱25 net from sale 2).
    final report = await sales.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
      isPremium: true,
    );
    expect(report.productSales.length, 1);
    expect(report.productSales.first.productName, 'Sardines');
    expect(report.productSales.first.piecesSold, 1);
    expect(report.productSales.first.revenue, 2500);
  });

  test(
    'UnavailableCloudGateway fails closed with offlineUnavailable',
    () async {
      const gateway = UnavailableCloudGateway();
      await expectLater(
        gateway.signInOnline(email: 'owner@example.com', password: 'secret'),
        throwsA(BackupConflict.offlineUnavailable),
      );
    },
  );
}

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/application/barcode_scanner.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';
import 'package:sari_pos/features/checkout/domain/quick_sale.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/cloud/domain/backup_and_account.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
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
      ('quick-collect', 'Suki & Utang'),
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
      expect(find.text('Sari POS'), findsOneWidget);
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

      // 3. Global bottom bar navigation: Products (persistent top-level tab, no Back) -> Add Product (bottom nav hidden).
      await tester.tap(find.byKey(const ValueKey('nav-products')));
      await tester.pumpAndSettle();
      expect(find.text('Products'), findsWidgets);
      expect(find.byTooltip('Back'), findsNothing);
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
      expect(find.text('Suki & Utang'), findsOneWidget);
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
      expect(find.text('Sari POS'), findsOneWidget);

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

  testWidgets(
    'Dashboard UI/UX upgrades: out-of-stock split, negative profit trend, filtered Collect Utang, connectivity feedback, morning prompt, latest sale details, and More back-stack',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 28, 6, 15); // 2:15 PM Manila
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      // 1. Morning empty-day prompt appears when 0 sales and no opening cash, and can be dismissed.
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-morning-prompt')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('dismiss-morning-prompt')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-morning-prompt')),
        findsNothing,
      );

      // 2. Seed out-of-stock (no threshold), low-stock, missing-cost sale, stock loss, expense -> negative net profit, and 2 customers (1 with debt, 1 settled).
      await store.addProduct(
        const NewProductInput(
          name: 'Zero Stock Vinegar',
          price: 2500,
          tracked: true,
          openingStock: 0,
        ),
      );
      final milk = await store.addProduct(
        const NewProductInput(
          name: 'Evap Milk',
          price: 3500,
          unitCost: 2000,
          tracked: true,
          openingStock: 3,
          lowStockThreshold: 5,
        ),
      );
      await store.recordStockAdjustment(
        StockAdjustmentInput(
          productId: milk.id,
          piecesDelta: -1,
          reason: StockAdjustmentReason.damaged,
        ),
      );
      await store.recordExpense(
        const ExpenseInput(
          amount: 50000,
          category: 'Utilities',
          method: 'cash',
        ),
      );
      await store.save(
        'dash-ux-sale-1',
        Sale.empty()
            .adjustQuick(
              const QuickSaleLine(id: 'qs-1', name: 'Load', price: 10000),
            )
            .enter('150'),
      );
      final debtor = await store.addCustomer(
        const NewCustomerInput(nickname: 'Mang Bert'),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: debtor.id, amount: 125000),
      );
      await store.addCustomer(const NewCustomerInput(nickname: 'Ate Settled'));

      // Reload dashboard by tapping Home.
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();

      // Net profit is negative -> downward trend icon + both missing cost and stock loss notes.
      final profitCard = find.byKey(const ValueKey('kpi-net-profit'));
      expect(
        find.descendant(of: profitCard, matching: find.text('Net profit')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: profitCard,
          matching: find.byIcon(Icons.trending_down_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: profitCard,
          matching: find.textContaining('missing cost'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: profitCard,
          matching: find.textContaining('stock loss'),
        ),
        findsOneWidget,
      );

      // Thousands-formatted utang figure.
      expect(find.text('₱1,250.00'), findsOneWidget);

      // Out-of-stock + low-stock unified alert banner.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('low-stock-alert')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1 out of stock · 1 low stock'), findsOneWidget);

      // Latest sale shows time + paid/change details + History header button.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('latest-sale')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const ValueKey('latest-sale-view-history')),
        findsOneWidget,
      );
      expect(find.text('2:15 PM'), findsOneWidget);
      expect(find.text('Cash · Paid ₱150.00 · Change ₱50.00'), findsOneWidget);

      // Connectivity tap shows non-blocking SnackBar with status and Backup action.
      await tester.tap(find.byKey(const ValueKey('connectivity-indicator')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Offline'), findsOneWidget);
      expect(find.text('Backup'), findsOneWidget);

      // Collect utang pre-filters to debtors only (Mang Bert visible, Ate Settled hidden).
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('quick-collect')),
        -120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('quick-collect')));
      await tester.pumpAndSettle();
      expect(find.text('Mang Bert'), findsOneWidget);
      expect(find.text('Ate Settled'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // More -> Reports -> Back returns to More (preserving back-stack).
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('shortcut-reports')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('shortcut-reports')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shortcut-reports')), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard colorize: AA contrast tokens, watermark hero artwork, semantic quick actions, and pending backup dot',
    (tester) async {
      double contrastRatio(Color fg, Color bg) {
        final l1 = fg.computeLuminance();
        final l2 = bg.computeLuminance();
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      // Verify Light & Dark hero + warning contrast meet WCAG AA (4.5:1).
      expect(
        contrastRatio(SariColors.light.onHero, SariColors.light.heroChipBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(SariColors.dark.onHero, SariColors.dark.heroChipBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(SariColors.light.heroSecondary, SariColors.light.heroBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(SariColors.dark.heroSecondary, SariColors.dark.heroBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(SariColors.light.warning, SariColors.light.warningSoft),
        greaterThanOrEqualTo(4.5),
      );

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = LocalSales(db);
      final gateway = SimulatedCloudGateway();

      // Record a sale so pending local changes exist.
      await store.save(
        'colorize-sale-1',
        Sale.empty()
            .adjustQuick(
              const QuickSaleLine(id: 'qs-c1', name: 'Coffee', price: 1500),
            )
            .enter('20'),
      );

      await tester.pumpWidget(SariPos(store: store, cloudGateway: gateway));
      await tester.pumpAndSettle();

      // Hero uses debossed watermark mode while default artwork stays full color.
      final heroArt = tester.widget<SariStorefrontArtwork>(
        find.descendant(
          of: find.byKey(const ValueKey('dashboard-sales-hero')),
          matching: find.byType(SariStorefrontArtwork),
        ),
      );
      expect(heroArt.watermark, isTrue);
      expect(const SariStorefrontArtwork().watermark, isFalse);

      // Connectivity indicator stays icon-only and displays amber pending dot + count tooltip.
      final connectivity = find.byKey(const ValueKey('connectivity-indicator'));
      expect(
        find.descendant(of: connectivity, matching: find.byType(Icon)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: connectivity, matching: find.byType(Text)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('connectivity-pending-dot')),
        findsOneWidget,
      );
      final connButton = tester.widget<IconButton>(connectivity);
      expect(connButton.tooltip, contains('pending'));

      // Quick actions mirror KPI domain colors (warning / info / emerald).
      final collectTile = tester.widget<SariActionTile>(
        find.byKey(const ValueKey('quick-collect')),
      );
      final expenseTile = tester.widget<SariActionTile>(
        find.byKey(const ValueKey('quick-expense')),
      );
      final receiveTile = tester.widget<SariActionTile>(
        find.byKey(const ValueKey('quick-receive')),
      );
      expect(collectTile.iconColor, SariColors.light.warning);
      expect(expenseTile.iconColor, SariColors.light.info);
      expect(receiveTile.iconColor, SariColors.light.primaryStrong);
    },
  );

  testWidgets(
    'Dashboard adapt & persistent tabs (F1-F3): IndexedStack preserves search state, system Back returns Home, deduplicated More, unified Sari POS title, and wide 2-pane nav rail',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = LocalSales(db);

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // F3: Empty store-name fallback is unified to "Sari POS" on Dashboard and More.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('dashboard-header')),
          matching: find.text('Sari POS'),
        ),
        findsOneWidget,
      );
      expect(find.byType(BottomAppBar), findsOneWidget);
      expect(find.byKey(const ValueKey('global-nav-rail')), findsNothing);

      // F2: More has no Back arrow and does not duplicate Products or Customers.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Back'), findsNothing);
      expect(find.text('Sari POS'), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-products')), findsNothing);
      expect(find.byKey(const ValueKey('shortcut-utang')), findsNothing);
      expect(find.byKey(const ValueKey('shortcut-inventory')), findsOneWidget);

      // F1: Products tab preserves search state across Home <-> Products switches and has no Back arrow.
      await tester.tap(find.byKey(const ValueKey('nav-products')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Back'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('products-search')),
        'Coffee',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-sales-hero')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('nav-products')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('products-search')))
            .controller
            ?.text,
        'Coffee',
      );

      // System Back from non-Home tab switches smoothly back to Home.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-sales-hero')),
        findsOneWidget,
      );

      // 2. Tablet & landscape (>= 600dp): swaps BottomAppBar for leading nav rail and splits Dashboard into 2 panes.
      for (final wideSize in const [Size(768, 1024), Size(800, 360)]) {
        tester.view.physicalSize = wideSize;
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('global-nav-rail')), findsOneWidget);
        expect(find.byType(BottomAppBar), findsNothing);

        final heroRect = tester.getRect(
          find.byKey(const ValueKey('dashboard-sales-hero')),
        );
        final quickRect = tester.getRect(
          find.byKey(const ValueKey('quick-collect')),
        );
        expect(heroRect.left, lessThan(quickRect.left));
        expect(tester.takeException(), isNull);
      }

      // Navigation rail switches cleanly to More and back to Home.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('global-nav-rail')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-inventory')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dashboard-sales-hero')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Dashboard distill: distinct card deep-links (Latest sale -> receipt, Digital receipts -> Payments, Net profit -> P&L) and quiet KPI headers',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      // Seed a GCash sale so Digital receipts and Latest sale both render.
      await store.save(
        'distill-gcash-sale',
        Sale.empty()
            .adjustQuick(
              const QuickSaleLine(id: 'qs-d1', name: 'Rice 1kg', price: 6500),
            )
            .selectMethod(PaymentMethod.gcash)
            .setWalletVerified(true),
      );

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // KPI cards have no repetitive chevron clutter.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kpi-net-profit')),
          matching: find.byIcon(Icons.chevron_right),
        ),
        findsNothing,
      );

      // Net profit deep-links straight to Profit & Loss section.
      await tester.tap(find.byKey(const ValueKey('kpi-net-profit')));
      await tester.pumpAndSettle();
      expect(find.text('1. Sales & 2. Profit and Loss'), findsOneWidget);
      expect(find.text('3. Payment Breakdown'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Digital receipts deep-links straight to Payment Breakdown section.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('digital-receipts-card')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('digital-receipts-card')));
      await tester.pumpAndSettle();
      expect(find.text('3. Payment Breakdown'), findsOneWidget);
      expect(find.text('1. Sales & 2. Profit and Loss'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Latest sale card opens the specific receipt (SaleCorrectionPage), while History link opens Financial History.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('latest-sale')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('latest-sale')));
      await tester.pumpAndSettle();
      expect(find.text('Sale Details'), findsOneWidget);
      expect(find.textContaining('Rice 1kg'), findsOneWidget);
      expect(find.text('Financial History'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('latest-sale-view-history')));
      await tester.pumpAndSettle();
      expect(find.text('Financial History'), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard harden, optimize, typeset, and polish: 48dp targets, 8dp spacing, SQLite active counts, >=12px badges, and opaque dark tokens',
    (tester) async {
      double contrastRatio(Color fg, Color bg) {
        final l1 = fg.computeLuminance();
        final l2 = bg.computeLuminance();
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      // 1. Dark soft tint tokens are opaque and meet WCAG AA (>= 4.5:1).
      for (final (fg, bg) in [
        (SariColors.dark.primaryStrong, SariColors.dark.primarySoft),
        (SariColors.dark.warning, SariColors.dark.warningSoft),
        (SariColors.dark.danger, SariColors.dark.dangerSoft),
        (SariColors.dark.info, SariColors.dark.infoSoft),
        (SariColors.dark.badgeFg, SariColors.dark.badgeBg),
      ]) {
        expect(bg.a, equals(1.0));
        expect(contrastRatio(fg, bg), greaterThanOrEqualTo(4.5));
      }

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      // 2. Verify SQLite dailySummary active counts exclude archived rows.
      final activeProd = await store.addProduct(
        const NewProductInput(
          name: 'Active Soda',
          price: 2000,
          tracked: true,
          openingStock: 0,
        ),
      );
      final archivedProd = await store.addProduct(
        const NewProductInput(name: 'Old Candy', price: 500, tracked: false),
      );
      await store.archiveProduct(archivedProd.id);
      await store.addCustomer(const NewCustomerInput(nickname: 'Active Suki'));
      final archivedCust = await store.addCustomer(
        const NewCustomerInput(nickname: 'Old Suki'),
      );
      await store.archiveCustomer(archivedCust.id);

      final summary = await store.dailySummary();
      expect(summary.activeProductCount, 1);
      expect(summary.activeCustomerCount, 1);
      expect(summary.outOfStockCount, 1);
      expect(activeProd.id, isNotEmpty);

      // 3. Morning prompt Set button is >= 48dp tall with >= 8dp gap from Dismiss.
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      final setRect = tester.getRect(
        find.byKey(const ValueKey('morning-set-opening-cash')),
      );
      final dismissRect = tester.getRect(
        find.byKey(const ValueKey('dismiss-morning-prompt')),
      );
      expect(setRect.height, greaterThanOrEqualTo(48));
      expect(dismissRect.left - setRect.right, greaterThanOrEqualTo(8));

      // 4. Record a sale and check History button >= 48dp tall.
      await store.save(
        'harden-sale-1',
        Sale.empty()
            .adjustQuick(
              const QuickSaleLine(id: 'qs-h1', name: 'Bread', price: 3500),
            )
            .exactAmount(),
      );
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('latest-sale-view-history')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('latest-sale-view-history')))
            .height,
        greaterThanOrEqualTo(48),
      );

      // 5. Open More: subscription badge is >= 48dp tall and >= 12px text; Inventory attention badge matches SQLite count.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      final subBadgeFinder = find.byKey(
        const ValueKey('drawer-subscription-badge'),
      );
      expect(tester.getSize(subBadgeFinder).height, greaterThanOrEqualTo(48));
      final subText = tester.widget<Text>(
        find.descendant(of: subBadgeFinder, matching: find.byType(Text)),
      );
      expect(subText.style?.fontSize ?? 12, greaterThanOrEqualTo(12));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('drawer-inventory-attention-count')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Dashboard clarify, distill, and preview harden (F2-F5): amber missing-cost note, Add expense autofocus, Utang KPI vs Collect utang, daily totals guide, and muted preview nav',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      // Seed missing-cost sale + 1 debtor + 1 settled customer.
      await store.save(
        'f2-sale-1',
        Sale.empty()
            .adjustQuick(
              const QuickSaleLine(id: 'qs-f2', name: 'Load', price: 5000),
            )
            .exactAmount(),
      );
      final debtor = await store.addCustomer(
        const NewCustomerInput(nickname: 'Mang Tony'),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: debtor.id, amount: 8000),
      );
      await store.addCustomer(const NewCustomerInput(nickname: 'Ate Clear'));

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // F2: Keep "Net profit" label and highlight missing-cost subtitle in warning amber.
      final profitCard = find.byKey(const ValueKey('kpi-net-profit'));
      expect(
        find.descendant(of: profitCard, matching: find.text('Net profit')),
        findsOneWidget,
      );
      final missingCostText = tester.widget<Text>(
        find.descendant(
          of: profitCard,
          matching: find.textContaining('missing cost'),
        ),
      );
      expect(missingCostText.style?.color, SariColors.light.warning);

      // F3a: Expenses KPI opens ExpensesPage without autofocus; Add expense opens with autofocus.
      await tester.tap(find.byKey(const ValueKey('kpi-expenses')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('expense-amount')))
            .autofocus,
        isFalse,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('quick-expense')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('expense-amount')))
            .autofocus,
        isTrue,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // F3b: Utang KPI opens all Suki (both visible), distinct from Collect utang (debtors only).
      await tester.tap(find.byKey(const ValueKey('kpi-utang')));
      await tester.pumpAndSettle();
      expect(find.text('Mang Tony'), findsOneWidget);
      expect(find.text('Ate Clear'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // F4: Daily totals guide opens from Dashboard and closes cleanly.
      final guideBtn = find.byKey(const ValueKey('dashboard-totals-guide'));
      await tester.scrollUntilVisible(
        guideBtn,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.getSize(guideBtn).height, greaterThanOrEqualTo(48));
      await tester.tap(guideBtn);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('daily-totals-guide-sheet')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('daily-totals-guide-close')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('daily-totals-guide-sheet')),
        findsNothing,
      );

      // F5: Preview mode (store: null) mutes Products and Suki global nav items.
      await tester.pumpWidget(const SariPos(key: ValueKey('preview-app')));
      await tester.pumpAndSettle();
      final prodOpacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byKey(const ValueKey('nav-products')),
          matching: find.byType(Opacity),
        ),
      );
      final sukiOpacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byKey(const ValueKey('nav-customers')),
          matching: find.byType(Opacity),
        ),
      );
      expect(prodOpacity.opacity, lessThan(1.0));
      expect(sukiOpacity.opacity, lessThan(1.0));
    },
  );

  testWidgets(
    'Checkout continuous barcode scan adds multiple items without closing and updates live summary',
    (tester) async {
      final db = StoreDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = LocalSales(db);
      await store.addProduct(
        const NewProductInput(
          name: 'Lucky Me',
          price: 1500,
          barcode: '480001',
          tracked: false,
        ),
      );
      final feedbacks = <ContinuousScanFeedback>[];
      final summaries = <String>[];
      final scanner = _FakeContinuousScanner((onCode, summaryBuilder) {
        feedbacks.add(onCode('480001'));
        summaries.add(summaryBuilder!());
        feedbacks.add(onCode('480001'));
        summaries.add(summaryBuilder());
        feedbacks.add(onCode('999999'));
        summaries.add(summaryBuilder());
      });

      await tester.pumpWidget(SariPos(store: store, scanner: scanner));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('fab-new-sale')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('scan-barcode')));
      await tester.pumpAndSettle();

      expect(feedbacks.length, 3);
      expect(feedbacks[0].found, isTrue);
      expect(feedbacks[0].message, 'Added 1 Lucky Me');
      expect(feedbacks[1].found, isTrue);
      expect(feedbacks[2].found, isFalse);
      expect(feedbacks[2].message, contains('999999'));
      expect(summaries, [
        '1 item · ₱15.00',
        '2 items · ₱30.00',
        '2 items · ₱30.00',
      ]);
      // Basket on Selection reflects both scanned items.
      expect(find.textContaining('₱30.00'), findsWidgets);
    },
  );
}

class _FakeContinuousScanner implements ContinuousBarcodeScanner {
  _FakeContinuousScanner(this.onOpen);
  final void Function(
    ContinuousScanFeedback Function(String code) onCode,
    String Function()? summaryBuilder,
  )
  onOpen;

  @override
  Future<ScanResult> scan(BuildContext context) async =>
      (status: ScanStatus.cancelled, code: null);

  @override
  Future<ScanStatus> scanContinuous(
    BuildContext context, {
    required ContinuousScanFeedback Function(String code) onCode,
    Listenable? summaryListenable,
    String Function()? summaryBuilder,
  }) async {
    onOpen(onCode, summaryBuilder);
    return ScanStatus.scanned;
  }
}

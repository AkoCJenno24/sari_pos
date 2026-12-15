import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/application/barcode_scanner.dart';
import 'package:sari_pos/features/catalog/application/store_workspace.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/checkout/application/sale_store.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/dashboard/domain/daily_summary.dart';
import 'package:sari_pos/main.dart';

class FakeWorkspace implements SaleStore, StoreWorkspace {
  final List<StoreProduct> _products = [
    const StoreProduct(
      id: 'p-coffee',
      unitId: 'u-coffee',
      name: 'Coffee',
      price: 1300,
      tracked: true,
      available: 100,
      imageKey: 'coffee',
    ),
    const StoreProduct(
      id: 'p-soap',
      unitId: 'u-soap',
      name: 'Soap',
      price: 1900,
      tracked: true,
      available: 100,
      imageKey: 'soap',
    ),
  ];
  int _seq = 1;
  int _saleCount = 0;
  int _salesTotal = 0;
  int _cashMovement = 0;
  int _gcashTotal = 0;
  int _mayaTotal = 0;
  int _knownProfit = 0;
  int _unknownCostSales = 0;
  SavedReceipt? _last;

  @override
  Future<void> close() async {}

  @override
  Future<SavedReceipt?> latest() async => _last;

  @override
  Future<List<StoreProduct>> listProducts() async => List.of(_products);

  @override
  Future<StoreProduct> addProduct(NewProductInput input) async {
    final created = StoreProduct(
      id: 'p-${_products.length + 1}',
      unitId: 'u-${_products.length + 1}',
      name: input.name,
      price: input.price,
      tracked: input.tracked,
      available: input.tracked ? input.openingStock : null,
      category: input.category,
      favorite: input.favorite,
      imageKey: input.imageKey,
      lowStockThreshold: input.tracked ? input.lowStockThreshold : null,
      barcode: input.barcode,
    );
    _products.add(created);
    return created;
  }

  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    _seq++;
    _saleCount++;
    _salesTotal += sale.total;
    switch (sale.method) {
      case PaymentMethod.cash:
        _cashMovement += sale.total;
      case PaymentMethod.gcash:
        _gcashTotal += sale.total;
      case PaymentMethod.maya:
        _mayaTotal += sale.total;
    }
    for (final entry in sale.items.entries) {
      _unknownCostSales += entry.key.price * entry.value;
    }
    for (final entry in sale.quickItems.entries) {
      final revenue = entry.key.price * entry.value;
      if (entry.key.cost != null) {
        _knownProfit += revenue - entry.key.cost! * entry.value;
      } else {
        _unknownCostSales += revenue;
      }
    }
    final receipt = (
      id: id,
      sequence: _seq,
      total: sale.total,
      received: sale.received!,
      change: sale.balance!,
    );
    _last = receipt;
    return receipt;
  }

  @override
  Future<DailySummary> dailySummary() async => DailySummary(
    businessDate: '2026-12-16',
    saleCount: _saleCount,
    salesTotal: _salesTotal,
    knownProfit: _knownProfit,
    unknownCostSales: _unknownCostSales,
    cashMovement: _cashMovement,
    gcashTotal: _gcashTotal,
    mayaTotal: _mayaTotal,
    lowStockCount: _products.where((p) => p.isLowStock).length,
    lastReceipt: _last,
  );
}

class DelayedStore implements SaleStore {
  final pending = Completer<SavedReceipt>();
  final attempts = <String>[];
  @override
  Future<SavedReceipt?> latest() async => null;
  @override
  Future<void> close() async {}
  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    attempts.add(id);
    if (attempts.length == 1) return pending.future;
    return (
      id: id,
      sequence: 2,
      total: sale.total,
      received: sale.received!,
      change: sale.balance!,
    );
  }
}

Future<void> tap(WidgetTester tester, String label) async {
  await tester.tap(
    label.length == 1 ? find.byKey(ValueKey('cash-$label')) : find.text(label),
  );
  await tester.pumpAndSettle();
}

Future<void> start(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SariPos());
  expect(find.text('DEMO'), findsOneWidget);
  await tap(tester, 'New Sale');
}

Future<void> basket(WidgetTester tester) async {
  for (final label in ['Coffee', 'Coffee', 'Soap', 'Review & Pay']) {
    await tap(tester, label);
  }
}

void main() {
  for (final back in ['System', 'Toolbar', 'Direct']) {
    testWidgets('$back Back immediately after confirmation keeps the receipt', (
      tester,
    ) async {
      final store = DelayedStore();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');
      await basket(tester);
      await tap(tester, 'Exact Amount');
      final form = tester.element(find.text('Confirm cash'));
      final route = ModalRoute.of(form)!;
      await tester.tap(find.text('Confirm cash'));
      // Intentionally no pump between the confirmation and Back.
      switch (back) {
        case 'System':
          await tester.binding.handlePopRoute();
        case 'Toolbar':
          await tester.tap(find.byTooltip('Back'));
        case 'Direct':
          Navigator.pop(form);
      }
      expect(route.isCurrent, isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(form.mounted, isFalse);
      expect(route.isCurrent, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Demo sale complete'), findsNothing);
      store.pending.complete((
        id: store.attempts.single,
        sequence: 2,
        total: 4500,
        received: 4500,
        change: 0,
      ));
      await tester.pumpAndSettle();
      expect(route.isCurrent, isTrue);
      expect(find.text('Saved on device #2'), findsOneWidget);
      expect(find.text('Demo sale complete'), findsOneWidget);
      expect(store.attempts, hasLength(1));
      await tap(tester, 'New Sale');
      expect(find.text('0 items'), findsOneWidget);
    });
  }
  testWidgets('removing the payment route cannot lose a committed receipt', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    final form = tester.element(find.text('Confirm cash'));
    await tester.tap(find.text('Confirm cash'));
    Navigator.of(form).removeRoute(ModalRoute.of(form)!);
    await tester.pump();
    await tester.pump();
    expect(form.mounted, isFalse);
    store.pending.complete((
      id: store.attempts.single,
      sequence: 2,
      total: 4500,
      received: 4500,
      change: 0,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Saved on device #2'), findsOneWidget);
    await tap(tester, 'New Sale');
    expect(find.text('0 items'), findsOneWidget);
  });
  testWidgets('a rejected save restores editable payment and normal Back', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    await tester.tap(find.text('Confirm cash'));
    await tester.pump();
    store.pending.completeError(SaleConflict.insufficientStock);
    await tester.pumpAndSettle();
    expect(find.textContaining('Not enough demo stock'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('3 items'), findsOneWidget);
  });
  testWidgets('no success before commit and retry restores the saved receipt', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    await tester.tap(find.text('Confirm cash'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Demo sale complete'), findsNothing);
    store.pending.completeError(StateError('lost acknowledgement'));
    await tester.pumpAndSettle();
    expect(find.text('Demo sale complete'), findsNothing);
    await tap(tester, 'Retry');
    expect(store.attempts.length, 2);
    expect(store.attempts.first, store.attempts.last);
    expect(find.text('Saved on device #2'), findsOneWidget);
    await tap(tester, 'Back to Dashboard');
    expect(find.text('Last saved sale #2'), findsOneWidget);
  });
  testWidgets('cashier script at 320 by 568', (tester) async {
    await start(tester);
    bool enabled(String label) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, label))
            .onPressed !=
        null;
    expect(enabled('Review & Pay'), isFalse);
    await basket(tester);
    expect(find.text('₱45.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove one Coffee'));
    await tester.pumpAndSettle();
    expect(find.text('₱32.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Add one Coffee'));
    await tester.pumpAndSettle();
    expect(enabled('Confirm cash'), isFalse);
    for (final key in ['4', '0']) {
      await tap(tester, key);
    }
    expect(find.text('Short'), findsOneWidget);
    expect(find.text('₱5.00'), findsOneWidget);
    expect(enabled('Confirm cash'), isFalse);
    await tap(tester, 'Exact Amount');
    expect(find.text('₱0.00'), findsOneWidget);
    expect(find.text('₱45.00'), findsNWidgets(2));
    for (final key in ['1', '0', '0']) {
      await tap(tester, key);
    }
    expect(find.text('₱55.00').hitTestable(), findsOneWidget);
    final point = tester.getCenter(find.text('Confirm cash'));
    await tester.tapAt(point);
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    for (final label in ['Demo sale complete', '₱45.00', '₱100.00', '₱55.00']) {
      expect(find.text(label), findsOneWidget);
    }
    await tap(tester, 'New Sale');
    expect(enabled('Review & Pay'), isFalse);
    await basket(tester);
    expect(enabled('Confirm cash'), isFalse);
    for (final key in '45.501'.split('')) {
      await tap(tester, key);
    }
    expect(enabled('Confirm cash'), isFalse);
    expect(find.textContaining('2 decimals'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.text('₱0.50'), findsOneWidget);
    await tap(tester, 'Confirm cash');
    await tap(tester, 'Back to Dashboard');
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets(
    'language preserves payment, back clears cash, last removal leaves selection',
    (tester) async {
      await start(tester);
      await tap(tester, 'Coffee');
      await tap(tester, 'Review & Pay');
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Filipino');
      expect(find.text('Sukli'), findsOneWidget);
      expect(find.text('₱0.00'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, 'Suriin at bayaran');
      expect(find.text('₱0.00'), findsNothing);
      await tester.tap(find.byTooltip('Bawasan ang Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('0 piraso'), findsOneWidget);
    },
  );
  testWidgets('discard requires confirmation and a fresh app has no draft', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Coffee');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Keep selling');
    expect(find.text('1 item'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Discard');
    await tap(tester, 'New Sale');
    await tap(tester, 'Soap');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const SariPos());
    await tap(tester, 'New Sale');
    expect(find.text('0 items'), findsOneWidget);
  });
  testWidgets('large Filipino text and a long tender keep amounts available', (
    tester,
  ) async {
    await start(tester);
    await basket(tester);
    await tap(tester, 'Filipino');
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      await tester.ensureVisible(find.byKey(const ValueKey('cash-1')));
      await tap(tester, '1');
    }
    expect(find.text('₱1111111066.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'POS-003 bilingual dashboard and POS-004 product setup work offline',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      expect(find.text("Today's sales"), findsOneWidget);
      expect(find.text('0 sales'), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-products')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-utang')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-expenses')), findsOneWidget);

      await tap(tester, 'Filipino');
      expect(find.text('Benta ngayong araw'), findsOneWidget);
      expect(find.text('0 benta'), findsOneWidget);
      await tap(tester, 'English');
      expect(find.text("Today's sales"), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('shortcut-products')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('shortcut-products')));
      await tester.pumpAndSettle();
      await tap(tester, 'Add Product');

      await tester.enterText(
        find.byKey(const ValueKey('product-name')),
        'Sardines',
      );
      await tester.enterText(find.byKey(const ValueKey('product-price')), '25');
      final formScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-tracked')),
        200,
        scrollable: formScroll.first,
      );
      await tester.tap(find.byKey(const ValueKey('product-tracked')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-product')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Opening stock is required'),
        -200,
        scrollable: formScroll.first,
      );
      expect(find.textContaining('Opening stock is required'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-opening-stock')),
        200,
        scrollable: formScroll.first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-opening-stock')),
        '3',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-threshold')),
        200,
        scrollable: formScroll.first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-threshold')),
        '5',
      );
      await tester.tap(find.byKey(const ValueKey('save-product')));
      await tester.pumpAndSettle();

      expect(find.text('Sardines'), findsOneWidget);
      expect(find.textContaining('Low stock (< 5)'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('low-stock-alert')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('low-stock-alert')), findsOneWidget);
      expect(find.text('1 low-stock item'), findsOneWidget);

      await tap(tester, 'New Sale');
      await tap(tester, 'Sardines');
      await tap(tester, 'Review & Pay');
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');
      await tap(tester, 'Back to Dashboard');

      expect(find.text('1 sale'), findsOneWidget);
      expect(find.text('₱25.00'), findsWidgets);
      expect(find.text('+₱25.00'), findsOneWidget);
      expect(find.text('₱25.00 missing cost'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-005 finds the same item by favorite, category, name and offline scan',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();
      await store.addProduct(
        const NewProductInput(
          name: 'Sardines',
          price: 2500,
          tracked: true,
          openingStock: 10,
          category: 'Canned',
          favorite: true,
          imageKey: 'canned',
          barcode: '4800012345678',
        ),
      );

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      // 1. Opens on Favorites when favorites exist -> add 1 Sardines
      expect(find.text('Sardines'), findsOneWidget);
      expect(find.text('Coffee'), findsNothing);
      await tap(tester, 'Sardines');
      expect(find.text('1 item'), findsOneWidget);

      // 2. Find by Category -> add 1 Sardines
      await tester.ensureVisible(
        find.byKey(const ValueKey('filter-cat-Canned')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('filter-cat-Canned')));
      await tester.pumpAndSettle();
      await tap(tester, 'Sardines');
      expect(find.text('2 items'), findsOneWidget);

      // 3. Find by Name search -> add 1 Sardines
      await tester.enterText(
        find.byKey(const ValueKey('product-search')),
        'sard',
      );
      await tester.pumpAndSettle();
      await tap(tester, 'Sardines');
      expect(find.text('3 items'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-product-search')));
      await tester.pumpAndSettle();

      // 4. Find by Offline barcode scan -> add 1 Sardines
      await tester.tap(find.byKey(const ValueKey('scan-barcode')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('offline-barcode-input')),
        '4800012345678',
      );
      await tester.tap(find.byKey(const ValueKey('offline-barcode-submit')));
      await tester.pumpAndSettle();
      expect(find.text('4 items'), findsOneWidget);
      expect(find.text('₱100.00'), findsOneWidget);
    },
  );

  testWidgets('POS-005 denied camera access leaves name search usable', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 700);
    addTearDown(tester.view.reset);

    final store = FakeWorkspace();
    await tester.pumpWidget(
      SariPos(store: store, scanner: const _DeniedCameraScanner()),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');

    await tester.tap(find.byKey(const ValueKey('scan-barcode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('scanner-notice')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('product-search')), 'soa');
    await tester.pumpAndSettle();
    await tap(tester, 'Soap');
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('₱19.00'), findsWidgets);
  });

  testWidgets(
    'POS-006 quick sale accepts blank name and cost with no invented profit',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();

      // Blank price is rejected.
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('above ₱0.00'), findsOneWidget);

      // Price only (blank name and blank cost) is accepted.
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '200',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('₱200.00'), findsOneWidget);

      await tap(tester, 'Review & Pay');
      expect(find.text('Quick Sale'), findsOneWidget);
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');
      await tap(tester, 'Back to Dashboard');

      expect(find.text('1 sale'), findsOneWidget);
      expect(find.text('₱200.00 missing cost'), findsOneWidget);
      expect(find.text('+₱200.00'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-007 checkout edits quantities, removes last item, forbids denomination buttons, and tests both exits',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      bool reviewEnabled() =>
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Review & Pay'),
              )
              .onPressed !=
          null;

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      // Empty cart disables Review & Pay.
      expect(reviewEnabled(), isFalse);

      // Add a registered item and a Quick Sale item.
      await tap(tester, 'Coffee');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '20',
      );
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-name')),
        'Ice',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      expect(find.text('1× Ice (₱20.00)'), findsOneWidget);
      expect(reviewEnabled(), isTrue);

      await tap(tester, 'Review & Pay');
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('₱13.00 · ₱13.00'), findsOneWidget);
      expect(find.text('₱20.00 · ₱20.00'), findsOneWidget);

      // Increase Coffee to 2 -> subtotal updates, then remove all items down to empty.
      await tester.tap(find.byTooltip('Add one Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('₱13.00 · ₱26.00'), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove one Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove one Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove one Ice'));
      await tester.pumpAndSettle();

      // Removing the last item returns to Selection with disabled Review & Pay.
      expect(find.text('0 items'), findsOneWidget);
      expect(reviewEnabled(), isFalse);

      // Add 2 Coffees (₱26.00), verify no denomination buttons, test exact and excess cash.
      await tap(tester, 'Coffee');
      await tap(tester, 'Coffee');
      await tap(tester, 'Review & Pay');
      for (final denom in ['₱20', '₱50', '₱100', '₱500', '₱1000']) {
        expect(find.text(denom), findsNothing);
      }
      await tap(tester, 'Exact Amount');
      expect(find.text('₱0.00'), findsOneWidget);
      await tap(tester, 'Confirm cash');
      expect(find.text('2 × Coffee · ₱26.00'), findsOneWidget);

      // Completion action 1: New Sale clears cart & cash.
      await tap(tester, 'New Sale');
      expect(find.text('0 items'), findsOneWidget);
      expect(reviewEnabled(), isFalse);

      // Second sale with excess cash -> Completion action 2: Back to Dashboard.
      await tap(tester, 'Soap');
      await tap(tester, 'Review & Pay');
      for (final digit in ['5', '0']) {
        await tap(tester, digit);
      }
      expect(find.text('₱31.00'), findsOneWidget);
      await tap(tester, 'Confirm cash');
      expect(find.text('1 × Soap · ₱19.00'), findsOneWidget);
      await tap(tester, 'Back to Dashboard');

      expect(find.text('2 sales'), findsOneWidget);
      expect(find.text('₱45.00'), findsWidgets);
    },
  );

  testWidgets(
    'POS-008 records GCash without ref and Maya with ref, showing separate totals and no cash change',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      bool confirmEnabled(String label) =>
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, label))
              .onPressed !=
          null;

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // 1. ₱150 GCash sale without reference
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '150',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      await tap(tester, 'Review & Pay');

      await tester.tap(find.byKey(const ValueKey('method-gcash')));
      await tester.pumpAndSettle();
      expect(confirmEnabled('Confirm GCash'), isFalse);

      await tester.tap(find.byKey(const ValueKey('wallet-verified')));
      await tester.pumpAndSettle();
      expect(confirmEnabled('Confirm GCash'), isTrue);
      await tap(tester, 'Confirm GCash');
      expect(find.text('GCash'), findsOneWidget);
      expect(find.textContaining('Verified by owner'), findsOneWidget);

      // 2. ₱60 Maya sale with reference
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '60',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      await tap(tester, 'Review & Pay');

      await tester.tap(find.byKey(const ValueKey('method-maya')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('wallet-reference')),
        'MAYA-123',
      );
      await tester.tap(find.byKey(const ValueKey('wallet-verified')));
      await tester.pumpAndSettle();
      await tap(tester, 'Confirm Maya');
      expect(find.text('Maya'), findsOneWidget);
      expect(find.text('Reference: MAYA-123'), findsOneWidget);
      await tap(tester, 'Back to Dashboard');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('digital-receipts-card')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('GCash ₱150.00'), findsOneWidget);
      expect(find.text('Maya ₱60.00'), findsOneWidget);
      expect(find.text('Totals only · no wallet balance'), findsOneWidget);
      expect(find.text('+₱210.00'), findsNothing);
    },
  );
}

class _DeniedCameraScanner implements BarcodeScanner {
  const _DeniedCameraScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async =>
      (status: ScanStatus.permissionDenied, code: null);
}

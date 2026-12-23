import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/presentation/inventory_page.dart';
import 'package:sari_pos/features/catalog/presentation/products_page.dart';
import 'package:sari_pos/features/catalog/presentation/receive_stock_page.dart';
import 'package:sari_pos/features/catalog/presentation/stock_adjustment_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart';
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapPage(
  Widget child, {
  Key? appKey,
  bool filipino = false,
  bool dark = false,
}) => Language(
  filipino: filipino,
  toggle: () {},
  child: MaterialApp(
    key: appKey,
    theme: dark ? darkTheme : lightTheme,
    home: child,
  ),
);

void main() {
  test(
    'StoreProduct distinguishes low stock, out of stock, and missing cost',
    () {
      const lowWithCost = StoreProduct(
        id: '1',
        unitId: 'u1',
        name: 'Coffee',
        price: 1500,
        tracked: true,
        available: 2,
        lowStockThreshold: 5,
        inventoryValue: 2000,
        movingAverageCost: 1000,
      );
      const zeroWithThreshold = StoreProduct(
        id: '2',
        unitId: 'u2',
        name: 'Soap',
        price: 2000,
        tracked: true,
        available: 0,
        lowStockThreshold: 5,
        inventoryValue: 0,
      );
      const shortage = StoreProduct(
        id: '3',
        unitId: 'u3',
        name: 'Noodles',
        price: 1200,
        tracked: true,
        available: -2,
        lowStockThreshold: 5,
        inventoryValue: 0,
      );
      const missingCost = StoreProduct(
        id: '4',
        unitId: 'u4',
        name: 'Biscuit',
        price: 1000,
        tracked: true,
        available: 6,
        inventoryValue: null,
      );

      expect(lowWithCost.isLowStockOnly, isTrue);
      expect(lowWithCost.isOutOfStock, isFalse);
      expect(lowWithCost.hasMissingCost, isFalse);

      expect(zeroWithThreshold.isOutOfStock, isTrue);
      expect(zeroWithThreshold.isLowStockOnly, isFalse);
      expect(zeroWithThreshold.hasMissingCost, isFalse);

      expect(shortage.isOutOfStock, isTrue);
      expect(shortage.isLowStockOnly, isFalse);

      expect(missingCost.hasMissingCost, isTrue);
      expect(missingCost.isOutOfStock, isFalse);
    },
  );

  testWidgets(
    'Phase 4 ProductsPage: search, barcode filter, favorites, category chips, and pack pricing preview on 320x568',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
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
          category: 'Coffee',
          favorite: true,
          barcode: '4801111222233',
        ),
      );
      await store.addProductUnit(
        coffee.id,
        const NewPackUnitInput(label: 'box', piecesPerUnit: 24, price: 28800),
      );
      await store.addProduct(
        const NewProductInput(
          name: 'Bath Soap',
          price: 1900,
          tracked: false,
          category: 'Personal Care',
        ),
      );

      await tester.pumpWidget(_wrapPage(ProductsPage(store)));
      await tester.pumpAndSettle();

      expect(find.text('+1 pack'), findsOneWidget);

      // Filter by category chip.
      final coffeeChip = find.byKey(const ValueKey('products-category-Coffee'));
      await tester.ensureVisible(coffeeChip);
      await tester.tap(coffeeChip);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('product-card-Coffee 3in1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('product-card-Bath Soap')),
        findsNothing,
      );

      // Reset category and search by barcode.
      final allCatChip = find.byKey(const ValueKey('products-category-all'));
      await tester.ensureVisible(allCatChip);
      await tester.pumpAndSettle();
      await tester.tap(allCatChip);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('products-search')),
        '4801111222233',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('product-card-Coffee 3in1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('product-card-Bath Soap')),
        findsNothing,
      );

      // Clear search.
      await tester.tap(find.byKey(const ValueKey('products-search-clear')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('product-card-Bath Soap')),
        findsOneWidget,
      );

      // Open Coffee details and verify pack unit per-piece equivalent.
      await tester.tap(find.byKey(const ValueKey('product-card-Coffee 3in1')));
      await tester.pumpAndSettle();
      expect(find.textContaining('~₱12.00 / pc'), findsOneWidget);

      // Enter a new pack unit draft and verify live per-piece preview.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('pack-price')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byKey(const ValueKey('pack-pieces')), '10');
      await tester.enterText(find.byKey(const ValueKey('pack-price')), '125');
      await tester.pumpAndSettle();
      expect(find.textContaining('~₱12.50 / pc'), findsOneWidget);
    },
  );

  testWidgets(
    'Phase 4 InventoryPage: distinguishes low stock, zero stock, shortage, known value, and missing cost',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      await store.addProduct(
        const NewProductInput(
          name: 'Low Coffee',
          price: 1500,
          unitCost: 1000,
          tracked: true,
          openingStock: 2,
          lowStockThreshold: 5,
        ),
      );
      await store.addProduct(
        const NewProductInput(
          name: 'Zero Soap',
          price: 2000,
          tracked: true,
          openingStock: 0,
          lowStockThreshold: 5,
        ),
      );
      await store.addProduct(
        const NewProductInput(
          name: 'No Cost Candy',
          price: 500,
          tracked: true,
          openingStock: 8,
        ),
      );

      await tester.pumpWidget(_wrapPage(InventoryPage(store)));
      await tester.pumpAndSettle();

      // Summary labels known value (2 * ₱10 = ₱20.00) and surfaces missing cost banner.
      expect(find.text('Known value'), findsOneWidget);
      expect(find.text('₱20.00'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('inventory-missing-cost-banner')),
        findsOneWidget,
      );

      // Low stock vs Out of stock badges are distinct.
      expect(
        find.byKey(const ValueKey('inventory-badge-low-Low Coffee')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inventory-badge-out-Zero Soap')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inventory-badge-low-Zero Soap')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey('inventory-badge-missing-cost-No Cost Candy'),
        ),
        findsOneWidget,
      );

      // Filter by Out of stock only.
      final outOnlyChip = find.byKey(
        const ValueKey('inventory-filter-out-only'),
      );
      await tester.ensureVisible(outOnlyChip);
      await tester.tap(outOnlyChip);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('inventory-card-Zero Soap')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inventory-card-Low Coffee')),
        findsNothing,
      );

      // Filter by Missing cost via banner.
      await tester.tap(
        find.byKey(const ValueKey('inventory-missing-cost-banner')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('inventory-card-No Cost Candy')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inventory-card-Zero Soap')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Phase 4 ReceiveStockPage & StockAdjustmentPage: pack conversion preview, cost warning, and loss preview',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee',
          price: 1500,
          unitCost: 1000,
          tracked: true,
          openingStock: 4,
        ),
      );
      await store.addProductUnit(
        coffee.id,
        const NewPackUnitInput(label: 'box', piecesPerUnit: 24, price: 32000),
      );

      // 1. Receive Stock: pack conversion preview & cost warning (pushed from a host route).
      await tester.pumpWidget(
        _wrapPage(
          Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                key: const ValueKey('open-receive'),
                onPressed: () => Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) => ReceiveStockPage(store),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
          appKey: const ValueKey('receive-app'),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('open-receive')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('purchase-unit-box')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('purchase-qty')), '2');
      await tester.enterText(
        find.byKey(const ValueKey('purchase-cost')),
        '360',
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('purchase-line-preview')),
        findsOneWidget,
      );
      expect(find.textContaining('= 48 pcs'), findsOneWidget);
      expect(find.textContaining('~₱15.00/pc'), findsOneWidget);

      final addLineBtn = find.byKey(const ValueKey('add-purchase-line'));
      await tester.drag(find.byType(ListView).first, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(addLineBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-purchase')));
      await tester.pumpAndSettle();

      // Supplier cost increased from ₱10 to ₱15 -> warning dialog appears.
      expect(find.text('Supplier cost increased'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-cost-warning')));
      await tester.pumpAndSettle();

      final refreshed = (await store.listProducts()).first;
      expect(refreshed.available, 52);

      // 2. StockAdjustmentPage: requires reason and shows live loss preview.
      await tester.pumpWidget(
        _wrapPage(
          StockAdjustmentPage(store, refreshed),
          appKey: const ValueKey('adjust-app'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('save-adjustment')));
      await tester.pumpAndSettle();
      expect(find.text('Select a reason before saving.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('adj-reason-expired')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('adj-qty')), '2');
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('adj-preview')), findsOneWidget);
      expect(find.textContaining('New stock: 50 pcs'), findsOneWidget);
      expect(find.textContaining('Est. loss'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('save-adjustment')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Expired (-2 pcs)'), findsOneWidget);
    },
  );
}

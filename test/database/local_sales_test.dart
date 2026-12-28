import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/application/sale_store.dart';
import 'package:sari_pos/features/checkout/data/catalog.dart';
import 'package:sari_pos/features/checkout/domain/quick_sale.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/cloud/domain/backup_and_account.dart';
import 'package:sari_pos/features/cloud/domain/plan_entitlements.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/history/domain/phase3_extensions.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/reports/domain/report_export.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';
import 'package:sari_pos/infrastructure/database/database.dart' hide Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sqlite3/sqlite3.dart';

class InterruptedCreation extends StoreDatabase {
  InterruptedCreation(super.e);
  @override
  Future<void> seed() async {
    await super.seed();
    throw StateError('interrupted');
  }
}

class LostAcknowledgement extends LocalSales {
  LostAcknowledgement(super.db);
  final attempts = <String>[];
  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    attempts.add(id);
    final receipt = await super.save(id, sale);
    if (attempts.length == 1) throw StateError('interrupted after commit');
    return receipt;
  }
}

void main() {
  late Directory dir;
  late LocalSales store;
  StoreDatabase getDb() =>
      StoreDatabase(NativeDatabase(File('${dir.path}/test.sqlite')));
  final sale = Sale.empty()
      .adjust(catalog.first)
      .adjust(catalog.first)
      .adjust(catalog.last)
      .enter('100');
  final id = ids.v4();
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sari-test-');
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));
  });
  tearDown(() async {
    await store.close();
    await dir.delete(recursive: true);
  });

  test('failed first migration rolls back and retries cleanly', () async {
    final broken = InterruptedCreation(
      NativeDatabase(File('${dir.path}/test.sqlite')),
    );
    await expectLater(broken.catalogRows().get(), throwsStateError);
    await broken.close();
    expect((await store.db.catalogRows().get()).map((r) => r.available), [
      100,
      100,
    ]);
    expect(await store.latest(), isNull);
  });

  test(
    'future schema refuses writes and preserves the existing file',
    () async {
      await store.save(id, sale);
      await store.db.customStatement('PRAGMA user_version=12');
      await store.close();
      store = LocalSales(getDb());
      await expectLater(store.latest(), throwsStateError);
      final check = sqlite3.open(
        '${dir.path}/test.sqlite',
        mode: OpenMode.readOnly,
      );
      try {
        expect(check.userVersion, 12);
        expect(check.select('SELECT total FROM sales').single['total'], 4500);
      } finally {
        check.close();
      }
    },
  );

  test(
    'lost acknowledgement freezes edits and retries only the original ID',
    () async {
      final backend = LostAcknowledgement(store.db);
      final cart = Checkout(backend);
      cart.add(catalog.first);
      cart.exact();
      final first = cart.confirm();
      expect(await cart.confirm(), isFalse);
      await expectLater(first, throwsStateError);
      cart.reset();
      cart.add(catalog.last);
      expect(cart.value.total, 1300);
      expect(cart.value.completed, isFalse);
      expect(await cart.confirm(), isTrue);
      expect(backend.attempts.toSet().length, 1);
      expect((await store.db.select(store.db.sales).get()).length, 1);
      expect((await store.db.catalogRows().get()).first.available, 99);
    },
  );

  test(
    'concurrent replay, price changes and restart preserve a single receipt',
    () async {
      expect(await store.latest(), isNull);
      final results = await Future.wait([
        store.save(id, sale),
        store.save(id, sale),
      ]);
      expect(results.first, results.last);
      expect(results.first.change, 5500);
      await store.db.customStatement('UPDATE units SET price=2000');
      await store.close();
      store = LocalSales(getDb());
      expect(await store.latest(), results.first);
      expect(await store.save(id, sale), results.first);
      await expectLater(
        store.save(id, sale.exactAmount()),
        throwsA(SaleConflict.reusedId),
      );
      await expectLater(
        store.save(ids.v4(), sale),
        throwsA(SaleConflict.changedProduct),
      );
      final db = store.db;
      expect((await db.select(db.sales).getSingle()).total, 4500);
      expect(
        (await db.select(db.operations).get()).last.businessDate,
        '2026-12-16',
      );
      final payment = await db.select(db.payments).getSingle();
      expect(
        [payment.received, payment.applied, payment.changeGiven],
        [10000, 4500, 5500],
      );
      final lines = await db.select(db.saleLines).get();
      expect(lines.map((r) => [r.nameSnapshot, r.unitPrice, r.quantity]), [
        ['Coffee', 1300, 2],
        ['Soap', 1900, 1],
      ]);
      expect((await db.catalogRows().get()).map((r) => r.available), [98, 99]);
      final parts = await db.select(db.costParts).get();
      expect(parts.map((p) => p.costTotal), [null, null]);
      expect(parts.map((p) => p.revenue), [2600, 1900]);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    },
  );

  for (final table in [
    'operations',
    'sales',
    'sale_lines',
    'cost_parts',
    'stock_moves',
    'payments',
  ]) {
    test('failure after inserting $table leaves no partial writes', () async {
      final db = store.db;
      await db.customStatement(
        "CREATE TEMP TRIGGER fail AFTER INSERT ON $table BEGIN SELECT RAISE(ABORT,'simulated'); END",
      );
      await expectLater(store.save(id, sale), throwsA(isA<Exception>()));
      await store.close();
      store = LocalSales(getDb());
      expect(await store.latest(), isNull);
      for (final table in [
        'operations',
        'sales',
        'sale_lines',
        'cost_parts',
        'stock_moves',
        'payments',
      ]) {
        final row = await store.db
            .customSelect('SELECT count(*) AS n FROM $table')
            .getSingle();
        expect(
          row.read<int>('n'),
          table == 'operations'
              ? 1
              : table == 'stock_moves'
              ? 2
              : 0,
        );
      }
      expect((await store.save(id, sale)).total, 4500);
    });
  }
  test(
    'untracked products do not move stock, distinct IDs can repeat a cart',
    () async {
      await store.db.customStatement(
        "UPDATE products SET tracked=0 WHERE name='Soap'",
      );
      await store.save(id, sale);
      await store.save(ids.v4(), sale);
      expect((await store.db.catalogRows().get()).map((r) => r.available), [
        96,
        100,
      ]);
      expect((await store.db.select(store.db.sales).get()).length, 2);
    },
  );
  test('changed stock or short cash cannot silently commit', () async {
    await store.db.customStatement('UPDATE stock_moves SET pieces_delta=1');
    await expectLater(
      store.save(id, sale),
      throwsA(SaleConflict.insufficientStock),
    );
    await expectLater(store.save(id, sale.enter('40')), throwsArgumentError);
    expect(await store.latest(), isNull);
  });

  test('POS-004 product setup persists tracked/untracked products, alerts and daily summary', () async {
    final ice = await store.addProduct(
      const NewProductInput(name: 'Ice', price: 500, tracked: false),
    );
    expect(ice.tracked, isFalse);
    expect(ice.available, isNull);
    expect(ice.isLowStock, isFalse);

    final sardines = await store.addProduct(
      const NewProductInput(
        name: 'Sardines',
        price: 2500,
        tracked: true,
        openingStock: 4,
        category: 'Canned',
        favorite: true,
        imageKey: 'canned',
        lowStockThreshold: 5,
        barcode: '4800012345678',
      ),
    );
    expect(sardines.isLowStock, isTrue);

    await expectLater(
      store.addProduct(
        const NewProductInput(name: 'sardines', price: 2600, tracked: false),
      ),
      throwsA(ProductConflict.duplicateName),
    );
    await expectLater(
      store.addProduct(
        const NewProductInput(
          name: 'Tuna',
          price: 3000,
          tracked: false,
          barcode: '4800012345678',
        ),
      ),
      throwsA(ProductConflict.duplicateBarcode),
    );

    final productSale = Sale.empty()
        .adjust(sardines.toSaleProduct())
        .adjust(ice.toSaleProduct())
        .enter('50');
    await store.save(ids.v4(), productSale);

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final products = await store.listProducts();
    final savedSardines = products.firstWhere((p) => p.name == 'Sardines');
    final savedIce = products.firstWhere((p) => p.name == 'Ice');
    expect(savedSardines.available, 3);
    expect(savedSardines.isLowStock, isTrue);
    expect(savedSardines.category, 'Canned');
    expect(savedSardines.barcode, '4800012345678');
    expect(savedSardines.favorite, isTrue);
    expect(savedIce.tracked, isFalse);
    expect(savedIce.available, isNull);

    final summary = await store.dailySummary();
    expect(summary.businessDate, '2026-12-16');
    expect(summary.saleCount, 1);
    expect(summary.salesTotal, 3000);
    expect(summary.cashMovement, 3000);
    expect(summary.knownProfit, 0);
    expect(summary.unknownCostSales, 3000);
    expect(summary.lowStockCount, 1);
    expect(summary.lastReceipt?.total, 3000);
  });

  test('v1 database migrates cleanly to v2 without losing sales', () async {
    await store.close();
    final v1Path = '${dir.path}/v1.sqlite';
    final raw = sqlite3.open(v1Path);
    try {
      raw.execute('''
        CREATE TABLE stores (id TEXT PRIMARY KEY NOT NULL, singleton INTEGER NOT NULL UNIQUE CHECK(singleton = 1), time_zone TEXT NOT NULL);
        CREATE TABLE operations (id TEXT PRIMARY KEY NOT NULL, store_id TEXT NOT NULL REFERENCES stores(id), seq INTEGER NOT NULL UNIQUE, kind TEXT NOT NULL CHECK(kind IN ('opening','sale')), recorded_at INTEGER NOT NULL, business_date TEXT NOT NULL, request_digest TEXT NOT NULL);
        CREATE INDEX by_date ON operations(business_date,seq);
        CREATE TABLE products (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL CHECK(length(trim(name))>0), tracked INTEGER NOT NULL CHECK(tracked IN (0,1)));
        CREATE TABLE units (id TEXT PRIMARY KEY NOT NULL, product_id TEXT NOT NULL REFERENCES products(id), label TEXT NOT NULL, pieces_per_unit INTEGER NOT NULL CHECK(pieces_per_unit>0), price INTEGER NOT NULL CHECK(price>=0), UNIQUE(product_id,label), UNIQUE(id,product_id));
        CREATE UNIQUE INDEX base_piece ON units(product_id) WHERE pieces_per_unit=1;
        CREATE TABLE sales (id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id), total INTEGER NOT NULL CHECK(total>=0), UNIQUE(id,total));
        CREATE TABLE sale_lines (id TEXT PRIMARY KEY NOT NULL, sale_id TEXT NOT NULL REFERENCES sales(id), position INTEGER NOT NULL, unit_id TEXT NOT NULL, product_id TEXT NOT NULL, name_snapshot TEXT NOT NULL, unit_label TEXT NOT NULL, factor INTEGER NOT NULL CHECK(factor>0), quantity INTEGER NOT NULL CHECK(quantity>0), unit_price INTEGER NOT NULL CHECK(unit_price>=0), FOREIGN KEY(unit_id,product_id) REFERENCES units(id,product_id), UNIQUE(sale_id,position), UNIQUE(id,sale_id,product_id));
        CREATE INDEX sold_unit ON sale_lines(unit_id);
        CREATE TABLE cost_parts (id TEXT PRIMARY KEY NOT NULL, line_id TEXT NOT NULL REFERENCES sale_lines(id), part_no INTEGER NOT NULL, pieces INTEGER NOT NULL CHECK(pieces>0), revenue INTEGER NOT NULL CHECK(revenue>=0), cost_total INTEGER, status TEXT NOT NULL, CHECK((status='known' AND cost_total IS NOT NULL AND cost_total>=0) OR (status IN ('unknown','shortage') AND cost_total IS NULL)), UNIQUE(line_id,part_no));
        CREATE TABLE payments (id TEXT PRIMARY KEY NOT NULL, method TEXT NOT NULL CHECK(method='cash'), received INTEGER NOT NULL CHECK(received>=0), applied INTEGER NOT NULL CHECK(applied>=0), change_given INTEGER NOT NULL CHECK(change_given>=0 AND received=applied+change_given), FOREIGN KEY(id,applied) REFERENCES sales(id,total));
        CREATE TABLE stock_moves (id TEXT PRIMARY KEY NOT NULL, operation_id TEXT NOT NULL REFERENCES operations(id), product_id TEXT NOT NULL REFERENCES products(id), sale_line_id TEXT UNIQUE, pieces_delta INTEGER NOT NULL, value_delta INTEGER, CHECK((sale_line_id IS NULL AND pieces_delta>=0) OR (sale_line_id IS NOT NULL AND pieces_delta<0)), FOREIGN KEY(sale_line_id,operation_id,product_id) REFERENCES sale_lines(id,sale_id,product_id));
        CREATE INDEX stock_history ON stock_moves(product_id,operation_id);
        INSERT INTO stores VALUES ('s1', 1, 'Asia/Manila');
        INSERT INTO operations VALUES ('op1', 's1', 1, 'opening', 1000, '2026-12-16', 'fixture-v1');
        INSERT INTO products VALUES ('p1', 'Coffee', 1);
        INSERT INTO units VALUES ('u1', 'p1', 'piece', 1, 1300);
        INSERT INTO stock_moves VALUES ('m1', 'op1', 'p1', NULL, 100, NULL);
        PRAGMA user_version = 1;
      ''');
    } finally {
      raw.close();
    }

    final migrated = LocalSales(
      StoreDatabase(NativeDatabase(File(v1Path))),
      clock: () => DateTime.utc(2026, 12, 15, 16),
    );
    addTearDown(migrated.close);

    final products = await migrated.listProducts();
    expect(products.single.name, 'Coffee');
    expect(products.single.available, 100);
    await migrated.addProduct(
      const NewProductInput(
        name: 'Vinegar',
        price: 1200,
        tracked: false,
        category: 'Condiments',
        barcode: '4800099999999',
      ),
    );
    expect((await migrated.listProducts()).length, 2);
    final quickOnMigrated = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q-mig', price: 2000))
        .exactAmount();
    await migrated.save(ids.v4(), quickOnMigrated);
    expect((await migrated.dailySummary()).salesTotal, 2000);
  });

  test('POS-006 quick sale persists optional name/cost without inventing zero cost', () async {
    const knownQuick = QuickSaleLine(
      id: 'q-known',
      price: 25000,
      name: 'Bread',
      cost: 19500,
    );
    const unknownQuick = QuickSaleLine(id: 'q-unknown', price: 20000);
    final quickSale = Sale.empty()
        .adjustQuick(knownQuick)
        .adjustQuick(unknownQuick)
        .enter('500');

    final receipt = await store.save(id, quickSale);
    expect(receipt.total, 45000);
    expect(receipt.change, 5000);

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final db = store.db;
    final savedLines = await db.select(db.saleLines).get();
    expect(savedLines.length, 2);
    expect(
      savedLines.every((l) => l.unitId == null && l.productId == null),
      isTrue,
    );
    expect(savedLines.map((l) => l.nameSnapshot), ['Bread', 'Quick Sale']);

    final parts = await db.select(db.costParts).get();
    expect(parts.map((p) => (p.status, p.costTotal, p.revenue)), [
      ('known', 19500, 25000),
      ('unknown', null, 20000),
    ]);

    // Quick Sale must not touch stock_moves (only the 2 opening fixture rows exist).
    expect((await db.select(db.stockMoves).get()).length, 2);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);

    final summary = await store.dailySummary();
    expect(summary.salesTotal, 45000);
    expect(summary.knownProfit, 5500);
    expect(summary.unknownCostSales, 20000);
    expect(summary.cashMovement, 45000);
  });

  test('POS-008 GCash and Maya sales record separate totals with no drawer cash change', () async {
    final unverified = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q-unv', price: 15000))
        .selectMethod(PaymentMethod.gcash);
    await expectLater(store.save(ids.v4(), unverified), throwsArgumentError);

    final gcashSale = unverified.setWalletVerified(true);
    final mayaSale = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q-maya', price: 6000))
        .selectMethod(PaymentMethod.maya)
        .setReference('MAYA-9081')
        .setWalletVerified(true);

    await store.save(ids.v4(), gcashSale);
    await store.save(ids.v4(), mayaSale);

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final payments = await store.db.select(store.db.payments).get();
    expect(
      payments.map(
        (p) => (
          p.method,
          p.received,
          p.applied,
          p.changeGiven,
          p.reference,
          p.verifiedByOwner,
        ),
      ),
      [
        ('gcash', 15000, 15000, 0, null, 1),
        ('maya', 6000, 6000, 0, 'MAYA-9081', 1),
      ],
    );

    final summary = await store.dailySummary();
    expect(summary.saleCount, 2);
    expect(summary.salesTotal, 21000);
    expect(summary.gcashTotal, 15000);
    expect(summary.mayaTotal, 6000);
    expect(summary.cashMovement, 0);
  });

  test('POS-009 Tingi shared stock: receive 2 boxes of 24, sell 3 sachets + 1 box -> 21 left', () async {
    final sachet = await store.addProduct(
      const NewProductInput(
        name: 'Shampoo Sachet',
        price: 1000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final box = await store.addProductUnit(
      sachet.id,
      const NewPackUnitInput(
        label: 'box',
        piecesPerUnit: 24,
        price: 22000,
        barcode: '480000100024',
      ),
    );

    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: box.id, quantity: 2, costTotal: 38400),
        ],
        method: PaymentMethod.cash,
      ),
    );

    final afterReceive = (await store.listProducts()).firstWhere(
      (p) => p.id == sachet.id,
    );
    expect(afterReceive.available, 48);
    expect(afterReceive.allUnits.length, 2);

    // Sell 3 sachets @ ₱10 and 1 box @ ₱220 in a single sale (total ₱250).
    var mixedSale = Sale.empty();
    for (var i = 0; i < 3; i++) {
      mixedSale = mixedSale.adjust(afterReceive.toSaleProduct());
    }
    mixedSale = mixedSale
        .adjustUnit(afterReceive.toUnitSaleLine(box))
        .exactAmount();
    expect(mixedSale.total, 25000);
    await store.save(ids.v4(), mixedSale);

    final afterSale = (await store.listProducts()).firstWhere(
      (p) => p.id == sachet.id,
    );
    expect(afterSale.available, 21);

    final saleLines = await store.db.select(store.db.saleLines).get();
    expect(
      saleLines.map((l) => (l.unitLabel, l.factor, l.quantity, l.unitPrice)),
      [('piece', 1, 3, 1000), ('box', 24, 1, 22000)],
    );
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-009 multi-product purchase without supplier updates cash only when paid in cash', () async {
    final noodles = await store.addProduct(
      const NewProductInput(
        name: 'Noodles',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    final box = await store.addProductUnit(
      noodles.id,
      const NewPackUnitInput(label: 'box', piecesPerUnit: 24, price: 32000),
    );
    final barSoap = await store.addProduct(
      const NewProductInput(
        name: 'Bath Soap',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final soda = await store.addProduct(
      const NewProductInput(
        name: 'Soda',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final sodaCase = await store.addProductUnit(
      soda.id,
      const NewPackUnitInput(label: 'case', piecesPerUnit: 24, price: 42000),
    );

    final draft = PurchaseDraft(
      lines: [
        PurchaseLineInput(unitId: box.id, quantity: 2, costTotal: 48000),
        PurchaseLineInput(
          unitId: barSoap.unitId,
          quantity: 12,
          costTotal: 18000,
        ),
        PurchaseLineInput(unitId: sodaCase.id, quantity: 1, costTotal: 36000),
      ],
      method: PaymentMethod.cash,
    );
    final savedCash = await store.recordPurchase(draft);
    expect(savedCash.total, 102000);
    expect(savedCash.supplier, isNull);
    expect(savedCash.lineCount, 3);

    var summary = await store.dailySummary();
    expect(summary.salesTotal, 0);
    expect(summary.expensesTotal, 0);
    expect(summary.cashMovement, -102000);

    // Repeat with GCash and Maya: stock increases again, drawer cash stays -₱1,020.
    await store.recordPurchase(
      PurchaseDraft(lines: draft.lines, method: PaymentMethod.gcash),
    );
    await store.recordPurchase(
      PurchaseDraft(lines: draft.lines, method: PaymentMethod.maya),
    );

    summary = await store.dailySummary();
    expect(summary.salesTotal, 0);
    expect(summary.expensesTotal, 0);
    expect(summary.cashMovement, -102000);

    final products = await store.listProducts();
    expect(products.firstWhere((p) => p.id == noodles.id).available, 144);
    expect(products.firstWhere((p) => p.id == barSoap.id).available, 36);
    expect(products.firstWhere((p) => p.id == soda.id).available, 72);
  });

  test('POS-009 moving average, supplier cost increase warning, and price change audit', () async {
    final snack = await store.addProduct(
      const NewProductInput(
        name: 'Biscuit',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    // Receive 10 @ ₱10, sell 6 -> 4 remaining @ ₱10.
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(
            unitId: snack.unitId,
            quantity: 10,
            costTotal: 10000,
          ),
        ],
      ),
    );
    var firstSale = Sale.empty();
    for (var i = 0; i < 6; i++) {
      firstSale = firstSale.adjust(snack.toSaleProduct());
    }
    await store.save(ids.v4(), firstSale.exactAmount());

    // Preview receiving 6 @ ₱15 -> warning with prev ₱10, new ₱15, avg ₱13.
    final nextDraft = PurchaseDraft(
      lines: [
        PurchaseLineInput(unitId: snack.unitId, quantity: 6, costTotal: 9000),
      ],
    );
    final warnings = await store.previewPurchase(nextDraft);
    expect(warnings.length, 1);
    expect(warnings.single.previousCostPerPiece, 1000);
    expect(warnings.single.newCostPerPiece, 1500);
    expect(warnings.single.movingAverageAfter, 1300);
    expect(warnings.single.currentSellingPrice, 1500);

    // Commit with explicit selling price update to ₱18.
    await store.recordPurchase(nextDraft, priceUpdates: {snack.unitId: 1800});

    final updated = (await store.listProducts()).firstWhere(
      (p) => p.id == snack.id,
    );
    expect(updated.available, 10);
    expect(updated.inventoryValue, 13000);
    expect(updated.movingAverageCost, 1300);
    expect(updated.latestPieceCost, 1500);
    expect(updated.price, 1800);

    // Earlier sale line retains its original ₱15 selling price snapshot.
    final priorLine = (await store.db.select(store.db.saleLines).get()).single;
    expect(priorLine.unitPrice, 1500);

    final priceAudit = await store.db.select(store.db.priceChanges).get();
    expect(priceAudit.length, 1);
    expect(
      (priceAudit.single.oldPrice, priceAudit.single.newPrice),
      (1500, 1800),
    );
  });

  test(
    'POS-009 centavo conservation: 12 pcs for 10,000 centavos across restart',
    () async {
      final egg = await store.addProduct(
        const NewProductInput(
          name: 'Egg',
          price: 1000,
          tracked: true,
          openingStock: 0,
        ),
      );
      await store.recordPurchase(
        PurchaseDraft(
          lines: [
            PurchaseLineInput(
              unitId: egg.unitId,
              quantity: 12,
              costTotal: 10000,
            ),
          ],
        ),
      );

      var allocatedTotal = 0;
      Future<void> sellOne() async {
        final s = Sale.empty().adjust(egg.toSaleProduct()).exactAmount();
        await store.save(ids.v4(), s);
        final parts = await store.db.select(store.db.costParts).get();
        allocatedTotal = parts.fold<int>(
          0,
          (sum, p) => sum + (p.costTotal ?? 0),
        );
        final p = (await store.listProducts()).firstWhere(
          (x) => x.id == egg.id,
        );
        expect(allocatedTotal + (p.inventoryValue ?? 0), 10000);
      }

      // Sell 5 pieces, then close and reopen SQLite partway through.
      for (var i = 0; i < 5; i++) {
        await sellOne();
      }
      await store.close();
      store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

      // Sell remaining 7 pieces to reach zero stock.
      for (var i = 0; i < 7; i++) {
        await sellOne();
      }

      final finalProduct = (await store.listProducts()).firstWhere(
        (x) => x.id == egg.id,
      );
      expect(finalProduct.available, 0);
      expect(finalProduct.inventoryValue, 0);
      expect(allocatedTotal, 10000);
    },
  );

  test('POS-010 partial shortage: 2 @ ₱10 on hand, override sell 5 @ ₱15 -> -3 stock, ₱75 sales, ₱10 profit, ₱45 missing cost; restock keeps warning', () async {
    final item = await store.addProduct(
      const NewProductInput(
        name: 'Sardines',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: item.unitId, quantity: 2, costTotal: 2000),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    var draft = Sale.empty();
    for (var i = 0; i < 5; i++) {
      draft = draft.adjust(item.toSaleProduct());
    }
    draft = draft.exactAmount();

    final shortages = await store.checkShortages(draft);
    expect(shortages.length, 1);
    expect((shortages.single.available, shortages.single.requested), (2, 5));
    await expectLater(
      store.save(ids.v4(), draft),
      throwsA(SaleConflict.insufficientStock),
    );
    expect(
      (await store.listProducts()).firstWhere((p) => p.id == item.id).available,
      2,
    );

    await store.save(ids.v4(), draft.withShortageOverride(true));

    final afterSale = (await store.listProducts()).firstWhere(
      (p) => p.id == item.id,
    );
    expect(afterSale.available, -3);

    var summary = await store.dailySummary();
    expect(summary.salesTotal, 7500);
    expect(summary.knownProfit, 1000);
    expect(summary.unknownCostSales, 4500);

    // Restock at ₱12 later: historical missing-cost warning must remain.
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(
            unitId: item.unitId,
            quantity: 10,
            costTotal: 12000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    summary = await store.dailySummary();
    expect(summary.salesTotal, 7500);
    expect(summary.knownProfit, 1000);
    expect(summary.unknownCostSales, 4500);

    final parts = await store.db.select(store.db.costParts).get();
    expect(parts.map((p) => (p.pieces, p.revenue, p.costTotal, p.status)), [
      (2, 3000, 2000, 'known'),
      (3, 4500, null, 'shortage'),
    ]);
  });

  test('POS-010 categorized losses (3 expired @ ₱25, 2 broken @ ₱15, 5 missing @ ₱10) reduce value & operating profit by ₱155 with no cash/sales change', () async {
    final milk = await store.addProduct(
      const NewProductInput(
        name: 'Milk',
        price: 3000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final bottle = await store.addProduct(
      const NewProductInput(
        name: 'Juice',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final candy = await store.addProduct(
      const NewProductInput(
        name: 'Candy',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    final untracked = await store.addProduct(
      const NewProductInput(name: 'Ice', price: 500, tracked: false),
    );

    final iceSale = Sale.empty()
        .adjust(untracked.toSaleProduct())
        .exactAmount();
    expect(await store.checkShortages(iceSale), isEmpty);

    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: milk.unitId, quantity: 5, costTotal: 12500),
          PurchaseLineInput(
            unitId: bottle.unitId,
            quantity: 4,
            costTotal: 6000,
          ),
          PurchaseLineInput(
            unitId: candy.unitId,
            quantity: 10,
            costTotal: 10000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: milk.id,
        reason: StockAdjustmentReason.expired,
        piecesDelta: -3,
        notes: 'Past best-before',
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: bottle.id,
        reason: StockAdjustmentReason.damaged,
        piecesDelta: -2,
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: candy.id,
        reason: StockAdjustmentReason.missing,
        piecesDelta: -5,
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: candy.id,
        reason: StockAdjustmentReason.countCorrection,
        piecesDelta: 1,
        notes: 'Found under counter',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final products = await store.listProducts();
    expect(products.firstWhere((p) => p.id == milk.id).available, 2);
    expect(products.firstWhere((p) => p.id == milk.id).inventoryValue, 5000);
    expect(products.firstWhere((p) => p.id == bottle.id).available, 2);
    expect(products.firstWhere((p) => p.id == bottle.id).inventoryValue, 3000);
    expect(products.firstWhere((p) => p.id == candy.id).available, 6);

    final summary = await store.dailySummary();
    expect(summary.salesTotal, 0);
    expect(summary.cashMovement, 0);
    expect(summary.inventoryLosses, 15500);
    expect(summary.operatingProfit, -15500);

    final history = await store.listStockAdjustments();
    expect(history.length, 4);
    expect(history.map((h) => h.reason), [
      StockAdjustmentReason.countCorrection,
      StockAdjustmentReason.missing,
      StockAdjustmentReason.damaged,
      StockAdjustmentReason.expired,
    ]);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-010 partial shortage: 2 @ ₱10 on hand, override sell 5 @ ₱15 -> -3 stock, ₱75 sales, ₱10 profit, ₱45 missing cost; restock keeps warning', () async {
    final item = await store.addProduct(
      const NewProductInput(
        name: 'Sardines',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: item.unitId, quantity: 2, costTotal: 2000),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    var draft = Sale.empty();
    for (var i = 0; i < 5; i++) {
      draft = draft.adjust(item.toSaleProduct());
    }
    draft = draft.exactAmount();

    final shortages = await store.checkShortages(draft);
    expect(shortages.length, 1);
    expect((shortages.single.available, shortages.single.requested), (2, 5));
    await expectLater(
      store.save(ids.v4(), draft),
      throwsA(SaleConflict.insufficientStock),
    );
    expect(
      (await store.listProducts()).firstWhere((p) => p.id == item.id).available,
      2,
    );

    await store.save(ids.v4(), draft.withShortageOverride(true));

    final afterSale = (await store.listProducts()).firstWhere(
      (p) => p.id == item.id,
    );
    expect(afterSale.available, -3);

    var summary = await store.dailySummary();
    expect(summary.salesTotal, 7500);
    expect(summary.knownProfit, 1000);
    expect(summary.unknownCostSales, 4500);

    // Restock at ₱12 later: historical missing-cost warning must remain.
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(
            unitId: item.unitId,
            quantity: 10,
            costTotal: 12000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    summary = await store.dailySummary();
    expect(summary.salesTotal, 7500);
    expect(summary.knownProfit, 1000);
    expect(summary.unknownCostSales, 4500);

    final parts = await store.db.select(store.db.costParts).get();
    expect(parts.map((p) => (p.pieces, p.revenue, p.costTotal, p.status)), [
      (2, 3000, 2000, 'known'),
      (3, 4500, null, 'shortage'),
    ]);
  });

  test('POS-010 categorized losses (3 expired @ ₱25, 2 broken @ ₱15, 5 missing @ ₱10) reduce value & operating profit by ₱155 with no cash/sales change', () async {
    final milk = await store.addProduct(
      const NewProductInput(
        name: 'Milk',
        price: 3000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final bottle = await store.addProduct(
      const NewProductInput(
        name: 'Juice',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    final candy = await store.addProduct(
      const NewProductInput(
        name: 'Candy',
        price: 1500,
        tracked: true,
        openingStock: 0,
      ),
    );
    final untracked = await store.addProduct(
      const NewProductInput(name: 'Ice', price: 500, tracked: false),
    );

    final iceSale = Sale.empty()
        .adjust(untracked.toSaleProduct())
        .exactAmount();
    expect(await store.checkShortages(iceSale), isEmpty);

    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: milk.unitId, quantity: 5, costTotal: 12500),
          PurchaseLineInput(
            unitId: bottle.unitId,
            quantity: 4,
            costTotal: 6000,
          ),
          PurchaseLineInput(
            unitId: candy.unitId,
            quantity: 10,
            costTotal: 10000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: milk.id,
        reason: StockAdjustmentReason.expired,
        piecesDelta: -3,
        notes: 'Past best-before',
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: bottle.id,
        reason: StockAdjustmentReason.damaged,
        piecesDelta: -2,
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: candy.id,
        reason: StockAdjustmentReason.missing,
        piecesDelta: -5,
      ),
    );
    await store.recordStockAdjustment(
      StockAdjustmentInput(
        productId: candy.id,
        reason: StockAdjustmentReason.countCorrection,
        piecesDelta: 1,
        notes: 'Found under counter',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final products = await store.listProducts();
    expect(products.firstWhere((p) => p.id == milk.id).available, 2);
    expect(products.firstWhere((p) => p.id == milk.id).inventoryValue, 5000);
    expect(products.firstWhere((p) => p.id == bottle.id).available, 2);
    expect(products.firstWhere((p) => p.id == bottle.id).inventoryValue, 3000);
    expect(products.firstWhere((p) => p.id == candy.id).available, 6);

    final summary = await store.dailySummary();
    expect(summary.salesTotal, 0);
    expect(summary.cashMovement, 0);
    expect(summary.inventoryLosses, 15500);
    expect(summary.operatingProfit, -15500);

    final history = await store.listStockAdjustments();
    expect(history.length, 4);
    expect(history.map((h) => h.reason), [
      StockAdjustmentReason.countCorrection,
      StockAdjustmentReason.missing,
      StockAdjustmentReason.damaged,
      StockAdjustmentReason.expired,
    ]);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-011 notebook opening balance, tracked merchandise on credit, and balance correction', () async {
    final customer = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Nena'),
    );
    expect(customer.mobile, isNull);
    expect(customer.creditLimit, isNull);
    await expectLater(
      store.addCustomer(const NewCustomerInput(nickname: 'ate nena')),
      throwsA(CustomerConflict.duplicateNickname),
    );

    final item = await store.addProduct(
      const NewProductInput(
        name: 'Cooking Oil',
        price: 10000,
        tracked: true,
        openingStock: 5,
      ),
    );

    // 1. ₱1,250 notebook opening balance: unchanged sales, profit, cash, stock.
    await store.recordOpeningBalance(
      OpeningBalanceInput(
        customerId: customer.id,
        amount: 125000,
        notes: 'Old notebook',
      ),
    );
    var summary = await store.dailySummary();
    expect(summary.outstandingUtang, 125000);
    expect(summary.salesTotal, 0);
    expect(summary.knownProfit, 0);
    expect(summary.cashMovement, 0);
    expect(
      (await store.listProducts()).firstWhere((p) => p.id == item.id).available,
      5,
    );

    // 2. Record 1 ₱100 tracked item on credit -> ₱1,350 owed, ₱100 sales, 4 left.
    final creditSale = Sale.empty()
        .adjust(item.toSaleProduct())
        .selectMethod(PaymentMethod.utang)
        .selectCustomer(id: customer.id, nickname: customer.nickname);
    final receipt = await store.save(ids.v4(), creditSale);
    expect((receipt.total, receipt.received, receipt.change), (10000, 0, 0));

    summary = await store.dailySummary();
    expect(summary.outstandingUtang, 135000);
    expect(summary.salesTotal, 10000);
    expect(summary.cashMovement, 0);
    expect(
      (await store.listProducts()).firstWhere((p) => p.id == item.id).available,
      4,
    );

    // 3. Correct ₱50 notebook overstatement -> ₱1,300 owed, unchanged sales.
    await store.recordDebtCorrection(
      DebtCorrectionInput(
        customerId: customer.id,
        amountDelta: -5000,
        reason: DebtCorrectionReason.notebookOverstatement,
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final reloaded = (await store.listCustomers()).single;
    expect(reloaded.balance, 130000);
    summary = await store.dailySummary();
    expect(summary.outstandingUtang, 130000);
    expect(summary.salesTotal, 10000);

    final activity = await store.listCustomerActivity(customer.id);
    expect(activity.map((a) => (a.kind, a.amountDelta)), [
      ('balance_correction', -5000),
      ('sale', 10000),
      ('opening_balance', 125000),
    ]);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-011 credit limit: exact match does not warn, excess blocks until override', () async {
    final exactCustomer = await store.addCustomer(
      const NewCustomerInput(
        nickname: 'Mang Jose',
        mobile: '09171234567',
        address: 'Purok 2',
        notes: 'Weekly',
        creditLimit: 15000,
      ),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: exactCustomer.id, amount: 12000),
    );
    final sale30 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q30', price: 3000))
        .selectMethod(PaymentMethod.utang)
        .selectCustomer(id: exactCustomer.id, nickname: exactCustomer.nickname);
    expect((await store.checkCreditLimit(sale30))!.exceedsLimit, isFalse);
    await store.save(ids.v4(), sale30);
    expect(
      (await store.listCustomers())
          .firstWhere((c) => c.id == exactCustomer.id)
          .balance,
      15000,
    );

    // Separate customer at ₱120 with ₱150 limit: adding ₱50 warns by ₱20.
    final overCustomer = await store.addCustomer(
      const NewCustomerInput(nickname: 'Aling Rosa', creditLimit: 15000),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: overCustomer.id, amount: 12000),
    );
    final sale50 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q50', price: 5000))
        .selectMethod(PaymentMethod.utang)
        .selectCustomer(id: overCustomer.id, nickname: overCustomer.nickname);
    final check = (await store.checkCreditLimit(sale50))!;
    expect(check.exceedsLimit, isTrue);
    expect(check.exceededBy, 2000);

    // Without override: blocked, balance stays ₱120.
    await expectLater(
      store.save(ids.v4(), sale50),
      throwsA(SaleConflict.creditLimitExceeded),
    );
    expect(
      (await store.listCustomers())
          .firstWhere((c) => c.id == overCustomer.id)
          .balance,
      12000,
    );

    // With override: reaches ₱170 and records limit_override = 1.
    await store.save(ids.v4(), sale50.withLimitOverride(true));
    expect(
      (await store.listCustomers())
          .firstWhere((c) => c.id == overCustomer.id)
          .balance,
      17000,
    );
    final activity = await store.listCustomerActivity(overCustomer.id);
    expect(activity.first.limitOverride, isTrue);
  });

  test('POS-012 ₱200 full utang + ₱150 (₱50 paid) + ₱180 repayment -> ₱120 owed and no extra sale', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Tess'),
    );

    final sale1 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q200', price: 20000))
        .selectMethod(PaymentMethod.utang)
        .selectCustomer(id: suki.id, nickname: suki.nickname);
    await store.save(ids.v4(), sale1);

    final sale2 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q150', price: 15000))
        .enter('50')
        .setSplitToUtang(true)
        .selectCustomer(id: suki.id, nickname: suki.nickname);
    final r2 = await store.save(ids.v4(), sale2);
    expect((r2.total, r2.received, r2.change), (15000, 5000, 0));
    expect((await store.listCustomers()).single.balance, 30000);

    final rep = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 18000),
    );
    expect(
      (rep.applied, rep.changeGiven, rep.remainingBalance),
      (18000, 0, 12000),
    );

    final summary = await store.dailySummary();
    expect(summary.salesTotal, 35000);
    expect(summary.outstandingUtang, 12000);
    expect(summary.cashMovement, 23000);

    final history = await store.listCustomerActivity(suki.id);
    expect(history.map((h) => (h.kind, h.amountDelta)), [
      ('repayment', -18000),
      ('sale', 10000),
      ('sale', 20000),
    ]);
  });

  test('POS-012 Maya + Utang split (₱300 Maya + ₱50 utang on ₱350 sale) and cash overpayment change', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Kuya Jun'),
    );
    final splitMaya = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q350', price: 35000))
        .selectMethod(PaymentMethod.maya)
        .setSplitToUtang(true)
        .enter('300')
        .selectCustomer(id: suki.id, nickname: suki.nickname)
        .setReference('MAYA-300')
        .setWalletVerified(true);
    await store.save(ids.v4(), splitMaya);

    var summary = await store.dailySummary();
    expect(summary.salesTotal, 35000);
    expect(summary.mayaTotal, 30000);
    expect(summary.cashMovement, 0);
    expect(summary.outstandingUtang, 5000);

    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 13000),
    );
    final paid = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 20000),
    );
    expect(
      (paid.applied, paid.changeGiven, paid.remainingBalance),
      (18000, 2000, 0),
    );
    summary = await store.dailySummary();
    expect(summary.outstandingUtang, 0);
    expect(summary.cashMovement, 18000);
    expect(summary.salesTotal, 35000);
  });

  test('POS-012 repayment reversal: ₱1,500 owed -> ₱1,000 cash -> reverse -> ₱100 cash => ₱1,400 owed, ₱100 net cash, reject second reversal', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Aling Mila'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 150000),
    );

    final wrongRepay = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 100000),
    );
    await store.reverseRepayment(
      RepaymentReversalInput(
        repaymentOperationId: wrongRepay.operationId,
        reason: RepaymentReversalReason.wrongAmount,
        notes: 'Extra zero typed',
      ),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 10000),
    );

    await expectLater(
      store.reverseRepayment(
        RepaymentReversalInput(
          repaymentOperationId: wrongRepay.operationId,
          reason: RepaymentReversalReason.duplicateEntry,
        ),
      ),
      throwsA(RepaymentConflict.alreadyReversed),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    expect((await store.listCustomers()).single.balance, 140000);
    final summary = await store.dailySummary();
    expect(summary.cashMovement, 10000);
    expect(summary.outstandingUtang, 140000);
    expect(summary.salesTotal, 0);

    final activity = await store.listCustomerActivity(suki.id);
    expect(activity.map((a) => (a.kind, a.amountDelta)), [
      ('repayment', -10000),
      ('repayment_reversal', 100000),
      ('repayment', -100000),
      ('opening_balance', 150000),
    ]);
    expect(activity[2].isReversed, isTrue);
    expect(activity[2].isReversibleRepayment, isFalse);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-012 ₱200 full utang + ₱150 (₱50 paid) + ₱180 repayment -> ₱120 owed and no extra sale', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Tess'),
    );

    final sale1 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q200', price: 20000))
        .selectMethod(PaymentMethod.utang)
        .selectCustomer(id: suki.id, nickname: suki.nickname);
    await store.save(ids.v4(), sale1);

    final sale2 = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q150', price: 15000))
        .enter('50')
        .setSplitToUtang(true)
        .selectCustomer(id: suki.id, nickname: suki.nickname);
    final r2 = await store.save(ids.v4(), sale2);
    expect((r2.total, r2.received, r2.change), (15000, 5000, 0));
    expect((await store.listCustomers()).single.balance, 30000);

    final rep = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 18000),
    );
    expect(
      (rep.applied, rep.changeGiven, rep.remainingBalance),
      (18000, 0, 12000),
    );

    final summary = await store.dailySummary();
    expect(summary.salesTotal, 35000);
    expect(summary.outstandingUtang, 12000);
    expect(summary.cashMovement, 23000);

    final history = await store.listCustomerActivity(suki.id);
    expect(history.map((h) => (h.kind, h.amountDelta)), [
      ('repayment', -18000),
      ('sale', 10000),
      ('sale', 20000),
    ]);
  });

  test('POS-012 Maya + Utang split (₱300 Maya + ₱50 utang on ₱350 sale) and cash overpayment change', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Kuya Jun'),
    );
    final splitMaya = Sale.empty()
        .adjustQuick(const QuickSaleLine(id: 'q350', price: 35000))
        .selectMethod(PaymentMethod.maya)
        .setSplitToUtang(true)
        .enter('300')
        .selectCustomer(id: suki.id, nickname: suki.nickname)
        .setReference('MAYA-300')
        .setWalletVerified(true);
    await store.save(ids.v4(), splitMaya);

    var summary = await store.dailySummary();
    expect(summary.salesTotal, 35000);
    expect(summary.mayaTotal, 30000);
    expect(summary.cashMovement, 0);
    expect(summary.outstandingUtang, 5000);

    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 13000),
    );
    final paid = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 20000),
    );
    expect(
      (paid.applied, paid.changeGiven, paid.remainingBalance),
      (18000, 2000, 0),
    );
    summary = await store.dailySummary();
    expect(summary.outstandingUtang, 0);
    expect(summary.cashMovement, 18000);
    expect(summary.salesTotal, 35000);
  });

  test('POS-012 repayment reversal: ₱1,500 owed -> ₱1,000 cash -> reverse -> ₱100 cash => ₱1,400 owed, ₱100 net cash, reject second reversal', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Aling Mila'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 150000),
    );

    final wrongRepay = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 100000),
    );
    await store.reverseRepayment(
      RepaymentReversalInput(
        repaymentOperationId: wrongRepay.operationId,
        reason: RepaymentReversalReason.wrongAmount,
        notes: 'Extra zero typed',
      ),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 10000),
    );

    await expectLater(
      store.reverseRepayment(
        RepaymentReversalInput(
          repaymentOperationId: wrongRepay.operationId,
          reason: RepaymentReversalReason.duplicateEntry,
        ),
      ),
      throwsA(RepaymentConflict.alreadyReversed),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    expect((await store.listCustomers()).single.balance, 140000);
    final summary = await store.dailySummary();
    expect(summary.cashMovement, 10000);
    expect(summary.outstandingUtang, 140000);
    expect(summary.salesTotal, 0);

    final activity = await store.listCustomerActivity(suki.id);
    expect(activity.map((a) => (a.kind, a.amountDelta)), [
      ('repayment', -10000),
      ('repayment_reversal', 100000),
      ('repayment', -100000),
      ('opening_balance', 150000),
    ]);
    expect(activity[2].isReversed, isTrue);
    expect(activity[2].isReversibleRepayment, isFalse);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-013 expenses: ₱30 cash + ₱40 GCash -> ₱70 expenses, only ₱30 deducted from drawer', () async {
    await store.recordExpense(
      const ExpenseInput(category: 'Ice / Gas', method: 'cash', amount: 3000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'gcash', amount: 4000),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final summary = await store.dailySummary();
    expect(summary.expensesTotal, 7000);
    expect(summary.cashMovement, -3000);
    expect(summary.hasOpeningCash, isFalse);
    expect(summary.operatingProfit, -7000);

    final history = await store.listExpenses();
    expect(history.length, 2);
    expect(history.map((e) => (e.category, e.method, e.amount)), [
      ('Utilities', 'gcash', 4000),
      ('Ice / Gas', 'cash', 3000),
    ]);
  });

  test('POS-014 drawer reconciliation: ₱500 opening, ₱1,200 cash + ₱500 GCash + ₱300 utang, ₱100 collection, ₱150 expense -> ₱2,000 sales, ₱550 gross, ₱400 operating, ₱1,650 expected cash', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Suki One'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 10000),
    );

    await store.setOpeningCash(50000);

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 's1', price: 120000, cost: 87000),
          )
          .exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 's2', price: 50000, cost: 36000))
          .selectMethod(PaymentMethod.gcash)
          .setWalletVerified(true),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 's3', price: 30000, cost: 22000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );

    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 10000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Supplies', method: 'cash', amount: 15000),
    );

    var summary = await store.dailySummary();
    expect(summary.saleCount, 3);
    expect(summary.salesTotal, 200000);
    expect(summary.knownProfit, 55000);
    expect(summary.expensesTotal, 15000);
    expect(summary.operatingProfit, 40000);
    expect(summary.hasOpeningCash, isTrue);
    expect(summary.openingCash, 50000);
    expect(summary.expectedCash, 165000);

    await store.setClosingCash(164000);
    summary = await store.dailySummary();
    expect(summary.closingCash, 164000);
    expect(summary.closingVariance, -1000);
  });

  test('POS-014 skipped opening cash vs explicit zero opening cash and skipped closing', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Suki Two'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 30000),
    );

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'q1500', price: 150000))
          .exactAmount(),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 30000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Transport', method: 'cash', amount: 20000),
    );

    var summary = await store.dailySummary();
    expect(summary.hasOpeningCash, isFalse);
    expect(summary.cashMovement, 160000);
    expect(summary.expectedCash, isNull);

    await store.setOpeningCash(0);
    summary = await store.dailySummary();
    expect(summary.hasOpeningCash, isTrue);
    expect(summary.openingCash, 0);
    expect(summary.expectedCash, 160000);

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'q10', price: 1000))
          .exactAmount(),
    );
    summary = await store.dailySummary();
    expect(summary.expectedCash, 161000);
    expect(summary.closingCash, isNull);
  });

  test('POS-015 owner movements: +₱500 capital, -₱100 withdrawal -> +₱400 cash; personal consumption of ₱15 item -> -1 stock, ₱15 withdrawal in kind, unchanged sales & profit', () async {
    final tuna = await store.addProduct(
      const NewProductInput(
        name: 'Canned Tuna',
        price: 2500,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: tuna.unitId, quantity: 4, costTotal: 6000),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    await store.recordOwnerCashMove(
      const OwnerCashMoveInput(kind: OwnerMoveKind.capitalIn, amount: 50000),
    );
    await store.recordOwnerCashMove(
      const OwnerCashMoveInput(
        kind: OwnerMoveKind.cashWithdrawal,
        amount: 10000,
      ),
    );
    await store.recordPersonalConsumption(
      PersonalConsumptionInput(
        productId: tuna.id,
        pieces: 1,
        notes: 'Family dinner',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final updated = (await store.listProducts()).firstWhere(
      (p) => p.id == tuna.id,
    );
    expect(updated.available, 3);
    expect(updated.inventoryValue, 4500);

    final summary = await store.dailySummary();
    expect(summary.cashMovement, 40000);
    expect(summary.ownerCapitalIn, 50000);
    expect(summary.ownerCashWithdrawals, 10000);
    expect(summary.withdrawalInKind, 1500);
    expect(summary.salesTotal, 0);
    expect(summary.knownProfit, 0);
    expect(summary.operatingProfit, 0);
    expect(summary.inventoryLosses, 0);

    final moves = await store.listOwnerMoves();
    expect(moves.length, 3);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-013 expenses: ₱30 cash + ₱40 GCash -> ₱70 expenses, only ₱30 deducted from drawer', () async {
    await store.recordExpense(
      const ExpenseInput(category: 'Ice / Gas', method: 'cash', amount: 3000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'gcash', amount: 4000),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final summary = await store.dailySummary();
    expect(summary.expensesTotal, 7000);
    expect(summary.cashMovement, -3000);
    expect(summary.hasOpeningCash, isFalse);
    expect(summary.operatingProfit, -7000);

    final history = await store.listExpenses();
    expect(history.length, 2);
    expect(history.map((e) => (e.category, e.method, e.amount)), [
      ('Utilities', 'gcash', 4000),
      ('Ice / Gas', 'cash', 3000),
    ]);
  });

  test('POS-014 drawer reconciliation: ₱500 opening, ₱1,200 cash + ₱500 GCash + ₱300 utang, ₱100 collection, ₱150 expense -> ₱2,000 sales, ₱550 gross, ₱400 operating, ₱1,650 expected cash', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Suki One'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 10000),
    );

    await store.setOpeningCash(50000);

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 's1', price: 120000, cost: 87000),
          )
          .exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 's2', price: 50000, cost: 36000))
          .selectMethod(PaymentMethod.gcash)
          .setWalletVerified(true),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 's3', price: 30000, cost: 22000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );

    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 10000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Supplies', method: 'cash', amount: 15000),
    );

    var summary = await store.dailySummary();
    expect(summary.saleCount, 3);
    expect(summary.salesTotal, 200000);
    expect(summary.knownProfit, 55000);
    expect(summary.expensesTotal, 15000);
    expect(summary.operatingProfit, 40000);
    expect(summary.hasOpeningCash, isTrue);
    expect(summary.openingCash, 50000);
    expect(summary.expectedCash, 165000);

    await store.setClosingCash(164000);
    summary = await store.dailySummary();
    expect(summary.closingCash, 164000);
    expect(summary.closingVariance, -1000);
  });

  test('POS-014 skipped opening cash vs explicit zero opening cash and skipped closing', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Suki Two'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 30000),
    );

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'q1500', price: 150000))
          .exactAmount(),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 30000),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Transport', method: 'cash', amount: 20000),
    );

    var summary = await store.dailySummary();
    expect(summary.hasOpeningCash, isFalse);
    expect(summary.cashMovement, 160000);
    expect(summary.expectedCash, isNull);

    await store.setOpeningCash(0);
    summary = await store.dailySummary();
    expect(summary.hasOpeningCash, isTrue);
    expect(summary.openingCash, 0);
    expect(summary.expectedCash, 160000);

    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'q10', price: 1000))
          .exactAmount(),
    );
    summary = await store.dailySummary();
    expect(summary.expectedCash, 161000);
    expect(summary.closingCash, isNull);
  });

  test('POS-015 owner movements: +₱500 capital, -₱100 withdrawal -> +₱400 cash; personal consumption of ₱15 item -> -1 stock, ₱15 withdrawal in kind, unchanged sales & profit', () async {
    final tuna = await store.addProduct(
      const NewProductInput(
        name: 'Canned Tuna',
        price: 2500,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(unitId: tuna.unitId, quantity: 4, costTotal: 6000),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    await store.recordOwnerCashMove(
      const OwnerCashMoveInput(kind: OwnerMoveKind.capitalIn, amount: 50000),
    );
    await store.recordOwnerCashMove(
      const OwnerCashMoveInput(
        kind: OwnerMoveKind.cashWithdrawal,
        amount: 10000,
      ),
    );
    await store.recordPersonalConsumption(
      PersonalConsumptionInput(
        productId: tuna.id,
        pieces: 1,
        notes: 'Family dinner',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final updated = (await store.listProducts()).firstWhere(
      (p) => p.id == tuna.id,
    );
    expect(updated.available, 3);
    expect(updated.inventoryValue, 4500);

    final summary = await store.dailySummary();
    expect(summary.cashMovement, 40000);
    expect(summary.ownerCapitalIn, 50000);
    expect(summary.ownerCashWithdrawals, 10000);
    expect(summary.withdrawalInKind, 1500);
    expect(summary.salesTotal, 0);
    expect(summary.knownProfit, 0);
    expect(summary.operatingProfit, 0);
    expect(summary.inventoryLosses, 0);

    final moves = await store.listOwnerMoves();
    expect(moves.length, 3);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-016 to POS-019 all 8 reports match transactions and single-day custom matches today preset', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Lorna'),
    );

    await store.save(
      ids.v4(),
      Sale.empty().adjust(catalog.first).adjust(catalog.first).exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 'q250', price: 25000, cost: 19500),
          )
          .exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 'q100', price: 10000, cost: 7500),
          )
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'cash', amount: 3000),
    );

    final todayReport = await store.buildReport(
      resolvePresetRange(ReportPreset.today, DateTime(2026, 12, 16)),
    );
    final customSingleDay = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );

    expect(todayReport.saleCount, 3);
    expect(todayReport.salesTotal, 37600);
    expect(todayReport.knownGrossProfit, 8000);
    expect(todayReport.unknownCostSales, 2600);
    expect(todayReport.expensesTotal, 3000);
    expect(todayReport.operatingProfit, 5000);
    expect(todayReport.cashSales, 27600);
    expect(todayReport.newUtangSales, 10000);
    expect(todayReport.currentTotalUtang, 10000);
    expect(todayReport.netCashMovement, 24600);
    expect(
      todayReport.productSales
          .firstWhere((p) => p.productName == 'Coffee')
          .piecesSold,
      2,
    );
    expect(
      todayReport.inventory
          .firstWhere((i) => i.productName == 'Coffee')
          .available,
      98,
    );

    expect(customSingleDay.salesTotal, todayReport.salesTotal);
    expect(customSingleDay.operatingProfit, todayReport.operatingProfit);
    expect(customSingleDay.netCashMovement, todayReport.netCashMovement);
  });

  test('POS-020 free report and exports exclude Nov 30 on Jan 15, 2027 while premium includes it', () async {
    var now = DateTime.utc(2026, 11, 30, 4);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'nov', price: 11100))
          .exactAmount(),
    );

    now = DateTime.utc(2026, 12, 1, 4);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'dec', price: 22200))
          .exactAmount(),
    );

    now = DateTime.utc(2027, 1, 15, 4);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'jan', price: 33300))
          .exactAmount(),
    );

    const crossing = ReportDateRange(
      startDate: '2026-11-01',
      endDate: '2027-01-15',
    );
    final freeReport = await store.buildReport(crossing, isPremium: false);
    expect(freeReport.range.clampedByFreePlan, isTrue);
    expect(freeReport.range.effectiveStart, '2026-12-01');
    expect(freeReport.saleCount, 2);
    expect(freeReport.salesTotal, 55500);
    expect(generateReportCsv(freeReport), contains('PHP 555.00'));
    expect(generateReportCsv(freeReport), isNot(contains('PHP 666.00')));

    final premReport = await store.buildReport(crossing, isPremium: true);
    expect(premReport.range.clampedByFreePlan, isFalse);
    expect(premReport.saleCount, 3);
    expect(premReport.salesTotal, 66600);
  });

  test('POS-016 to POS-019 all 8 reports match transactions and single-day custom matches today preset', () async {
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Lorna'),
    );

    await store.save(
      ids.v4(),
      Sale.empty().adjust(catalog.first).adjust(catalog.first).exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 'q250', price: 25000, cost: 19500),
          )
          .exactAmount(),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(
            const QuickSaleLine(id: 'q100', price: 10000, cost: 7500),
          )
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'cash', amount: 3000),
    );

    final todayReport = await store.buildReport(
      resolvePresetRange(ReportPreset.today, DateTime(2026, 12, 16)),
    );
    final customSingleDay = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );

    expect(todayReport.saleCount, 3);
    expect(todayReport.salesTotal, 37600);
    expect(todayReport.knownGrossProfit, 8000);
    expect(todayReport.unknownCostSales, 2600);
    expect(todayReport.expensesTotal, 3000);
    expect(todayReport.operatingProfit, 5000);
    expect(todayReport.cashSales, 27600);
    expect(todayReport.newUtangSales, 10000);
    expect(todayReport.currentTotalUtang, 10000);
    expect(todayReport.netCashMovement, 24600);
    expect(
      todayReport.productSales
          .firstWhere((p) => p.productName == 'Coffee')
          .piecesSold,
      2,
    );
    expect(
      todayReport.inventory
          .firstWhere((i) => i.productName == 'Coffee')
          .available,
      98,
    );

    expect(customSingleDay.salesTotal, todayReport.salesTotal);
    expect(customSingleDay.operatingProfit, todayReport.operatingProfit);
    expect(customSingleDay.netCashMovement, todayReport.netCashMovement);
  });

  test('POS-020 free report and exports exclude Nov 30 on Jan 15, 2027 while premium includes it', () async {
    var now = DateTime.utc(2026, 11, 30, 4);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'nov', price: 11100))
          .exactAmount(),
    );

    now = DateTime.utc(2026, 12, 1, 4);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'dec', price: 22200))
          .exactAmount(),
    );

    now = DateTime.utc(2027, 1, 15, 4);
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'jan', price: 33300))
          .exactAmount(),
    );

    const crossing = ReportDateRange(
      startDate: '2026-11-01',
      endDate: '2027-01-15',
    );
    final freeReport = await store.buildReport(crossing, isPremium: false);
    expect(freeReport.range.clampedByFreePlan, isTrue);
    expect(freeReport.range.effectiveStart, '2026-12-01');
    expect(freeReport.saleCount, 2);
    expect(freeReport.salesTotal, 55500);
    expect(generateReportCsv(freeReport), contains('PHP 555.00'));
    expect(generateReportCsv(freeReport), isNot(contains('PHP 666.00')));

    final premReport = await store.buildReport(crossing, isPremium: true);
    expect(premReport.range.clampedByFreePlan, isFalse);
    expect(premReport.saleCount, 3);
    expect(premReport.salesTotal, 66600);
  });

  test('POS-021 owner lock config persists offline across restart', () async {
    expect((await store.getOwnerLockConfig()).enabled, isFalse);
    final cfg = OwnerLockConfig(
      enabled: true,
      biometricEnabled: true,
      pinSalt: 's1',
      pinHash: hashPin('1234', 's1'),
    );
    await store.saveOwnerLockConfig(cfg);
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final reloaded = await store.getOwnerLockConfig();
    expect(reloaded.enabled, isTrue);
    expect(reloaded.biometricEnabled, isTrue);
    expect(reloaded.checkPin('9999'), isFalse);
    expect(reloaded.checkPin('1234'), isTrue);
  });

  test('POS-022 void bottle scenario: 12 @ ₱15, mistaken sale of 10 @ ₱20 -> void -> sell 1 @ ₱20 => 11 left, ₱20 net cash, ₱5 gross profit, reject second void', () async {
    final bottle = await store.addProduct(
      const NewProductInput(
        name: 'Cola Bottle',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(
            unitId: bottle.unitId,
            quantity: 12,
            costTotal: 18000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    // Mistaken sale of 10 @ ₱20.
    var mistaken = Sale.empty();
    for (var i = 0; i < 10; i++) {
      mistaken = mistaken.adjust(bottle.toSaleProduct());
    }
    final mistakenId = ids.v4();
    final mistakenReceipt = await store.save(
      mistakenId,
      mistaken.exactAmount(),
    );

    // Void it.
    await store.voidSale(
      VoidSaleInput(
        saleOperationId: mistakenId,
        reason: VoidSaleReason.wrongQuantity,
      ),
    );
    // Second void must be rejected.
    await expectLater(
      store.voidSale(
        VoidSaleInput(
          saleOperationId: mistakenId,
          reason: VoidSaleReason.wrongQuantity,
        ),
      ),
      throwsA(SaleCorrectionConflict.alreadyVoided),
    );

    // Record replacement sale of 1 bottle @ ₱20.
    await store.save(
      ids.v4(),
      Sale.empty().adjust(bottle.toSaleProduct()).exactAmount(),
    );

    // Update bottle price to ₱22 to verify POS-023 price change history & immutable sales.
    await store.updateUnitPrice(bottle.unitId, 2200);

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final prod = (await store.listProducts()).firstWhere(
      (p) => p.id == bottle.id,
    );
    expect(prod.available, 11);

    final summary = await store.dailySummary();
    expect(summary.saleCount, 1);
    expect(summary.salesTotal, 2000);
    expect(summary.cashMovement, 2000);
    expect(summary.knownProfit, 500);

    final history = await store.listFinancialHistory();
    final voidEntry = history.firstWhere((h) => h.kind == 'sale_void');
    expect(voidEntry.referencesSequence, mistakenReceipt.sequence);
    final priceEntry = history.firstWhere((h) => h.kind == 'price_change');
    expect(priceEntry.summary, '₱20.00 → ₱22.00');
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-022 partial resalable + damaged returns (3 sachets @ ₱13) and debt-first settlement across utang sales', () async {
    // 1. Sell 3 Coffee @ ₱13: return 1 resalable + 2 damaged -> ₱39 refunds, +1 stock only, block 4th.
    final saleId = ids.v4();
    final sale3 = Sale.empty()
        .adjust(catalog.first)
        .adjust(catalog.first)
        .adjust(catalog.first)
        .exactAmount();
    await store.save(saleId, sale3);
    final detail = (await store.getSaleDetail(saleId))!;
    final lineId = detail.lines.single.id;

    final ret1 = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: saleId,
        lines: [
          ReturnLineInput(
            saleLineId: lineId,
            quantity: 1,
            reason: ReturnItemReason.customerChangedMind,
            resalable: true,
          ),
        ],
      ),
    );
    expect((ret1.total, ret1.refundDue, ret1.cashRefunded), (1300, 1300, 1300));

    final ret2 = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: saleId,
        lines: [
          ReturnLineInput(
            saleLineId: lineId,
            quantity: 2,
            reason: ReturnItemReason.damaged,
            resalable: false,
          ),
        ],
      ),
    );
    expect((ret2.total, ret2.refundDue, ret2.cashRefunded), (2600, 2600, 2600));

    // No further return allowed.
    await expectLater(
      store.returnSale(
        ReturnSaleInput(
          saleOperationId: saleId,
          lines: [
            ReturnLineInput(
              saleLineId: lineId,
              quantity: 1,
              reason: ReturnItemReason.damaged,
              resalable: false,
            ),
          ],
        ),
      ),
      throwsA(SaleCorrectionConflict.exceedsReturnableQuantity),
    );
    // Coffee started at 100, sold 3 -> 97, returned 1 resalable -> 98 (2 damaged stay out of stock).
    expect(
      (await store.listProducts())
          .firstWhere((p) => p.name == 'Coffee')
          .available,
      98,
    );

    // 2. Utang debt-first return across sales: ₱500 utang, collect ₱200 (₱300), add ₱80 (₱380), return ₱400 -> ₱0 debt, ₱20 refund.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Cora'),
    );
    final utangSale1Id = ids.v4();
    await store.save(
      utangSale1Id,
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 20000),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'u80', price: 8000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    expect((await store.listCustomers()).single.balance, 38000);

    final uDetail = (await store.getSaleDetail(utangSale1Id))!;
    final uReturn = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: utangSale1Id,
        lines: [
          ReturnLineInput(
            saleLineId: uDetail.lines.single.id,
            quantity: 4,
            reason: ReturnItemReason.wrongItem,
            resalable: true,
          ),
        ],
      ),
    );
    expect(
      (uReturn.total, uReturn.debtApplied, uReturn.refundDue),
      (40000, 38000, 2000),
    );
    expect((await store.listCustomers()).single.balance, 0);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-021 owner lock config persists offline across restart', () async {
    expect((await store.getOwnerLockConfig()).enabled, isFalse);
    final cfg = OwnerLockConfig(
      enabled: true,
      biometricEnabled: true,
      pinSalt: 's1',
      pinHash: hashPin('1234', 's1'),
    );
    await store.saveOwnerLockConfig(cfg);
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final reloaded = await store.getOwnerLockConfig();
    expect(reloaded.enabled, isTrue);
    expect(reloaded.biometricEnabled, isTrue);
    expect(reloaded.checkPin('9999'), isFalse);
    expect(reloaded.checkPin('1234'), isTrue);
  });

  test('POS-022 void bottle scenario: 12 @ ₱15, mistaken sale of 10 @ ₱20 -> void -> sell 1 @ ₱20 => 11 left, ₱20 net cash, ₱5 gross profit, reject second void', () async {
    final bottle = await store.addProduct(
      const NewProductInput(
        name: 'Cola Bottle',
        price: 2000,
        tracked: true,
        openingStock: 0,
      ),
    );
    await store.recordPurchase(
      PurchaseDraft(
        lines: [
          PurchaseLineInput(
            unitId: bottle.unitId,
            quantity: 12,
            costTotal: 18000,
          ),
        ],
        method: PaymentMethod.gcash,
      ),
    );

    // Mistaken sale of 10 @ ₱20.
    var mistaken = Sale.empty();
    for (var i = 0; i < 10; i++) {
      mistaken = mistaken.adjust(bottle.toSaleProduct());
    }
    final mistakenId = ids.v4();
    final mistakenReceipt = await store.save(
      mistakenId,
      mistaken.exactAmount(),
    );

    // Void it.
    await store.voidSale(
      VoidSaleInput(
        saleOperationId: mistakenId,
        reason: VoidSaleReason.wrongQuantity,
      ),
    );
    // Second void must be rejected.
    await expectLater(
      store.voidSale(
        VoidSaleInput(
          saleOperationId: mistakenId,
          reason: VoidSaleReason.wrongQuantity,
        ),
      ),
      throwsA(SaleCorrectionConflict.alreadyVoided),
    );

    // Record replacement sale of 1 bottle @ ₱20.
    await store.save(
      ids.v4(),
      Sale.empty().adjust(bottle.toSaleProduct()).exactAmount(),
    );

    // Update bottle price to ₱22 to verify POS-023 price change history & immutable sales.
    await store.updateUnitPrice(bottle.unitId, 2200);

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final prod = (await store.listProducts()).firstWhere(
      (p) => p.id == bottle.id,
    );
    expect(prod.available, 11);

    final summary = await store.dailySummary();
    expect(summary.saleCount, 1);
    expect(summary.salesTotal, 2000);
    expect(summary.cashMovement, 2000);
    expect(summary.knownProfit, 500);

    final history = await store.listFinancialHistory();
    final voidEntry = history.firstWhere((h) => h.kind == 'sale_void');
    expect(voidEntry.referencesSequence, mistakenReceipt.sequence);
    final priceEntry = history.firstWhere((h) => h.kind == 'price_change');
    expect(priceEntry.summary, '₱20.00 → ₱22.00');
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-022 partial resalable + damaged returns (3 sachets @ ₱13) and debt-first settlement across utang sales', () async {
    // 1. Sell 3 Coffee @ ₱13: return 1 resalable + 2 damaged -> ₱39 refunds, +1 stock only, block 4th.
    final saleId = ids.v4();
    final sale3 = Sale.empty()
        .adjust(catalog.first)
        .adjust(catalog.first)
        .adjust(catalog.first)
        .exactAmount();
    await store.save(saleId, sale3);
    final detail = (await store.getSaleDetail(saleId))!;
    final lineId = detail.lines.single.id;

    final ret1 = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: saleId,
        lines: [
          ReturnLineInput(
            saleLineId: lineId,
            quantity: 1,
            reason: ReturnItemReason.customerChangedMind,
            resalable: true,
          ),
        ],
      ),
    );
    expect((ret1.total, ret1.refundDue, ret1.cashRefunded), (1300, 1300, 1300));

    final ret2 = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: saleId,
        lines: [
          ReturnLineInput(
            saleLineId: lineId,
            quantity: 2,
            reason: ReturnItemReason.damaged,
            resalable: false,
          ),
        ],
      ),
    );
    expect((ret2.total, ret2.refundDue, ret2.cashRefunded), (2600, 2600, 2600));

    // No further return allowed.
    await expectLater(
      store.returnSale(
        ReturnSaleInput(
          saleOperationId: saleId,
          lines: [
            ReturnLineInput(
              saleLineId: lineId,
              quantity: 1,
              reason: ReturnItemReason.damaged,
              resalable: false,
            ),
          ],
        ),
      ),
      throwsA(SaleCorrectionConflict.exceedsReturnableQuantity),
    );
    // Coffee started at 100, sold 3 -> 97, returned 1 resalable -> 98 (2 damaged stay out of stock).
    expect(
      (await store.listProducts())
          .firstWhere((p) => p.name == 'Coffee')
          .available,
      98,
    );

    // 2. Utang debt-first return across sales: ₱500 utang, collect ₱200 (₱300), add ₱80 (₱380), return ₱400 -> ₱0 debt, ₱20 refund.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Cora'),
    );
    final utangSale1Id = ids.v4();
    await store.save(
      utangSale1Id,
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .adjustQuick(const QuickSaleLine(id: 'u500', price: 10000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 20000),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'u80', price: 8000))
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    expect((await store.listCustomers()).single.balance, 38000);

    final uDetail = (await store.getSaleDetail(utangSale1Id))!;
    final uReturn = await store.returnSale(
      ReturnSaleInput(
        saleOperationId: utangSale1Id,
        lines: [
          ReturnLineInput(
            saleLineId: uDetail.lines.single.id,
            quantity: 4,
            reason: ReturnItemReason.wrongItem,
            resalable: true,
          ),
        ],
      ),
    );
    expect(
      (uReturn.total, uReturn.debtApplied, uReturn.refundDue),
      (40000, 38000, 2000),
    );
    expect((await store.listCustomers()).single.balance, 0);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-032 delete unused entries, block archive with open stock/utang, block delete when used, archive & restore cleanly', () async {
    // Unused entries can be permanently deleted.
    final unusedProd = await store.addProduct(
      const NewProductInput(name: 'Temp Snack', price: 1000, tracked: false),
    );
    final unusedCust = await store.addCustomer(
      const NewCustomerInput(nickname: 'Temp Suki'),
    );
    await store.deleteProduct(unusedProd.id);
    await store.deleteCustomer(unusedCust.id);
    expect(
      (await store.listProducts(includeArchived: true))
          .where((p) => p.id == unusedProd.id),
      isEmpty,
    );
    expect(
      (await store.listCustomers(includeArchived: true))
          .where((c) => c.id == unusedCust.id),
      isEmpty,
    );

    // Used entries with open stock / utang cannot be archived OR deleted.
    final prod = await store.addProduct(
      const NewProductInput(
        name: 'Archive Soda',
        price: 2000,
        tracked: true,
        openingStock: 1,
      ),
    );
    final cust = await store.addCustomer(
      const NewCustomerInput(nickname: 'Archive Suki'),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjust(prod.toSaleProduct())
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: cust.id, nickname: cust.nickname),
    );
    // Product now has 0 stock (resolved!), customer has ₱20 utang (unresolved!).
    await expectLater(
      store.deleteProduct(prod.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );
    await expectLater(
      store.archiveCustomer(cust.id),
      throwsA(ArchiveConflict.unresolvedUtang),
    );
    await expectLater(
      store.deleteCustomer(cust.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );

    // Settle customer utang -> still cannot delete, can now archive both.
    await store.recordRepayment(
      RepaymentInput(customerId: cust.id, method: 'cash', received: 2000),
    );
    await expectLater(
      store.deleteCustomer(cust.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );

    await store.archiveProduct(prod.id);
    await store.archiveCustomer(cust.id);

    // Active lists exclude archived entries.
    expect((await store.listProducts()).where((p) => p.id == prod.id), isEmpty);
    expect(
      (await store.listCustomers()).where((c) => c.id == cust.id),
      isEmpty,
    );

    // Restore preserves original transactions exactly once.
    await store.restoreProduct(prod.id);
    await store.restoreCustomer(cust.id);
    expect(
      (await store.listProducts()).where((p) => p.id == prod.id).length,
      1,
    );
    final activity = await store.listCustomerActivity(cust.id);
    expect(activity.map((a) => a.kind), ['repayment', 'sale']);
  });

  test('POS-033 digital overpayments (GCash & Maya): ₱200 toward ₱180 -> ₱20 refund owed, settle once -> net ₱180 digital, unchanged sales/profit/cash', () async {
    for (final method in const ['gcash', 'maya']) {
      final suki = await store.addCustomer(
        NewCustomerInput(nickname: 'Suki-$method'),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: suki.id, amount: 18000),
      );

      final paid = await store.recordRepayment(
        RepaymentInput(
          customerId: suki.id,
          method: method,
          received: 20000,
          walletVerified: true,
        ),
      );
      expect(
        (paid.received, paid.applied, paid.refundOwed, paid.changeGiven),
        (20000, 18000, 2000, 0),
      );
      expect(paid.remainingBalance, 0);

      // Restart before settling external wallet refund.
      await store.close();
      store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

      final refunds = await store.listDigitalRefunds(customerId: suki.id);
      expect(refunds.length, 1);
      expect(refunds.single.settled, isFalse);
      expect(refunds.single.amountDue, 2000);

      await store.settleDigitalRefund(
        DigitalRefundSettlementInput(
          refundOperationId: refunds.single.refundOperationId,
          reference: 'REF-20-$method',
        ),
      );
      // Reject second settlement.
      await expectLater(
        store.settleDigitalRefund(
          DigitalRefundSettlementInput(
            refundOperationId: refunds.single.refundOperationId,
          ),
        ),
        throwsA(RefundConflict.alreadySettled),
      );
    }

    // Both GCash & Maya settled: net digital movement = 180 + 180 = 360 (₱360.00).
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    expect(report.digitalRepaymentsNet, 36000);
    expect(report.salesTotal, 0);
    expect(report.knownGrossProfit, 0);
    expect(report.netCashMovement, 0);
  });

  test('POS-034 & POS-035 historical cost correction (21x ₱12 unknown -> select 20 @ ₱8 => ₱160 cost, ₱80 profit, 1 stays flagged) & mandatory expense correction reason', () async {
    // Sell 21 units in separate ₱12 sales with unknown costs.
    for (var i = 0; i < 21; i++) {
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'u-$i', name: 'Candy', price: 1200))
            .exactAmount(),
      );
    }

    final unknownParts = await store.listUnknownCostParts();
    expect(unknownParts.length, 21);

    final selected20 = unknownParts.take(20).toList();
    final preview = previewHistoricalCostRevision(
      selectedParts: selected20,
      unitCostPerPiece: 800,
    );
    expect(
      (preview.revisedTotalCost, preview.revisedGrossProfit),
      (16000, 8000),
    );

    // POS-035: missing reason must fail without modifying DB.
    await expectLater(
      store.applyCostRevision(
        CostRevisionInput(
          partIds: [for (final p in selected20) p.partId],
          unitCostPerPiece: 800,
          reason: null,
        ),
      ),
      throwsArgumentError,
    );
    expect((await store.listUnknownCostParts()).length, 21);

    // Confirm with reason + notes.
    final revisedCount = await store.applyCostRevision(
      CostRevisionInput(
        partIds: [for (final p in selected20) p.partId],
        unitCostPerPiece: 800,
        reason: CostRevisionReason.lateSupplierReceipt,
        notes: 'Supplier invoice #44',
      ),
    );
    expect(revisedCount, 20);

    // Check reports & CSV export for the original period.
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    expect(report.knownCogs, 16000);
    expect(report.knownGrossProfit, 8000);
    expect(report.unknownCostSales, 1200); // 21st sale stays flagged!
    expect(generateReportCsv(report), contains('PHP 12.00'));

    // POS-035: expense correction requires reason, reverses expense cleanly.
    final exp = await store.recordExpense(
      const ExpenseInput(category: 'Supplies', method: 'cash', amount: 5000),
    );
    await expectLater(
      store.correctExpense(
        ExpenseCorrectionInput(
          expenseOperationId: exp.operationId,
          reason: null,
        ),
      ),
      throwsArgumentError,
    );
    await store.correctExpense(
      ExpenseCorrectionInput(
        expenseOperationId: exp.operationId,
        reason: ExpenseCorrectionReason.wrongAmount,
        notes: 'Double entered',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final summary = await store.dailySummary();
    expect(summary.expensesTotal, 0);
    final history = await store.listFinancialHistory();
    expect(history.any((h) => h.kind == 'cost_revision'), isTrue);
    expect(history.any((h) => h.kind == 'expense_correction'), isTrue);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-032 delete unused entries, block archive with open stock/utang, block delete when used, archive & restore cleanly', () async {
    // Unused entries can be permanently deleted.
    final unusedProd = await store.addProduct(
      const NewProductInput(name: 'Temp Snack', price: 1000, tracked: false),
    );
    final unusedCust = await store.addCustomer(
      const NewCustomerInput(nickname: 'Temp Suki'),
    );
    await store.deleteProduct(unusedProd.id);
    await store.deleteCustomer(unusedCust.id);
    expect(
      (await store.listProducts(includeArchived: true))
          .where((p) => p.id == unusedProd.id),
      isEmpty,
    );
    expect(
      (await store.listCustomers(includeArchived: true))
          .where((c) => c.id == unusedCust.id),
      isEmpty,
    );

    // Used entries with open stock / utang cannot be archived OR deleted.
    final prod = await store.addProduct(
      const NewProductInput(
        name: 'Archive Soda',
        price: 2000,
        tracked: true,
        openingStock: 1,
      ),
    );
    final cust = await store.addCustomer(
      const NewCustomerInput(nickname: 'Archive Suki'),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjust(prod.toSaleProduct())
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: cust.id, nickname: cust.nickname),
    );
    // Product now has 0 stock (resolved!), customer has ₱20 utang (unresolved!).
    await expectLater(
      store.deleteProduct(prod.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );
    await expectLater(
      store.archiveCustomer(cust.id),
      throwsA(ArchiveConflict.unresolvedUtang),
    );
    await expectLater(
      store.deleteCustomer(cust.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );

    // Settle customer utang -> still cannot delete, can now archive both.
    await store.recordRepayment(
      RepaymentInput(customerId: cust.id, method: 'cash', received: 2000),
    );
    await expectLater(
      store.deleteCustomer(cust.id),
      throwsA(ArchiveConflict.inUseCannotDelete),
    );

    await store.archiveProduct(prod.id);
    await store.archiveCustomer(cust.id);

    // Active lists exclude archived entries.
    expect((await store.listProducts()).where((p) => p.id == prod.id), isEmpty);
    expect(
      (await store.listCustomers()).where((c) => c.id == cust.id),
      isEmpty,
    );

    // Restore preserves original transactions exactly once.
    await store.restoreProduct(prod.id);
    await store.restoreCustomer(cust.id);
    expect(
      (await store.listProducts()).where((p) => p.id == prod.id).length,
      1,
    );
    final activity = await store.listCustomerActivity(cust.id);
    expect(activity.map((a) => a.kind), ['repayment', 'sale']);
  });

  test('POS-033 digital overpayments (GCash & Maya): ₱200 toward ₱180 -> ₱20 refund owed, settle once -> net ₱180 digital, unchanged sales/profit/cash', () async {
    for (final method in const ['gcash', 'maya']) {
      final suki = await store.addCustomer(
        NewCustomerInput(nickname: 'Suki-$method'),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: suki.id, amount: 18000),
      );

      final paid = await store.recordRepayment(
        RepaymentInput(
          customerId: suki.id,
          method: method,
          received: 20000,
          walletVerified: true,
        ),
      );
      expect(
        (paid.received, paid.applied, paid.refundOwed, paid.changeGiven),
        (20000, 18000, 2000, 0),
      );
      expect(paid.remainingBalance, 0);

      // Restart before settling external wallet refund.
      await store.close();
      store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

      final refunds = await store.listDigitalRefunds(customerId: suki.id);
      expect(refunds.length, 1);
      expect(refunds.single.settled, isFalse);
      expect(refunds.single.amountDue, 2000);

      await store.settleDigitalRefund(
        DigitalRefundSettlementInput(
          refundOperationId: refunds.single.refundOperationId,
          reference: 'REF-20-$method',
        ),
      );
      // Reject second settlement.
      await expectLater(
        store.settleDigitalRefund(
          DigitalRefundSettlementInput(
            refundOperationId: refunds.single.refundOperationId,
          ),
        ),
        throwsA(RefundConflict.alreadySettled),
      );
    }

    // Both GCash & Maya settled: net digital movement = 180 + 180 = 360 (₱360.00).
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    expect(report.digitalRepaymentsNet, 36000);
    expect(report.salesTotal, 0);
    expect(report.knownGrossProfit, 0);
    expect(report.netCashMovement, 0);
  });

  test('POS-034 & POS-035 historical cost correction (21x ₱12 unknown -> select 20 @ ₱8 => ₱160 cost, ₱80 profit, 1 stays flagged) & mandatory expense correction reason', () async {
    // Sell 21 units in separate ₱12 sales with unknown costs.
    for (var i = 0; i < 21; i++) {
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'u-$i', name: 'Candy', price: 1200))
            .exactAmount(),
      );
    }

    final unknownParts = await store.listUnknownCostParts();
    expect(unknownParts.length, 21);

    final selected20 = unknownParts.take(20).toList();
    final preview = previewHistoricalCostRevision(
      selectedParts: selected20,
      unitCostPerPiece: 800,
    );
    expect(
      (preview.revisedTotalCost, preview.revisedGrossProfit),
      (16000, 8000),
    );

    // POS-035: missing reason must fail without modifying DB.
    await expectLater(
      store.applyCostRevision(
        CostRevisionInput(
          partIds: [for (final p in selected20) p.partId],
          unitCostPerPiece: 800,
          reason: null,
        ),
      ),
      throwsArgumentError,
    );
    expect((await store.listUnknownCostParts()).length, 21);

    // Confirm with reason + notes.
    final revisedCount = await store.applyCostRevision(
      CostRevisionInput(
        partIds: [for (final p in selected20) p.partId],
        unitCostPerPiece: 800,
        reason: CostRevisionReason.lateSupplierReceipt,
        notes: 'Supplier invoice #44',
      ),
    );
    expect(revisedCount, 20);

    // Check reports & CSV export for the original period.
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    expect(report.knownCogs, 16000);
    expect(report.knownGrossProfit, 8000);
    expect(report.unknownCostSales, 1200); // 21st sale stays flagged!
    expect(generateReportCsv(report), contains('PHP 12.00'));

    // POS-035: expense correction requires reason, reverses expense cleanly.
    final exp = await store.recordExpense(
      const ExpenseInput(category: 'Supplies', method: 'cash', amount: 5000),
    );
    await expectLater(
      store.correctExpense(
        ExpenseCorrectionInput(
          expenseOperationId: exp.operationId,
          reason: null,
        ),
      ),
      throwsArgumentError,
    );
    await store.correctExpense(
      ExpenseCorrectionInput(
        expenseOperationId: exp.operationId,
        reason: ExpenseCorrectionReason.wrongAmount,
        notes: 'Double entered',
      ),
    );

    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final summary = await store.dailySummary();
    expect(summary.expensesTotal, 0);
    final history = await store.listFinancialHistory();
    expect(history.any((h) => h.kind == 'cost_revision'), isTrue);
    expect(history.any((h) => h.kind == 'expense_correction'), isTrue);
    expect(
      await store.db.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-025 register once online, reopen offline and complete a cash sale without fresh sign-in', () async {
    final gateway = SimulatedCloudGateway(online: false);
    await expectLater(
      store.registerOnlineAccount(
        gateway: gateway,
        email: 'nena@tindahan.ph',
        storeName: 'Tindahan ni Nena',
      ),
      throwsA(BackupConflict.offlineUnavailable),
    );

    gateway.online = true;
    final bound = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'nena@tindahan.ph',
      storeName: 'Tindahan ni Nena',
    );
    expect(bound.email, 'nena@tindahan.ph');

    // Restart in airplane mode (offline gateway).
    gateway.online = false;
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final reloaded = await store.getAccountBinding();
    expect(reloaded, isNotNull);
    expect(reloaded!.storeName, 'Tindahan ni Nena');

    final receipt = await store.save(ids.v4(), sale);
    expect(receipt.total, 4500);
  });

  test('POS-026 free manual backup, interrupted 3rd backup, account isolation, report-export rejection, and replacement phone restore', () async {
    final gateway = SimulatedCloudGateway(online: true);
    final acct = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'owner@tindahan.ph',
      storeName: 'Sari Store',
    );

    // Populate products, stock, sales, expenses, and utang.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Linda'),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjust(catalog.first)
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'cash', amount: 3000),
    );

    // 1st backup succeeds.
    final b1 = await store.backupNow(gateway);
    expect((await store.getRecoveryState()).pendingCount, 0);

    // New sale -> pending count rises; 2nd backup succeeds and supersedes 1st.
    await store.save(ids.v4(), sale);
    expect((await store.getRecoveryState()).pendingCount, 1);
    final b2 = await store.backupNow(gateway);
    expect(b2.versionId, isNot(b1.versionId));
    expect((await store.getRecoveryState()).pendingCount, 0);

    // 3rd sale + interrupted 3rd backup: previous 2nd backup stays recoverable.
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'unbacked', price: 9900))
          .exactAmount(),
    );
    gateway.failNextUpload = true;
    await expectLater(
      store.backupNow(gateway),
      throwsA(BackupConflict.offlineUnavailable),
    );
    final recState = await store.getRecoveryState();
    expect(recState.lastVersionId, b2.versionId);
    expect(recState.pendingCount, 1);

    // Different account cannot read the store.
    await expectLater(
      gateway.listBackups(ownerId: 'other-owner', storeId: acct.storeId),
      throwsA(BackupConflict.unauthorizedAccount),
    );

    // Report CSV and PDF exports cannot be imported as backups.
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    await expectLater(
      store.restoreFromPayload(
        generateReportCsv(report),
        expectedOwnerId: acct.ownerId,
      ),
      throwsA(BackupConflict.invalidSnapshotFormat),
    );
    await expectLater(
      store.restoreFromPayload(
        '%PDF-1.4\n%%EOF',
        expectedOwnerId: acct.ownerId,
      ),
      throwsA(BackupConflict.invalidSnapshotFormat),
    );

    // Replacement phone restores Backup 2 and matches products, stock, sales, expenses, and utang!
    final replacementDb = StoreDatabase(
      NativeDatabase(File('${dir.path}/replacement.sqlite')),
    );
    final replacementStore = LocalSales(
      replacementDb,
      clock: () => DateTime.utc(2026, 12, 15, 16),
    );
    addTearDown(replacementStore.close);

    await replacementStore.restoreFromCloud(
      gateway: gateway,
      email: 'owner@tindahan.ph',
    );
    final repSummary = await replacementStore.dailySummary();
    expect(
      repSummary.salesTotal,
      5800,
    ); // ₱13 utang + ₱45 cash (unbacked ₱99 excluded)
    expect(repSummary.expensesTotal, 3000);
    expect(repSummary.outstandingUtang, 1300);
    expect(
      (await replacementStore.listProducts())
          .firstWhere((p) => p.name == 'Coffee')
          .available,
      97, // 100 - 1 utang - 2 cash
    );
    expect(
      await replacementDb.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-025 register once online, reopen offline and complete a cash sale without fresh sign-in', () async {
    final gateway = SimulatedCloudGateway(online: false);
    await expectLater(
      store.registerOnlineAccount(
        gateway: gateway,
        email: 'nena@tindahan.ph',
        storeName: 'Tindahan ni Nena',
      ),
      throwsA(BackupConflict.offlineUnavailable),
    );

    gateway.online = true;
    final bound = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'nena@tindahan.ph',
      storeName: 'Tindahan ni Nena',
    );
    expect(bound.email, 'nena@tindahan.ph');

    // Restart in airplane mode (offline gateway).
    gateway.online = false;
    await store.close();
    store = LocalSales(getDb(), clock: () => DateTime.utc(2026, 12, 15, 16));

    final reloaded = await store.getAccountBinding();
    expect(reloaded, isNotNull);
    expect(reloaded!.storeName, 'Tindahan ni Nena');

    final receipt = await store.save(ids.v4(), sale);
    expect(receipt.total, 4500);
  });

  test('POS-026 free manual backup, interrupted 3rd backup, account isolation, report-export rejection, and replacement phone restore', () async {
    final gateway = SimulatedCloudGateway(online: true);
    final acct = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'owner@tindahan.ph',
      storeName: 'Sari Store',
    );

    // Populate products, stock, sales, expenses, and utang.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Ate Linda'),
    );
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjust(catalog.first)
          .selectMethod(PaymentMethod.utang)
          .selectCustomer(id: suki.id, nickname: suki.nickname),
    );
    await store.recordExpense(
      const ExpenseInput(category: 'Utilities', method: 'cash', amount: 3000),
    );

    // 1st backup succeeds.
    final b1 = await store.backupNow(gateway);
    expect((await store.getRecoveryState()).pendingCount, 0);

    // New sale -> pending count rises; 2nd backup succeeds and supersedes 1st.
    await store.save(ids.v4(), sale);
    expect((await store.getRecoveryState()).pendingCount, 1);
    final b2 = await store.backupNow(gateway);
    expect(b2.versionId, isNot(b1.versionId));
    expect((await store.getRecoveryState()).pendingCount, 0);

    // 3rd sale + interrupted 3rd backup: previous 2nd backup stays recoverable.
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'unbacked', price: 9900))
          .exactAmount(),
    );
    gateway.failNextUpload = true;
    await expectLater(
      store.backupNow(gateway),
      throwsA(BackupConflict.offlineUnavailable),
    );
    final recState = await store.getRecoveryState();
    expect(recState.lastVersionId, b2.versionId);
    expect(recState.pendingCount, 1);

    // Different account cannot read the store.
    await expectLater(
      gateway.listBackups(ownerId: 'other-owner', storeId: acct.storeId),
      throwsA(BackupConflict.unauthorizedAccount),
    );

    // Report CSV and PDF exports cannot be imported as backups.
    final report = await store.buildReport(
      const ReportDateRange(startDate: '2026-12-16', endDate: '2026-12-16'),
    );
    await expectLater(
      store.restoreFromPayload(
        generateReportCsv(report),
        expectedOwnerId: acct.ownerId,
      ),
      throwsA(BackupConflict.invalidSnapshotFormat),
    );
    await expectLater(
      store.restoreFromPayload(
        '%PDF-1.4\n%%EOF',
        expectedOwnerId: acct.ownerId,
      ),
      throwsA(BackupConflict.invalidSnapshotFormat),
    );

    // Replacement phone restores Backup 2 and matches products, stock, sales, expenses, and utang!
    final replacementDb = StoreDatabase(
      NativeDatabase(File('${dir.path}/replacement.sqlite')),
    );
    final replacementStore = LocalSales(
      replacementDb,
      clock: () => DateTime.utc(2026, 12, 15, 16),
    );
    addTearDown(replacementStore.close);

    await replacementStore.restoreFromCloud(
      gateway: gateway,
      email: 'owner@tindahan.ph',
    );
    final repSummary = await replacementStore.dailySummary();
    expect(
      repSummary.salesTotal,
      5800,
    ); // ₱13 utang + ₱45 cash (unbacked ₱99 excluded)
    expect(repSummary.expensesTotal, 3000);
    expect(repSummary.outstandingUtang, 1300);
    expect(
      (await replacementStore.listProducts())
          .firstWhere((p) => p.name == 'Coffee')
          .available,
      97, // 100 - 1 utang - 2 cash
    );
    expect(
      await replacementDb.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('POS-027 premium auto-upload retry restores offline sale once and retains 30 daily points (2..31) plus current data', () async {
    var now = DateTime.utc(2026, 12, 15, 10);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final gateway = SimulatedCloudGateway(online: true);
    final acct = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'prem@tindahan.ph',
      storeName: 'Premium Store',
    );

    // Day 1 baseline daily point.
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'd1', price: 1000))
          .exactAmount(),
    );
    final day1Meta = await store.autoSyncIfEligible(
      gateway,
      recordDailyPoint: true,
    );
    expect(day1Meta, isNotNull);

    // Go offline, record a sale, reconnect, interrupt first auto-upload, retry.
    gateway.online = false;
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'offline-sale', price: 2500))
          .exactAmount(),
    );
    gateway.online = true;
    gateway.failNextUpload = true;
    await expectLater(
      store.autoSyncIfEligible(gateway),
      throwsA(BackupConflict.offlineUnavailable),
    );
    expect((await store.getRecoveryState()).pendingCount, 1);

    final retried = await store.autoSyncIfEligible(gateway);
    expect(retried, isNotNull);
    expect((await store.getRecoveryState()).pendingCount, 0);

    // Verify restored sale appears exactly once and earlier daily point remains available.
    final listAfterRetry = await store.listCloudBackups(gateway);
    expect(
      listAfterRetry.where((b) => b.backupKind == BackupKind.dailyPoint),
      hasLength(1),
    );
    expect(
      listAfterRetry.where((b) => b.backupKind == BackupKind.autoLatest),
      hasLength(1),
    );

    // Create 30 more daily points (total 31 days) plus same-day uploads.
    for (var day = 2; day <= 31; day++) {
      now = DateTime.utc(2026, 12, 15, 10).add(Duration(days: day - 1));
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'd$day', price: 500))
            .exactAmount(),
      );
      await store.autoSyncIfEligible(gateway, recordDailyPoint: true);
    }
    // Several same-day transaction uploads on day 31 (no extra daily points).
    for (var extra = 1; extra <= 3; extra++) {
      now = now.add(const Duration(minutes: 10));
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'extra-$extra', price: 700))
            .exactAmount(),
      );
      await store.autoSyncIfEligible(gateway, recordDailyPoint: false);
    }

    final allBackups = await store.listCloudBackups(gateway);
    final dailyPoints =
        allBackups.where((b) => b.backupKind == BackupKind.dailyPoint).toList()
          ..sort((a, b) => a.dayKey!.compareTo(b.dayKey!));
    expect(dailyPoints, hasLength(30));
    // Point 1 (2026-12-15) was pruned; points 2 (2026-12-16) through 31 (2027-01-14) remain.
    expect(dailyPoints.first.dayKey, '2026-12-16');
    expect(dailyPoints.last.dayKey, '2027-01-14');
    // Latest current data is also present alongside the 30 daily points.
    final latestMeta = allBackups.firstWhere(
      (b) => b.backupKind == BackupKind.autoLatest,
    );
    expect(latestMeta.throughSeq, (await store.getRecoveryState()).highestSeq);
    expect(acct.ownerId, latestMeta.ownerId);
  });

  test('POS-028 setup trial, profile edit immutability, offline grace, checkout during expiry, and 30-day paid backup transition', () async {
    var now = DateTime.utc(2026, 12, 15, 8);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final gateway = SimulatedCloudGateway(online: true);

    // 1. Register with unfinished setup -> trial has NOT started.
    await store.registerOnlineAccount(
      gateway: gateway,
      email: 'trial@tindahan.ph',
      storeName: 'Aling Nena',
      completeSetup: false,
    );
    final beforeSetup = await store.getPlanEntitlement(isOnline: true);
    expect(beforeSetup.status, PlanStatus.setupIncomplete);
    expect(beforeSetup.record.hasTrialStarted, isFalse);

    // 2. Complete setup without any sale -> 60-day trial starts.
    final afterSetup = await store.completeStoreSetup(gateway: gateway);
    expect(afterSetup.status, PlanStatus.trialActive);
    expect(afterSetup.isPremium, isTrue);
    final originalTrialStart = afterSetup.record.trialStartsAt!;

    // 3. Restart and edit store profile -> trial start date does NOT reset.
    now = now.add(const Duration(days: 5));
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final renamed = await store.updateStoreProfile(
      storeName: 'Aling Nena Sari-Sari',
      gateway: gateway,
    );
    expect(renamed.storeName, 'Aling Nena Sari-Sari');
    expect(
      (await store.getPlanEntitlement()).record.trialStartsAt,
      originalTrialStart,
    );

    // 4. Seed a customer debt and paid subscription expiring on day 90.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Mang Bert'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 10000),
    );
    final paidEnd = DateTime.utc(2026, 12, 15, 8).add(const Duration(days: 90));
    await store.applyPaidSubscription(paidExpiresAt: paidEnd, gateway: gateway);
    // Save two daily backup points while paid is active.
    now = paidEnd.subtract(const Duration(days: 2));
    await store.autoSyncIfEligible(gateway, recordDailyPoint: true);
    now = paidEnd.subtract(const Duration(days: 1));
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'paid-sale', price: 2000))
          .exactAmount(),
    );
    await store.autoSyncIfEligible(gateway, recordDailyPoint: true);

    // 5. Offline expiry just before 7-day grace ends -> Premium; after 7 days -> Free.
    now = paidEnd.add(const Duration(days: 6, hours: 23));
    expect((await store.getPlanEntitlement(isOnline: false)).isPremium, isTrue);

    // Reconnect during grace with confirmed expiry -> Free immediately.
    final syncedExpired = await store.syncPlanWithCloud(gateway);
    expect(syncedExpired.status, PlanStatus.paidExpired);
    expect(syncedExpired.isPremium, isFalse);

    // 6. Expiry during checkout still completes sale once; free actions all work.
    final saleResult = await store.save(ids.v4(), sale);
    expect(saleResult.total, 4500);
    await store.addProduct(
      const NewProductInput(name: 'Salt', price: 1000, tracked: false),
    );
    await store.addCustomer(const NewCustomerInput(nickname: 'Ate Glo'));
    final rep = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 5000),
    );
    expect(rep.remainingBalance, 5000);

    // 7. 30-day paid backup transition (independent of 7-day grace):
    // At day 29 after paid expiry, older daily versions are still restorable.
    now = paidEnd.add(const Duration(days: 29, hours: 23));
    final beforeTransitionEnd = await store.listCloudBackups(gateway);
    expect(
      beforeTransitionEnd
          .where((b) => b.backupKind == BackupKind.dailyPoint)
          .length,
      greaterThanOrEqualTo(2),
    );

    // At day 30 after paid expiry, older daily points are pruned, keeping only
    // the latest successful backup while local SQLite history stays intact.
    now = paidEnd.add(const Duration(days: 30, minutes: 1));
    final afterTransitionEnd = await store.listCloudBackups(gateway);
    expect(afterTransitionEnd, hasLength(1));
    expect(afterTransitionEnd.single.backupKind, isNot(BackupKind.dailyPoint));
    expect(
      (await store.listFinancialHistory()).length,
      greaterThanOrEqualTo(2),
    );

    // Free manual cloud backup still works after downgrade.
    final freeManual = await store.backupNow(gateway);
    expect(freeManual.backupKind, BackupKind.freeLatest);
  });

  test('POS-027 premium auto-upload retry restores offline sale once and retains 30 daily points (2..31) plus current data', () async {
    var now = DateTime.utc(2026, 12, 15, 10);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final gateway = SimulatedCloudGateway(online: true);
    final acct = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'prem@tindahan.ph',
      storeName: 'Premium Store',
    );

    // Day 1 baseline daily point.
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'd1', price: 1000))
          .exactAmount(),
    );
    final day1Meta = await store.autoSyncIfEligible(
      gateway,
      recordDailyPoint: true,
    );
    expect(day1Meta, isNotNull);

    // Go offline, record a sale, reconnect, interrupt first auto-upload, retry.
    gateway.online = false;
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'offline-sale', price: 2500))
          .exactAmount(),
    );
    gateway.online = true;
    gateway.failNextUpload = true;
    await expectLater(
      store.autoSyncIfEligible(gateway),
      throwsA(BackupConflict.offlineUnavailable),
    );
    expect((await store.getRecoveryState()).pendingCount, 1);

    final retried = await store.autoSyncIfEligible(gateway);
    expect(retried, isNotNull);
    expect((await store.getRecoveryState()).pendingCount, 0);

    // Verify restored sale appears exactly once and earlier daily point remains available.
    final listAfterRetry = await store.listCloudBackups(gateway);
    expect(
      listAfterRetry.where((b) => b.backupKind == BackupKind.dailyPoint),
      hasLength(1),
    );
    expect(
      listAfterRetry.where((b) => b.backupKind == BackupKind.autoLatest),
      hasLength(1),
    );

    // Create 30 more daily points (total 31 days) plus same-day uploads.
    for (var day = 2; day <= 31; day++) {
      now = DateTime.utc(2026, 12, 15, 10).add(Duration(days: day - 1));
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'd$day', price: 500))
            .exactAmount(),
      );
      await store.autoSyncIfEligible(gateway, recordDailyPoint: true);
    }
    // Several same-day transaction uploads on day 31 (no extra daily points).
    for (var extra = 1; extra <= 3; extra++) {
      now = now.add(const Duration(minutes: 10));
      await store.save(
        ids.v4(),
        Sale.empty()
            .adjustQuick(QuickSaleLine(id: 'extra-$extra', price: 700))
            .exactAmount(),
      );
      await store.autoSyncIfEligible(gateway, recordDailyPoint: false);
    }

    final allBackups = await store.listCloudBackups(gateway);
    final dailyPoints =
        allBackups.where((b) => b.backupKind == BackupKind.dailyPoint).toList()
          ..sort((a, b) => a.dayKey!.compareTo(b.dayKey!));
    expect(dailyPoints, hasLength(30));
    // Point 1 (2026-12-15) was pruned; points 2 (2026-12-16) through 31 (2027-01-14) remain.
    expect(dailyPoints.first.dayKey, '2026-12-16');
    expect(dailyPoints.last.dayKey, '2027-01-14');
    // Latest current data is also present alongside the 30 daily points.
    final latestMeta = allBackups.firstWhere(
      (b) => b.backupKind == BackupKind.autoLatest,
    );
    expect(latestMeta.throughSeq, (await store.getRecoveryState()).highestSeq);
    expect(acct.ownerId, latestMeta.ownerId);
  });

  test('POS-028 setup trial, profile edit immutability, offline grace, checkout during expiry, and 30-day paid backup transition', () async {
    var now = DateTime.utc(2026, 12, 15, 8);
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final gateway = SimulatedCloudGateway(online: true);

    // 1. Register with unfinished setup -> trial has NOT started.
    await store.registerOnlineAccount(
      gateway: gateway,
      email: 'trial@tindahan.ph',
      storeName: 'Aling Nena',
      completeSetup: false,
    );
    final beforeSetup = await store.getPlanEntitlement(isOnline: true);
    expect(beforeSetup.status, PlanStatus.setupIncomplete);
    expect(beforeSetup.record.hasTrialStarted, isFalse);

    // 2. Complete setup without any sale -> 60-day trial starts.
    final afterSetup = await store.completeStoreSetup(gateway: gateway);
    expect(afterSetup.status, PlanStatus.trialActive);
    expect(afterSetup.isPremium, isTrue);
    final originalTrialStart = afterSetup.record.trialStartsAt!;

    // 3. Restart and edit store profile -> trial start date does NOT reset.
    now = now.add(const Duration(days: 5));
    await store.close();
    store = LocalSales(getDb(), clock: () => now);
    final renamed = await store.updateStoreProfile(
      storeName: 'Aling Nena Sari-Sari',
      gateway: gateway,
    );
    expect(renamed.storeName, 'Aling Nena Sari-Sari');
    expect(
      (await store.getPlanEntitlement()).record.trialStartsAt,
      originalTrialStart,
    );

    // 4. Seed a customer debt and paid subscription expiring on day 90.
    final suki = await store.addCustomer(
      const NewCustomerInput(nickname: 'Mang Bert'),
    );
    await store.recordOpeningBalance(
      OpeningBalanceInput(customerId: suki.id, amount: 10000),
    );
    final paidEnd = DateTime.utc(2026, 12, 15, 8).add(const Duration(days: 90));
    await store.applyPaidSubscription(paidExpiresAt: paidEnd, gateway: gateway);
    // Save two daily backup points while paid is active.
    now = paidEnd.subtract(const Duration(days: 2));
    await store.autoSyncIfEligible(gateway, recordDailyPoint: true);
    now = paidEnd.subtract(const Duration(days: 1));
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjustQuick(const QuickSaleLine(id: 'paid-sale', price: 2000))
          .exactAmount(),
    );
    await store.autoSyncIfEligible(gateway, recordDailyPoint: true);

    // 5. Offline expiry just before 7-day grace ends -> Premium; after 7 days -> Free.
    now = paidEnd.add(const Duration(days: 6, hours: 23));
    expect((await store.getPlanEntitlement(isOnline: false)).isPremium, isTrue);

    // Reconnect during grace with confirmed expiry -> Free immediately.
    final syncedExpired = await store.syncPlanWithCloud(gateway);
    expect(syncedExpired.status, PlanStatus.paidExpired);
    expect(syncedExpired.isPremium, isFalse);

    // 6. Expiry during checkout still completes sale once; free actions all work.
    final saleResult = await store.save(ids.v4(), sale);
    expect(saleResult.total, 4500);
    await store.addProduct(
      const NewProductInput(name: 'Salt', price: 1000, tracked: false),
    );
    await store.addCustomer(const NewCustomerInput(nickname: 'Ate Glo'));
    final rep = await store.recordRepayment(
      RepaymentInput(customerId: suki.id, method: 'cash', received: 5000),
    );
    expect(rep.remainingBalance, 5000);

    // 7. 30-day paid backup transition (independent of 7-day grace):
    // At day 29 after paid expiry, older daily versions are still restorable.
    now = paidEnd.add(const Duration(days: 29, hours: 23));
    final beforeTransitionEnd = await store.listCloudBackups(gateway);
    expect(
      beforeTransitionEnd
          .where((b) => b.backupKind == BackupKind.dailyPoint)
          .length,
      greaterThanOrEqualTo(2),
    );

    // At day 30 after paid expiry, older daily points are pruned, keeping only
    // the latest successful backup while local SQLite history stays intact.
    now = paidEnd.add(const Duration(days: 30, minutes: 1));
    final afterTransitionEnd = await store.listCloudBackups(gateway);
    expect(afterTransitionEnd, hasLength(1));
    expect(afterTransitionEnd.single.backupKind, isNot(BackupKind.dailyPoint));
    expect(
      (await store.listFinancialHistory()).length,
      greaterThanOrEqualTo(2),
    );

    // Free manual cloud backup still works after downgrade.
    final freeManual = await store.backupNow(gateway);
    expect(freeManual.backupKind, BackupKind.freeLatest);
  });

  test('Production seed starts with empty catalog and deleteAccount clears cloud & local binding', () async {
    final prodDb = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final prodStore = LocalSales(prodDb);
    addTearDown(prodStore.close);

    expect(await prodStore.listProducts(), isEmpty);

    final gateway = SimulatedCloudGateway(online: true);
    await prodStore.registerOnlineAccount(
      gateway: gateway,
      email: 'prod@saripos.ph',
      storeName: 'Tindahan ni Juan',
      ownerName: 'Juan',
      password: 'password123',
    );
    await prodStore.backupNow(gateway);

    // Offline account deletion must fail closed.
    gateway.online = false;
    await expectLater(
      prodStore.deleteAccount(gateway: gateway),
      throwsA(BackupConflict.offlineUnavailable),
    );
    expect(await prodStore.getAccountBinding(), isNotNull);

    // Online account deletion clears cloud and local binding.
    gateway.online = true;
    await prodStore.deleteAccount(gateway: gateway);
    expect(await prodStore.getAccountBinding(), isNull);
    await expectLater(
      gateway.signInOnline(email: 'prod@saripos.ph', password: 'password123'),
      throwsA(BackupConflict.unauthorizedAccount),
    );
  });

  test('buildAnalytics aggregates sales trend, peak hours, period delta, top sellers, slow movers, and excludes voided sales', () async {
    var now = DateTime.utc(2026, 12, 15, 0, 30); // 2026-12-15 08:30 PHT
    final analyticsDb = StoreDatabase(NativeDatabase.memory());
    final analyticsStore = LocalSales(analyticsDb, clock: () => now);
    addTearDown(analyticsStore.close);

    final coffee = (await analyticsStore.listProducts()).firstWhere(
      (p) => p.name == 'Coffee',
    );
    final soap = (await analyticsStore.listProducts()).firstWhere(
      (p) => p.name == 'Soap',
    );
    final sugar = await analyticsStore.addProduct(
      const NewProductInput(
        name: 'Sugar',
        price: 5000,
        tracked: true,
        openingStock: 2,
        lowStockThreshold: 5,
        category: 'Pantry',
      ),
    );

    // Previous day (2026-12-15, 08:30 PHT): 1 Coffee (₱13)
    await analyticsStore.save(
      ids.v4(),
      Sale.empty().adjust(catalog.first).exactAmount(),
    );

    // Current day (2026-12-16, 09:15 PHT): 2 Coffee (₱26) + 1 Soap (₱19) = ₱45 cash
    now = DateTime.utc(2026, 12, 16, 1, 15);
    await analyticsStore.save(
      ids.v4(),
      Sale.empty()
          .adjust(catalog.first)
          .adjust(catalog.first)
          .adjust(catalog[1])
          .exactAmount(),
    );

    // Voided sale on 2026-12-16 must be excluded from analytics.
    final voidSaleId = ids.v4();
    await analyticsStore.save(
      voidSaleId,
      Sale.empty().adjust(catalog[1]).exactAmount(),
    );
    await analyticsStore.voidSale(
      VoidSaleInput(
        saleOperationId: voidSaleId,
        reason: VoidSaleReason.customerCancelled,
      ),
    );

    final analytics = await analyticsStore.buildAnalytics(
      const ReportDateRange(
        startDate: '2026-12-16',
        endDate: '2026-12-16',
        preset: ReportPreset.today,
      ),
      isPremium: true,
    );

    expect(analytics.saleCount, 1);
    expect(analytics.salesTotal, 4500);
    expect(analytics.previousSalesTotal, 1300);
    expect(analytics.previousSaleCount, 1);
    expect(analytics.salesDeltaPercent, greaterThan(200));
    expect(analytics.dailyTrend.length, 1);
    expect(analytics.dailyTrend.single.salesTotal, 4500);
    expect(analytics.peakHour?.hour, 9);
    expect(analytics.paymentMix.single.method, 'cash');
    expect(analytics.productPerformance.first.productId, coffee.id);
    expect(analytics.productPerformance.first.piecesSold, 2);
    expect(analytics.productPerformance[1].productId, soap.id);
    expect(analytics.slowMovers.any((s) => s.productId == sugar.id), isTrue);
    expect(
      analytics.restockPriority.any((r) => r.productId == sugar.id),
      isTrue,
    );
  });

  test('addProduct with optional unitCost initializes opening inventory value and gross profit without inventing zero cost when blank', () async {
    final priced = await store.addProduct(
      const NewProductInput(
        name: 'Milk',
        price: 1500,
        unitCost: 1000,
        tracked: true,
        openingStock: 10,
        imageKey: 'file:/tmp/milk.jpg',
      ),
    );
    expect(priced.inventoryValue, 10000);
    expect(priced.movingAverageCost, 1000);
    expect(priced.imageKey, 'file:/tmp/milk.jpg');

    final noCost = await store.addProduct(
      const NewProductInput(
        name: 'Salt',
        price: 1000,
        tracked: true,
        openingStock: 5,
      ),
    );
    expect(noCost.inventoryValue, isNull);
    expect(noCost.movingAverageCost, isNull);

    // Selling 2 Milk @ ₱15 (cost ₱10 each) immediately records ₱10 gross profit.
    await store.save(
      ids.v4(),
      Sale.empty()
          .adjust(priced.toSaleProduct())
          .adjust(priced.toSaleProduct())
          .exactAmount(),
    );
    final summary = await store.dailySummary();
    expect(summary.salesTotal, 3000);
    expect(summary.knownProfit, 1000);
    expect(summary.unknownCostSales, 0);
  });

  test('product category management supports starter defaults, add, rename (updates products), and delete (clears product category safely)', () async {
    // 1. Starter defaults are available immediately.
    var categories = await store.listProductCategories();
    expect(categories.map((c) => c.name), contains('Drinks'));

    // 2. Add a custom category with a custom color and assign a product to it.
    await store.addProductCategory('Frozen', colorKey: 'sky');
    final ice = await store.addProduct(
      const NewProductInput(
        name: 'Ice Candy',
        price: 500,
        tracked: false,
        category: 'Frozen',
      ),
    );
    categories = await store.listProductCategories();
    final frozenCat = categories.firstWhere((c) => c.name == 'Frozen');
    expect(frozenCat.productCount, 1);
    expect(frozenCat.colorKey, 'sky');

    // 3. Rename updates existing product's category and color atomically.
    await store.renameProductCategory(
      'Frozen',
      'Cold Treats',
      colorKey: 'violet',
    );
    final afterRename = (await store.listProducts()).firstWhere(
      (p) => p.id == ice.id,
    );
    expect(afterRename.category, 'Cold Treats');
    categories = await store.listProductCategories();
    expect(
      categories.firstWhere((c) => c.name == 'Cold Treats').colorKey,
      'violet',
    );

    // 4. Delete clears category on affected products without deleting the product.
    final affected = await store.deleteProductCategory('Cold Treats');
    expect(affected, 1);
    final afterDelete = (await store.listProducts()).firstWhere(
      (p) => p.id == ice.id,
    );
    expect(afterDelete.category, isNull);
    categories = await store.listProductCategories();
    expect(categories.any((c) => c.name == 'Cold Treats'), isFalse);
  });

  test('updateProduct updates catalog attributes and enforces duplicate name/barcode conflicts', () async {
    final prod = await store.addProduct(
      const NewProductInput(
        name: 'Sardines',
        price: 2500,
        tracked: true,
        openingStock: 10,
        category: 'Canned Goods',
        barcode: '480111',
      ),
    );
    await store.addProduct(
      const NewProductInput(
        name: 'Tuna',
        price: 3500,
        tracked: false,
        barcode: '480222',
      ),
    );

    final updated = await store.updateProduct(
      prod.id,
      const UpdateProductInput(
        name: 'Mega Sardines',
        category: 'Canned Goods',
        favorite: true,
        imageKey: 'canned',
        lowStockThreshold: 4,
        barcode: '480333',
      ),
    );
    expect(updated.name, 'Mega Sardines');
    expect(updated.favorite, isTrue);
    expect(updated.imageKey, 'canned');
    expect(updated.lowStockThreshold, 4);
    expect(updated.barcode, '480333');
    expect(updated.available, 10);

    await expectLater(
      () =>
          store.updateProduct(prod.id, const UpdateProductInput(name: 'Tuna')),
      throwsA(ProductConflict.duplicateName),
    );
    await expectLater(
      () => store.updateProduct(
        prod.id,
        const UpdateProductInput(name: 'Mega Sardines', barcode: '480222'),
      ),
      throwsA(ProductConflict.duplicateBarcode),
    );
  });

  test('AUD-001 & AUD-007: returns deduct COGS/profit/analytics accurately and untracked returns skip stock_moves', () async {
    final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 18, 2, 0); // 10:00 PHT
    final store = LocalSales(db, clock: () => now);
    addTearDown(store.close);

    final tracked = await store.addProduct(
      const NewProductInput(
        name: 'Tracked Coffee',
        price: 10000,
        tracked: true,
        openingStock: 5,
        unitCost: 7000,
      ),
    );
    final untracked = await store.addProduct(
      const NewProductInput(
        name: 'Untracked Candy',
        price: 5000,
        tracked: false,
      ),
    );

    // 1. Sell 1 tracked item (₱100 rev, ₱70 cost -> ₱30 profit) and return resalable.
    final s1Id = ids.v4();
    await store.save(
      s1Id,
      Sale.empty().adjust(tracked.toSaleProduct()).exactAmount(),
    );
    final d1 = (await store.getSaleDetail(s1Id))!;
    await store.returnSale(
      ReturnSaleInput(
        saleOperationId: s1Id,
        lines: [
          ReturnLineInput(
            saleLineId: d1.lines.single.id,
            quantity: 1,
            reason: ReturnItemReason.customerChangedMind,
            resalable: true,
          ),
        ],
      ),
    );
    const today = ReportDateRange(
      preset: ReportPreset.today,
      startDate: '2026-12-18',
      endDate: '2026-12-18',
    );
    final rep1 = await store.buildReport(today, isPremium: true);
    final sum1 = await store.dailySummary();
    final ana1 = await store.buildAnalytics(today, isPremium: true);
    expect(rep1.salesTotal, 0);
    expect(rep1.knownCogs, 0);
    expect(rep1.knownGrossProfit, 0);
    expect(rep1.productSales, isEmpty);
    expect(sum1.salesTotal, 0);
    expect(sum1.knownProfit, 0);
    expect(ana1.salesTotal, 0);
    expect(ana1.knownProfit, 0);
    expect(ana1.productPerformance, isEmpty);

    // 2. Sell 1 tracked item (₱100 rev, ₱70 cost) and return DAMAGED -> ₱0 sales, ₱70 COGS, -₱70 gross profit.
    final s2Id = ids.v4();
    await store.save(
      s2Id,
      Sale.empty().adjust(tracked.toSaleProduct()).exactAmount(),
    );
    final d2 = (await store.getSaleDetail(s2Id))!;
    await store.returnSale(
      ReturnSaleInput(
        saleOperationId: s2Id,
        lines: [
          ReturnLineInput(
            saleLineId: d2.lines.single.id,
            quantity: 1,
            reason: ReturnItemReason.damaged,
            resalable: false,
          ),
        ],
      ),
    );
    final rep2 = await store.buildReport(today, isPremium: true);
    expect(rep2.salesTotal, 0);
    expect(rep2.knownCogs, 7000);
    expect(rep2.knownGrossProfit, -7000);

    // 3. Sell 1 untracked item (₱50 unknown cost) and return resalable -> 0 stock_moves & 0 unknownCostSales.
    final s3Id = ids.v4();
    await store.save(
      s3Id,
      Sale.empty().adjust(untracked.toSaleProduct()).exactAmount(),
    );
    final d3 = (await store.getSaleDetail(s3Id))!;
    await store.returnSale(
      ReturnSaleInput(
        saleOperationId: s3Id,
        lines: [
          ReturnLineInput(
            saleLineId: d3.lines.single.id,
            quantity: 1,
            reason: ReturnItemReason.wrongItem,
            resalable: true,
          ),
        ],
      ),
    );
    final untrackedMoves = await db
        .customSelect(
          "SELECT COUNT(*) AS c FROM stock_moves WHERE product_id = '${untracked.id}'",
        )
        .getSingle();
    expect(untrackedMoves.read<int>('c'), 0);
    final rep3 = await store.buildReport(today, isPremium: true);
    expect(rep3.unknownCostSales, 0);
  });

  test('AUD-006, AUD-008 & AUD-011: signOut wipes local tables, idle autoSync skips duplicate upload, restore blocks SQLi columns', () async {
    final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 18, 2, 0); // 10:00 PHT
    final store = LocalSales(db, clock: () => now);
    addTearDown(store.close);

    final gateway = SimulatedCloudGateway(online: true);
    final binding = await store.registerOnlineAccount(
      gateway: gateway,
      email: 'audit@saripos.ph',
      storeName: 'Audit Store',
      password: 'Password123',
    );
    await store.completeStoreSetup(gateway: gateway);
    await store.addProduct(
      const NewProductInput(name: 'Sardines', price: 2500, tracked: false),
    );

    // AUD-008: First autoSync uploads; second idle autoSync on same PHT day returns null.
    final firstSync = await store.autoSyncIfEligible(
      gateway,
      recordDailyPoint: true,
    );
    expect(firstSync, isNotNull);
    final idleSync = await store.autoSyncIfEligible(
      gateway,
      recordDailyPoint: true,
    );
    expect(idleSync, isNull);

    // AUD-011: Crafted snapshot with malicious column name rejected even with valid SHA-256.
    final maliciousTables = <String, List<Map<String, Object?>>>{
      'stores': [
        {
          'id) VALUES (1); DROP TABLE stores; --': 'x',
          'singleton': 1,
          'name': 'evil',
        },
      ],
    };
    final malicious = StoreSnapshot(
      versionId: 'v-evil',
      ownerId: binding.ownerId,
      storeId: binding.storeId,
      schemaVersion: db.schemaVersion,
      throughSeq: 1,
      createdAt: now.millisecondsSinceEpoch,
      tables: maliciousTables,
      manifestHash: StoreSnapshot.computeManifestHash(
        schemaVersion: db.schemaVersion,
        throughSeq: 1,
        tables: maliciousTables,
      ),
    );
    await expectLater(
      () => store.restoreFromPayload(
        malicious.toJsonString(),
        expectedOwnerId: binding.ownerId,
      ),
      throwsA(BackupConflict.invalidSnapshotFormat),
    );

    // AUD-006: signOutAccount wipes all local business tables & app_settings while preserving stores singleton.
    await store.signOutAccount(gateway: gateway);
    expect(await store.getAccountBinding(), isNull);
    expect(await store.listProducts(), isEmpty);
    final settingsCount = await db
        .customSelect('SELECT COUNT(*) AS c FROM app_settings')
        .getSingle();
    expect(settingsCount.read<int>('c'), 0);
    final storesCount = await db
        .customSelect('SELECT COUNT(*) AS c FROM stores')
        .getSingle();
    expect(storesCount.read<int>('c'), 1);
  });

  test('AUD-022 & AUD-023: custom categories/colors survive cloud restore and opening unitCost persists in latestPieceCost', () async {
    final db1 = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 18, 2, 0);
    final store1 = LocalSales(db1, clock: () => now);
    addTearDown(store1.close);

    final gateway = SimulatedCloudGateway(online: true);
    await store1.registerOnlineAccount(
      gateway: gateway,
      email: 'cat@saripos.ph',
      storeName: 'Cat Store',
      password: 'Password123',
    );
    await store1.addProductCategory('Frozen Goods', colorKey: 'violet');
    final prod = await store1.addProduct(
      const NewProductInput(
        name: 'Hotdog',
        price: 1800,
        tracked: true,
        openingStock: 4,
        unitCost: 1000,
        category: 'Frozen Goods',
      ),
    );
    // Opening unitCost must persist in latestPieceCost after reload.
    final reloaded = (await store1.listProducts()).singleWhere(
      (p) => p.id == prod.id,
    );
    expect(reloaded.latestPieceCost, 1000);

    await store1.backupNow(gateway);

    // Restore onto a fresh database and verify custom category + color survived.
    final db2 = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final store2 = LocalSales(db2, clock: () => now);
    addTearDown(store2.close);
    await store2.restoreFromCloud(
      gateway: gateway,
      email: 'cat@saripos.ph',
      password: 'Password123',
    );
    final cats = await store2.listProductCategories();
    final frozen = cats.where((c) => c.name == 'Frozen Goods').firstOrNull;
    expect(frozen, isNotNull);
    expect(frozen!.colorKey, 'violet');
  });

  test('dailySummary separates out-of-stock from low-stock and populates latest receipt metadata', () async {
    final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
    final now = DateTime.utc(2026, 12, 28, 6, 30); // 2:30 PM Manila
    final store = LocalSales(db, clock: () => now);
    addTearDown(store.close);

    // Out-of-stock tracked item with NO threshold configured must still count as outOfStockCount.
    await store.addProduct(
      const NewProductInput(
        name: 'Sugar Pack',
        price: 4500,
        tracked: true,
        openingStock: 0,
      ),
    );
    // Low-stock positive tracked item.
    final coffee = await store.addProduct(
      const NewProductInput(
        name: 'Coffee Sachet',
        price: 1500,
        unitCost: 1000,
        tracked: true,
        openingStock: 3,
        lowStockThreshold: 5,
      ),
    );
    // Healthy tracked item.
    await store.addProduct(
      const NewProductInput(
        name: 'Bath Soap',
        price: 2500,
        tracked: true,
        openingStock: 10,
        lowStockThreshold: 3,
      ),
    );

    final sale = Sale.empty().adjust(coffee.toSaleProduct()).enter('50');
    await store.save('dash-meta-sale-1', sale);

    final summary = await store.dailySummary();
    expect(summary.outOfStockCount, 1);
    expect(summary.lowStockCount, 1);
    expect(summary.inventoryAttentionCount, 2);
    expect(summary.lastReceipt, isNotNull);
    expect(summary.lastReceiptMethod, 'cash');
    expect(summary.lastReceiptBusinessDate, '2026-12-28');
    expect(summary.lastReceiptRecordedAt, now.millisecondsSinceEpoch);
    expect(summary.lastReceipt!.received, 5000);
    expect(summary.lastReceipt!.change, 3500);
  });

  test(
    'dailySummary separates out-of-stock from low-stock and populates latest receipt metadata',
    () async {
      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 28, 6, 30); // 2:30 PM Manila
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      // Out-of-stock tracked item with NO threshold configured must still count as outOfStockCount.
      await store.addProduct(
        const NewProductInput(
          name: 'Sugar Pack',
          price: 4500,
          tracked: true,
          openingStock: 0,
        ),
      );
      // Low-stock positive tracked item.
      final coffee = await store.addProduct(
        const NewProductInput(
          name: 'Coffee Sachet',
          price: 1500,
          unitCost: 1000,
          tracked: true,
          openingStock: 3,
          lowStockThreshold: 5,
        ),
      );
      // Healthy tracked item.
      await store.addProduct(
        const NewProductInput(
          name: 'Bath Soap',
          price: 2500,
          tracked: true,
          openingStock: 10,
          lowStockThreshold: 3,
        ),
      );

      final sale = Sale.empty()
          .adjust(coffee.toSaleProduct())
          .enter('50');
      await store.save('dash-meta-sale-1', sale);

      final summary = await store.dailySummary();
      expect(summary.outOfStockCount, 1);
      expect(summary.lowStockCount, 1);
      expect(summary.inventoryAttentionCount, 2);
      expect(summary.lastReceipt, isNotNull);
      expect(summary.lastReceiptMethod, 'cash');
      expect(summary.lastReceiptBusinessDate, '2026-12-28');
      expect(summary.lastReceiptRecordedAt, now.millisecondsSinceEpoch);
      expect(summary.lastReceipt!.received, 5000);
      expect(summary.lastReceipt!.change, 3500);
    },
  );
}

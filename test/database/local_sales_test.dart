import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/application/sale_store.dart';
import 'package:sari_pos/features/checkout/data/catalog.dart';
import 'package:sari_pos/features/checkout/domain/quick_sale.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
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
      await store.db.customStatement('PRAGMA user_version=4');
      await store.close();
      store = LocalSales(getDb());
      await expectLater(store.latest(), throwsStateError);
      final check = sqlite3.open(
        '${dir.path}/test.sqlite',
        mode: OpenMode.readOnly,
      );
      try {
        expect(check.userVersion, 4);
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

  test(
    'POS-006 quick sale persists optional name/cost without inventing zero cost',
    () async {
      const knownQuick = QuickSaleLine(
        id: 'q-known',
        price: 25000,
        name: 'Bread',
        cost: 19500,
      );
      const unknownQuick = QuickSaleLine(
        id: 'q-unknown',
        price: 20000,
      );
      final quickSale = Sale.empty()
          .adjustQuick(knownQuick)
          .adjustQuick(unknownQuick)
          .enter('500');

      final receipt = await store.save(id, quickSale);
      expect(receipt.total, 45000);
      expect(receipt.change, 5000);

      await store.close();
      store = LocalSales(
        getDb(),
        clock: () => DateTime.utc(2026, 12, 15, 16),
      );

      final db = store.db;
      final savedLines = await db.select(db.saleLines).get();
      expect(savedLines.length, 2);
      expect(savedLines.every((l) => l.unitId == null && l.productId == null), isTrue);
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
    },
  );
}

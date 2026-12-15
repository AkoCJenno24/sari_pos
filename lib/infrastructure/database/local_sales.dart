import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../features/catalog/application/store_workspace.dart';
import '../../features/catalog/domain/product.dart';
import '../../features/checkout/application/sale_store.dart';
import '../../features/checkout/domain/sale.dart';
import '../../features/dashboard/domain/daily_summary.dart';
import 'database.dart' hide Product, Sale;

class LocalSales implements SaleStore, StoreWorkspace {
  LocalSales(this.db, {this.clock = DateTime.now});
  final StoreDatabase db;
  final DateTime Function() clock;

  @override
  Future<void> close() => db.close();

  @override
  Future<SavedReceipt?> latest() async {
    final r = await db.latestReceipt().getSingleOrNull();
    if (r == null) return null;
    return (
      id: r.id,
      sequence: r.seq,
      total: r.total,
      received: r.received,
      change: r.changeGiven,
    );
  }

  @override
  Future<List<StoreProduct>> listProducts() async {
    final rows = await db.catalogRows().get();
    return [
      for (final row in rows)
        StoreProduct(
          id: row.productId,
          unitId: row.id,
          name: row.name,
          price: row.price,
          tracked: row.tracked == 1,
          available: row.tracked == 1 ? (row.available ?? 0) : null,
          category: row.category,
          favorite: row.favorite == 1,
          imageKey: row.imageKey,
          lowStockThreshold: row.lowStockThreshold,
          barcode: row.barcode,
        ),
    ];
  }

  @override
  Future<StoreProduct> addProduct(NewProductInput input) async {
    final name = input.name.trim();
    if (name.isEmpty || input.price <= 0) {
      throw ArgumentError('Invalid product name or price');
    }
    if (input.tracked &&
        (input.openingStock == null || input.openingStock! < 0)) {
      throw ArgumentError('Tracked products require an opening stock count');
    }
    if (input.lowStockThreshold != null && input.lowStockThreshold! < 0) {
      throw ArgumentError('Invalid low stock threshold');
    }

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final existing = await db.catalogRows().get();
      final lower = name.toLowerCase();
      for (final row in existing) {
        if (row.name.trim().toLowerCase() == lower) {
          throw ProductConflict.duplicateName;
        }
        if (input.barcode != null && row.barcode == input.barcode) {
          throw ProductConflict.duplicateBarcode;
        }
      }

      final productId = ids.v4();
      final baseUnitId = ids.v4();
      await db.customStatement(
        'INSERT INTO products (id, name, tracked, category, favorite, image_key, low_stock_threshold) VALUES (?,?,?,?,?,?,?)',
        [
          productId,
          name,
          input.tracked ? 1 : 0,
          input.category,
          input.favorite ? 1 : 0,
          input.imageKey,
          input.tracked ? input.lowStockThreshold : null,
        ],
      );
      await db.customStatement(
        "INSERT INTO units (id, product_id, label, pieces_per_unit, price, barcode) VALUES (?,?,'piece',1,?,?)",
        [baseUnitId, productId, input.price, input.barcode],
      );

      if (input.tracked) {
        final now = clock().toUtc();
        final opId = ids.v4();
        final seq =
            (await db
                    .customSelect(
                      'SELECT COALESCE(MAX(seq), 0)+1 AS next FROM operations',
                    )
                    .getSingle())
                .read<int>('next');
        await db.customStatement(
          "INSERT INTO operations SELECT ?,id,?,'opening',?,?,? FROM stores",
          [
            opId,
            seq,
            now.millisecondsSinceEpoch,
            manilaDay(now),
            'opening:$productId',
          ],
        );
        await db.customStatement(
          'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, pieces_delta, value_delta) VALUES (?,?,?,NULL,?,NULL)',
          [ids.v4(), opId, productId, input.openingStock!],
        );
      }

      return StoreProduct(
        id: productId,
        unitId: baseUnitId,
        name: name,
        price: input.price,
        tracked: input.tracked,
        available: input.tracked ? input.openingStock : null,
        category: input.category,
        favorite: input.favorite,
        imageKey: input.imageKey,
        lowStockThreshold: input.tracked ? input.lowStockThreshold : null,
        barcode: input.barcode,
      );
    });
  }

  @override
  Future<DailySummary> dailySummary() async {
    final today = manilaDay(clock().toUtc());
    final salesRow = await db.dailySalesSummary(today).getSingle();
    final costRow = await db.dailyCostSummary(today).getSingle();
    final products = await listProducts();
    final receipt = await latest();
    return DailySummary(
      businessDate: today,
      saleCount: salesRow.saleCount,
      salesTotal: salesRow.salesTotal,
      knownProfit: costRow.knownProfit,
      unknownCostSales: costRow.unknownCostSales,
      cashMovement: salesRow.cashApplied,
      gcashTotal: salesRow.gcashTotal,
      mayaTotal: salesRow.mayaTotal,
      lowStockCount: products.where((p) => p.isLowStock).length,
      lastReceipt: receipt,
    );
  }

  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    if (id.isEmpty || !sale.canConfirm) {
      throw ArgumentError('Invalid cash sale');
    }
    final lines = sale.items.entries.toList();
    final quickLines = sale.quickItems.entries.toList();
    final cleanRef = sale.reference.trim();
    final refOrNull = sale.isWallet && cleanRef.isNotEmpty ? cleanRef : null;
    final digest = sha256
        .convert(
          utf8.encode(
            jsonEncode([
              sale.method.name,
              refOrNull,
              sale.walletVerified,
              sale.received,
              sale.total,
              for (final line in lines)
                [unitId(line.key.name), line.key.price, line.value],
              for (final q in quickLines)
                ['quick', q.key.name, q.key.price, q.key.cost, q.value],
            ]),
          ),
        )
        .toString();

    return db.transaction(() async {
      // Acquire the SQLite writer before reading the operation and stock snapshots.
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final prior = await (db.select(
        db.operations,
      )..where((o) => o.id.equals(id))).getSingleOrNull();
      if (prior != null) {
        if (prior.requestDigest != digest || prior.kind != 'sale') {
          throw SaleConflict.reusedId;
        }
        final p = await (db.select(
          db.payments,
        )..where((p) => p.id.equals(id))).getSingle();
        return (
          id: id,
          sequence: prior.seq,
          total: p.applied,
          received: p.received,
          change: p.changeGiven,
        );
      }

      final catalogRows = await db.catalogRows().get();
      final unitsById = {for (final u in catalogRows) u.id: u};
      final unitsByName = {
        for (final u in catalogRows)
          if (u.piecesPerUnit == 1) u.name: u,
      };
      CatalogRowsResult? resolveUnit(Product product) =>
          unitsById[unitId(product.name)] ?? unitsByName[product.name];

      for (final line in lines) {
        final u = resolveUnit(line.key);
        if (u == null ||
            u.price != line.key.price ||
            u.name != line.key.name ||
            u.piecesPerUnit != 1 ||
            u.label != 'piece') {
          throw SaleConflict.changedProduct;
        }
        if (u.tracked == 1 && (u.available ?? 0) < line.value) {
          throw SaleConflict.insufficientStock;
        }
      }
      final now = clock().toUtc();
      final seq =
          (await db
                  .customSelect(
                    'SELECT COALESCE(MAX(seq), 0)+1 AS next FROM operations',
                  )
                  .getSingle())
              .read<int>('next');
      await db.customStatement(
        "INSERT INTO operations SELECT ?,id,?,'sale',?,?,? FROM stores",
        [id, seq, now.millisecondsSinceEpoch, manilaDay(now), digest],
      );
      await db.customStatement('INSERT INTO sales VALUES (?,?)', [
        id,
        sale.total,
      ]);
      var total = 0;
      for (final (index, line) in lines.indexed) {
        final u = resolveUnit(line.key)!;
        final lineId = ids.v4();
        final revenue = line.value * u.price;
        total += revenue;
        await db.customStatement(
          'INSERT INTO sale_lines VALUES (?,?,?,?,?,?,?,?,?,?)',
          [
            lineId,
            id,
            index,
            u.id,
            u.productId,
            u.name,
            u.label,
            u.piecesPerUnit,
            line.value,
            u.price,
          ],
        );
        // The demo has no supplier prices. Never count missing cost as zero.
        await db.customStatement(
          "INSERT INTO cost_parts VALUES (?,?,1,?,?,NULL,'unknown')",
          [ids.v4(), lineId, line.value, revenue],
        );
        if (u.tracked == 1) {
          await db.customStatement(
            'INSERT INTO stock_moves VALUES (?,?,?,?,?,NULL)',
            [ids.v4(), id, u.productId, lineId, -line.value],
          );
        }
      }
      for (final (qIndex, entry) in quickLines.indexed) {
        final q = entry.key;
        final qty = entry.value;
        final lineId = ids.v4();
        final revenue = qty * q.price;
        total += revenue;
        await db.customStatement(
          "INSERT INTO sale_lines VALUES (?,?,?,NULL,NULL,?,'piece',1,?,?)",
          [
            lineId,
            id,
            lines.length + qIndex,
            q.name ?? 'Quick Sale',
            qty,
            q.price,
          ],
        );
        if (q.cost != null) {
          await db.customStatement(
            "INSERT INTO cost_parts VALUES (?,?,1,?,?,?,'known')",
            [ids.v4(), lineId, qty, revenue, qty * q.cost!],
          );
        } else {
          // Quick Sale without cost stays explicitly unknown, never 0.
          await db.customStatement(
            "INSERT INTO cost_parts VALUES (?,?,1,?,?,NULL,'unknown')",
            [ids.v4(), lineId, qty, revenue],
          );
        }
      }
      if (total != sale.total) throw StateError('Line totals differ');
      final received = sale.isWallet ? total : sale.received!;
      final changeGiven = sale.isWallet ? 0 : received - total;
      await db.customStatement(
        'INSERT INTO payments (id, method, received, applied, change_given, reference, verified_by_owner) VALUES (?,?,?,?,?,?,?)',
        [
          id,
          sale.method.name,
          received,
          total,
          changeGiven,
          refOrNull,
          sale.isWallet ? 1 : 0,
        ],
      );
      return (
        id: id,
        sequence: seq,
        total: total,
        received: received,
        change: changeGiven,
      );
    });
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/money.dart';
import '../../core/sync_activity.dart';
import '../../features/analytics/domain/analytics.dart';
import '../../features/catalog/application/product_photo_picker.dart';
import '../../features/catalog/application/store_workspace.dart';
import '../../features/catalog/domain/inventory_cost.dart';
import '../../features/catalog/domain/product.dart';
import '../../features/catalog/domain/product_category.dart';
import '../../features/catalog/domain/stock_adjustment.dart';
import '../../features/checkout/application/sale_store.dart';
import '../../features/checkout/domain/sale.dart';
import '../../features/cloud/application/cloud_gateway.dart';
import '../../features/cloud/domain/backup_and_account.dart';
import '../../features/cloud/domain/plan_entitlements.dart';
import '../../features/customers/domain/customer.dart';
import '../../features/dashboard/domain/daily_summary.dart';
import '../../features/history/domain/corrections_and_history.dart';
import '../../features/history/domain/phase3_extensions.dart';
import '../../features/money/domain/cash_and_expenses.dart';
import '../../features/reports/domain/reports.dart';
import '../../features/security/domain/owner_lock.dart';
import 'database.dart' hide Product, Sale;

class LocalSales implements SaleStore, StoreWorkspace {
  LocalSales(this.db, {this.clock = DateTime.now});
  final StoreDatabase db;
  final DateTime Function() clock;
  Future<void> _syncQueue = Future<void>.value();

  Future<T> _runSerializedSync<T>(Future<T> Function() action) {
    final prev = _syncQueue;
    final completer = Completer<void>();
    _syncQueue = completer.future;
    return prev.catchError((_) {}).then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
      }
    });
  }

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

  Future<Map<String, InventoryValuation>> _loadValuations() async {
    final rows = await db.productStockLedger().get();
    final grouped = <String, List<StockLedgerEntry>>{};
    for (final row in rows) {
      grouped
          .putIfAbsent(row.productId, () => [])
          .add(
            StockLedgerEntry(
              piecesDelta: row.piecesDelta,
              valueDelta: row.valueDelta,
            ),
          );
    }
    return {
      for (final entry in grouped.entries)
        entry.key: InventoryValuation.fromLedger(entry.value),
    };
  }

  Future<Map<String, CostFraction>> _loadLatestPurchaseCosts() async {
    final rows = await db.latestPurchaseLines().get();
    final latest = <String, CostFraction>{};
    for (final row in rows) {
      if (row.pieces > 0) {
        latest[row.productId] = CostFraction(
          costTotal: row.costTotal,
          pieces: row.pieces,
        );
      }
    }
    // Fall back to opening stock unit cost when no supplier purchase exists yet.
    final openingRows = await db.customSelect('''
SELECT product_id, pieces_delta, value_delta
FROM stock_moves
WHERE adjustment_kind IS NULL
  AND sale_line_id IS NULL
  AND purchase_line_id IS NULL
  AND pieces_delta > 0
  AND value_delta IS NOT NULL
''').get();
    for (final row in openingRows) {
      final pid = row.read<String>('product_id');
      if (latest.containsKey(pid)) continue;
      final pieces = row.read<int>('pieces_delta');
      final value = row.read<int>('value_delta');
      if (pieces > 0 && value > 0) {
        latest[pid] = CostFraction(costTotal: value, pieces: pieces);
      }
    }
    return latest;
  }

  Future<int> _nextSeq() async =>
      (await db
              .customSelect(
                'SELECT COALESCE(MAX(seq), 0)+1 AS next FROM operations',
              )
              .getSingle())
          .read<int>('next');

  @override
  Future<List<StoreProduct>> listProducts({
    bool includeArchived = false,
  }) async {
    final rows = await db.catalogRows().get();
    final valuations = await _loadValuations();
    final latestCosts = await _loadLatestPurchaseCosts();

    final grouped = <String, List<CatalogRowsResult>>{};
    for (final row in rows) {
      if (!includeArchived && row.archivedAt != null) continue;
      grouped.putIfAbsent(row.productId, () => []).add(row);
    }

    final result = <StoreProduct>[];
    for (final entries in grouped.values) {
      final base = entries.firstWhere(
        (r) => r.piecesPerUnit == 1,
        orElse: () => entries.first,
      );
      final tracked = base.tracked == 1;
      final valuation = tracked
          ? (valuations[base.productId] ??
                const InventoryValuation(pieces: 0, knownValue: 0))
          : null;
      final latestCost = latestCosts[base.productId];
      result.add(
        StoreProduct(
          id: base.productId,
          unitId: base.id,
          name: base.name,
          price: base.price,
          tracked: tracked,
          available: tracked ? (base.available ?? 0) : null,
          category: base.category,
          favorite: base.favorite == 1,
          imageKey: base.imageKey,
          lowStockThreshold: base.lowStockThreshold,
          barcode: base.barcode,
          units: [
            for (final u in entries)
              ProductUnit(
                id: u.id,
                productId: u.productId,
                label: u.label,
                piecesPerUnit: u.piecesPerUnit,
                price: u.price,
                barcode: u.barcode,
              ),
          ],
          inventoryValue: valuation?.knownValue,
          movingAverageCost: valuation?.movingAveragePerPiece,
          latestPieceCost: latestCost?.roundedPerPiece,
          archivedAt: base.archivedAt,
        ),
      );
    }
    return result;
  }

  @override
  Future<StoreProduct> updateProduct(
    String productId,
    UpdateProductInput input,
  ) async {
    final name = input.name.trim();
    if (name.isEmpty) {
      throw ArgumentError('Product name is required');
    }
    if (input.lowStockThreshold != null && input.lowStockThreshold! < 0) {
      throw ArgumentError('Invalid low stock threshold');
    }

    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final dupName = await db
          .customSelect(
            'SELECT id FROM products '
            'WHERE lower(trim(name)) = ? AND id != ? '
            'LIMIT 1',
            variables: [
              Variable.withString(name.toLowerCase()),
              Variable.withString(productId),
            ],
          )
          .getSingleOrNull();
      if (dupName != null) {
        throw ProductConflict.duplicateName;
      }
      if (input.barcode != null) {
        final dupBarcode = await db
            .customSelect(
              'SELECT id FROM units '
              'WHERE barcode = ? AND NOT (product_id = ? AND pieces_per_unit = 1) '
              'LIMIT 1',
              variables: [
                Variable.withString(input.barcode!),
                Variable.withString(productId),
              ],
            )
            .getSingleOrNull();
        if (dupBarcode != null) {
          throw ProductConflict.duplicateBarcode;
        }
      }
      final current = await db
          .customSelect(
            'SELECT tracked, image_key FROM products WHERE id = ?',
            variables: [Variable.withString(productId)],
          )
          .getSingleOrNull();
      if (current == null) {
        throw ArgumentError('Unknown product $productId');
      }
      final isTracked = current.read<int>('tracked') == 1;
      final oldImageKey = current.readNullable<String>('image_key');
      await db.customStatement(
        'UPDATE products '
        'SET name = ?, category = ?, favorite = ?, image_key = ?, low_stock_threshold = ? '
        'WHERE id = ?',
        [
          name,
          input.category,
          input.favorite ? 1 : 0,
          input.imageKey,
          isTracked ? input.lowStockThreshold : null,
          productId,
        ],
      );
      await db.customStatement(
        'UPDATE units SET barcode = ? WHERE product_id = ? AND pieces_per_unit = 1',
        [input.barcode, productId],
      );
      if (oldImageKey != null && oldImageKey != input.imageKey) {
        unawaited(deleteLocalProductPhoto(oldImageKey));
      }
    });

    final all = await listProducts(includeArchived: true);
    return all.firstWhere((p) => p.id == productId);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final used = await db.customSelect('''
SELECT
 (SELECT COUNT(*) FROM sale_lines WHERE product_id = ?)
 + (SELECT COUNT(*) FROM purchase_lines WHERE product_id = ?)
 + (SELECT COUNT(*) FROM price_changes pc JOIN units u ON u.id=pc.unit_id WHERE u.product_id = ?)
 + (SELECT COUNT(*) FROM stock_moves sm JOIN operations o ON o.id=sm.operation_id WHERE sm.product_id = ? AND o.kind != 'opening') AS ref_count
''', variables: List.filled(4, Variable.withString(productId))).getSingle();
      if (used.read<int>('ref_count') > 0) {
        throw ArchiveConflict.inUseCannotDelete;
      }
      final prodRow = await db
          .customSelect(
            'SELECT image_key FROM products WHERE id = ?',
            variables: [Variable.withString(productId)],
          )
          .getSingleOrNull();
      final oldImageKey = prodRow?.readNullable<String>('image_key');
      await db.customStatement('DELETE FROM stock_moves WHERE product_id = ?', [
        productId,
      ]);
      await db.customStatement('DELETE FROM units WHERE product_id = ?', [
        productId,
      ]);
      await db.customStatement('DELETE FROM products WHERE id = ?', [
        productId,
      ]);
      if (oldImageKey != null) {
        unawaited(deleteLocalProductPhoto(oldImageKey));
      }
    });
  }

  @override
  Future<void> archiveProduct(String productId) async {
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final row = await db
          .customSelect(
            '''
SELECT p.tracked, COALESCE((SELECT SUM(m.pieces_delta) FROM stock_moves m WHERE m.product_id=p.id), 0) AS available
FROM products p WHERE p.id = ?
''',
            variables: [Variable.withString(productId)],
          )
          .getSingleOrNull();
      if (row == null) throw ArgumentError('Unknown product $productId');
      if (row.read<int>('tracked') == 1 && row.read<int>('available') != 0) {
        throw ArchiveConflict.unresolvedStock;
      }
      await db.customStatement(
        'UPDATE products SET archived_at = ? WHERE id = ?',
        [clock().toUtc().millisecondsSinceEpoch, productId],
      );
    });
  }

  @override
  Future<void> restoreProduct(String productId) async {
    await db.customStatement(
      'UPDATE products SET archived_at = NULL WHERE id = ?',
      [productId],
    );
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

      int? openingValue;
      if (input.tracked) {
        final now = clock().toUtc();
        final opId = ids.v4();
        final seq = await _nextSeq();
        openingValue = input.openingStock == 0
            ? 0
            : (input.unitCost != null
                  ? input.openingStock! * input.unitCost!
                  : null);
        await db.customStatement(
          "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'opening',?,?,? FROM stores",
          [
            opId,
            seq,
            now.millisecondsSinceEpoch,
            manilaDay(now),
            'opening:$productId',
          ],
        );
        await db.customStatement(
          'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,?,?,0,NULL)',
          [ids.v4(), opId, productId, input.openingStock!, openingValue],
        );
      }

      final baseUnit = ProductUnit(
        id: baseUnitId,
        productId: productId,
        label: 'piece',
        piecesPerUnit: 1,
        price: input.price,
        barcode: input.barcode,
      );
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
        units: [baseUnit],
        inventoryValue: openingValue,
        movingAverageCost:
            input.tracked && input.openingStock! > 0 && input.unitCost != null
            ? input.unitCost
            : null,
        latestPieceCost: input.unitCost,
      );
    });
  }

  @override
  Future<ProductUnit> addProductUnit(
    String productId,
    NewPackUnitInput input,
  ) async {
    final label = input.label.trim();
    if (label.isEmpty ||
        label.toLowerCase() == 'piece' ||
        input.piecesPerUnit < 2 ||
        input.price <= 0) {
      throw ArgumentError('Invalid pack unit');
    }

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final existing = await db.catalogRows().get();
      final hasProduct = existing.any((r) => r.productId == productId);
      if (!hasProduct) {
        throw ArgumentError('Unknown product $productId');
      }
      final lowerLabel = label.toLowerCase();
      for (final row in existing) {
        if (row.productId == productId &&
            row.label.trim().toLowerCase() == lowerLabel) {
          throw ProductConflict.duplicateUnitLabel;
        }
        if (input.barcode != null && row.barcode == input.barcode) {
          throw ProductConflict.duplicateBarcode;
        }
      }
      final newUnitId = ids.v4();
      await db.customStatement(
        'INSERT INTO units (id, product_id, label, pieces_per_unit, price, barcode) VALUES (?,?,?,?,?,?)',
        [
          newUnitId,
          productId,
          label,
          input.piecesPerUnit,
          input.price,
          input.barcode,
        ],
      );
      return ProductUnit(
        id: newUnitId,
        productId: productId,
        label: label,
        piecesPerUnit: input.piecesPerUnit,
        price: input.price,
        barcode: input.barcode,
      );
    });
  }

  @override
  Future<void> updateUnitPrice(String unitId, int newPrice) async {
    if (newPrice <= 0 || newPrice > maxCentavos) {
      throw ArgumentError('Invalid selling price');
    }
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final row = await db
          .customSelect(
            'SELECT id, price FROM units WHERE id = ?',
            variables: [Variable.withString(unitId)],
          )
          .getSingleOrNull();
      if (row == null) throw ArgumentError('Unknown unit $unitId');
      final oldPrice = row.read<int>('price');
      if (oldPrice == newPrice) return;

      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'price_change',?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'price:$unitId:$oldPrice->$newPrice',
        ],
      );
      await db.customStatement('UPDATE units SET price = ? WHERE id = ?', [
        newPrice,
        unitId,
      ]);
      await db.customStatement(
        'INSERT INTO price_changes (id, operation_id, unit_id, old_price, new_price) VALUES (?,?,?,?,?)',
        [ids.v4(), opId, unitId, oldPrice, newPrice],
      );
    });
  }

  @override
  Future<List<CostIncreaseWarning>> previewPurchase(PurchaseDraft draft) async {
    if (draft.lines.isEmpty) return const [];
    final rows = await db.catalogRows().get();
    final unitsById = {for (final u in rows) u.id: u};
    final baseByProduct = {
      for (final u in rows)
        if (u.piecesPerUnit == 1) u.productId: u,
    };
    final valuations = await _loadValuations();
    final latestCosts = await _loadLatestPurchaseCosts();

    final receivedPiecesByProduct = <String, int>{};
    final receivedCostByProduct = <String, int>{};
    for (final line in draft.lines) {
      final u = unitsById[line.unitId];
      if (u == null) continue;
      final pieces = line.quantity * u.piecesPerUnit;
      receivedPiecesByProduct[u.productId] =
          (receivedPiecesByProduct[u.productId] ?? 0) + pieces;
      receivedCostByProduct[u.productId] =
          (receivedCostByProduct[u.productId] ?? 0) + line.costTotal;
    }

    final warnings = <CostIncreaseWarning>[];
    for (final productId in receivedPiecesByProduct.keys) {
      final base = baseByProduct[productId];
      if (base == null) continue;
      final warning = detectCostIncrease(
        productId: productId,
        baseUnitId: base.id,
        productName: base.name,
        currentSellingPrice: base.price,
        currentValuation:
            valuations[productId] ??
            const InventoryValuation(pieces: 0, knownValue: 0),
        previousLatestCost: latestCosts[productId],
        receivedPieces: receivedPiecesByProduct[productId]!,
        receivedCostTotal: receivedCostByProduct[productId]!,
      );
      if (warning != null) warnings.add(warning);
    }
    return warnings;
  }

  @override
  Future<SavedPurchase> recordPurchase(
    PurchaseDraft draft, {
    Map<String, int> priceUpdates = const {},
  }) async {
    if (draft.lines.isEmpty) {
      throw ArgumentError('Purchase requires at least one line');
    }
    var total = 0;
    for (final line in draft.lines) {
      if (line.quantity <= 0 || line.costTotal < 0) {
        throw ArgumentError('Invalid purchase line');
      }
      if (line.costTotal > maxCentavos - total) {
        throw RangeError('Purchase total overflow');
      }
      total += line.costTotal;
    }
    final cleanSupplier = draft.supplier?.trim();
    final supplierOrNull = (cleanSupplier != null && cleanSupplier.isNotEmpty)
        ? cleanSupplier
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final rows = await db.catalogRows().get();
      final unitsById = {for (final u in rows) u.id: u};
      for (final line in draft.lines) {
        if (!unitsById.containsKey(line.unitId)) {
          throw ArgumentError('Unknown unit ${line.unitId}');
        }
      }
      for (final entry in priceUpdates.entries) {
        if (!unitsById.containsKey(entry.key) ||
            entry.value <= 0 ||
            entry.value > maxCentavos) {
          throw ArgumentError('Invalid price update for ${entry.key}');
        }
      }

      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      final digest = sha256
          .convert(
            utf8.encode(
              jsonEncode([
                'purchase',
                opId,
                supplierOrNull,
                draft.method.name,
                total,
                for (final line in draft.lines)
                  [line.unitId, line.quantity, line.costTotal],
              ]),
            ),
          )
          .toString();

      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'purchase',?,?,? FROM stores",
        [opId, seq, now.millisecondsSinceEpoch, manilaDay(now), digest],
      );
      await db.customStatement(
        'INSERT INTO purchases (id, supplier, method, total) VALUES (?,?,?,?)',
        [opId, supplierOrNull, draft.method.name, total],
      );

      for (final (index, line) in draft.lines.indexed) {
        final u = unitsById[line.unitId]!;
        final lineId = ids.v4();
        final piecesAdded = line.quantity * u.piecesPerUnit;
        await db.customStatement(
          'INSERT INTO purchase_lines (id, purchase_id, position, unit_id, product_id, unit_label, factor, quantity, cost_total) VALUES (?,?,?,?,?,?,?,?,?)',
          [
            lineId,
            opId,
            index,
            u.id,
            u.productId,
            u.label,
            u.piecesPerUnit,
            line.quantity,
            line.costTotal,
          ],
        );
        if (u.tracked == 1) {
          await db.customStatement(
            'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,?,?,?,0,NULL)',
            [ids.v4(), opId, u.productId, lineId, piecesAdded, line.costTotal],
          );
        }
      }

      if (priceUpdates.isNotEmpty) {
        final changed = <(String unitId, int oldPrice, int newPrice)>[];
        for (final entry in priceUpdates.entries) {
          final currentPrice = unitsById[entry.key]!.price;
          if (currentPrice != entry.value) {
            changed.add((entry.key, currentPrice, entry.value));
          }
        }
        if (changed.isNotEmpty) {
          final priceOpId = ids.v4();
          final priceSeq = await _nextSeq();
          await db.customStatement(
            "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'price_change',?,?,? FROM stores",
            [
              priceOpId,
              priceSeq,
              now.millisecondsSinceEpoch,
              manilaDay(now),
              'price:purchase:$opId',
            ],
          );
          for (final item in changed) {
            await db.customStatement(
              'UPDATE units SET price = ? WHERE id = ?',
              [item.$3, item.$1],
            );
            await db.customStatement(
              'INSERT INTO price_changes (id, operation_id, unit_id, old_price, new_price) VALUES (?,?,?,?,?)',
              [ids.v4(), priceOpId, item.$1, item.$2, item.$3],
            );
          }
        }
      }

      return SavedPurchase(
        id: opId,
        sequence: seq,
        total: total,
        method: draft.method,
        supplier: supplierOrNull,
        lineCount: draft.lines.length,
      );
    });
  }

  @override
  Future<List<ShortageItem>> checkShortages(Sale sale) async {
    final catalogRows = await db.catalogRows().get();
    final unitsById = {for (final u in catalogRows) u.id: u};
    final unitsByName = {
      for (final u in catalogRows)
        if (u.piecesPerUnit == 1) u.name: u,
    };
    final requiredByProduct = <String, int>{};
    final rowByProduct = <String, CatalogRowsResult>{};

    for (final line in sale.items.entries) {
      final u = unitsById[unitId(line.key.name)] ?? unitsByName[line.key.name];
      if (u == null || u.tracked != 1) continue;
      rowByProduct[u.productId] = u;
      requiredByProduct[u.productId] =
          (requiredByProduct[u.productId] ?? 0) + line.value;
    }
    for (final line in sale.unitItems.entries) {
      final u = unitsById[line.key.unitId];
      if (u == null || u.tracked != 1) continue;
      rowByProduct[u.productId] = u;
      requiredByProduct[u.productId] =
          (requiredByProduct[u.productId] ?? 0) +
          (line.value * u.piecesPerUnit);
    }

    final shortages = <ShortageItem>[];
    for (final entry in requiredByProduct.entries) {
      final row = rowByProduct[entry.key]!;
      final available = row.available ?? 0;
      if (available < entry.value) {
        shortages.add(
          ShortageItem(
            productId: entry.key,
            productName: row.name,
            available: available,
            requested: entry.value,
          ),
        );
      }
    }
    return shortages;
  }

  @override
  Future<StockAdjustmentRecord> recordStockAdjustment(
    StockAdjustmentInput input,
  ) async {
    if (input.piecesDelta == 0) {
      throw ArgumentError('Adjustment delta cannot be zero');
    }
    if (input.reason.isLoss && input.piecesDelta > 0) {
      throw ArgumentError('Loss adjustments must remove stock');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final rows = await db.catalogRows().get();
      final productRow = rows
          .where((r) => r.productId == input.productId)
          .firstOrNull;
      if (productRow == null || productRow.tracked != 1) {
        throw ArgumentError('Product is not tracked: ${input.productId}');
      }
      final valuations = await _loadValuations();
      final currentVal =
          valuations[input.productId] ??
          const InventoryValuation(pieces: 0, knownValue: 0);
      if (input.reason.isLoss && -input.piecesDelta > currentVal.pieces) {
        throw ArgumentError('Loss quantity exceeds available stock');
      }

      int? valueDelta;
      if (input.piecesDelta < 0) {
        final removeCount = -input.piecesDelta;
        final covered = removeCount <= currentVal.pieces
            ? removeCount
            : (currentVal.pieces > 0 ? currentVal.pieces : 0);
        if (covered > 0 && currentVal.hasKnownCost) {
          final allocated = currentVal.allocateSaleCost(covered);
          if (allocated != null) valueDelta = -allocated;
        }
      }

      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final businessDate = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes) SELECT ?,id,?,'stock_adjustment',?,?,?,?,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          businessDate,
          'adj:${input.productId}:${input.reason.code}:${input.piecesDelta}',
          input.reason.code,
          notesOrNull,
        ],
      );
      await db.customStatement(
        'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,?,?,0,?)',
        [
          ids.v4(),
          opId,
          input.productId,
          input.piecesDelta,
          valueDelta,
          input.reason.code,
        ],
      );

      return StockAdjustmentRecord(
        operationId: opId,
        sequence: seq,
        productId: input.productId,
        productName: productRow.name,
        reason: input.reason,
        piecesDelta: input.piecesDelta,
        valueDelta: valueDelta,
        notes: notesOrNull,
        businessDate: businessDate,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<List<StockAdjustmentRecord>> listStockAdjustments({
    String? productId,
  }) async {
    final rows = await db.stockAdjustmentHistory().get();
    return [
      for (final r in rows)
        if (productId == null || r.productId == productId)
          StockAdjustmentRecord(
            operationId: r.id,
            sequence: r.seq,
            productId: r.productId,
            productName: r.productName,
            reason: StockAdjustmentReason.fromCode(r.reasonCode!),
            piecesDelta: r.piecesDelta,
            valueDelta: r.valueDelta,
            notes: r.notes,
            businessDate: r.businessDate,
            recordedAt: r.recordedAt,
          ),
    ];
  }

  @override
  Future<List<CustomerAccount>> listCustomers({
    bool includeArchived = false,
  }) async {
    final rows = await db.customerRows().get();
    return [
      for (final r in rows)
        if (includeArchived || r.archivedAt == null)
          CustomerAccount(
            id: r.id,
            nickname: r.nickname,
            mobile: r.mobile,
            address: r.address,
            notes: r.notes,
            creditLimit: r.creditLimit,
            balance: r.balance,
            archivedAt: r.archivedAt,
          ),
    ];
  }

  @override
  Future<void> deleteCustomer(String customerId) async {
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final used = await db.customSelect('''
SELECT
 (SELECT COUNT(*) FROM sales WHERE customer_id = ?)
 + (SELECT COUNT(*) FROM debt_entries WHERE customer_id = ?)
 + (SELECT COUNT(*) FROM refunds WHERE customer_id = ?) AS ref_count
''', variables: List.filled(3, Variable.withString(customerId))).getSingle();
      if (used.read<int>('ref_count') > 0) {
        throw ArchiveConflict.inUseCannotDelete;
      }
      await db.customStatement('DELETE FROM customers WHERE id = ?', [
        customerId,
      ]);
    });
  }

  @override
  Future<void> archiveCustomer(String customerId) async {
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final customers = await db.customerRows().get();
      final c = customers.where((x) => x.id == customerId).firstOrNull;
      if (c == null) throw ArgumentError('Unknown customer $customerId');
      if (c.balance != 0) throw ArchiveConflict.unresolvedUtang;
      await db.customStatement(
        'UPDATE customers SET archived_at = ? WHERE id = ?',
        [clock().toUtc().millisecondsSinceEpoch, customerId],
      );
    });
  }

  @override
  Future<void> restoreCustomer(String customerId) async {
    await db.customStatement(
      'UPDATE customers SET archived_at = NULL WHERE id = ?',
      [customerId],
    );
  }

  @override
  Future<CustomerAccount> addCustomer(NewCustomerInput input) async {
    final nickname = input.nickname.trim();
    if (nickname.isEmpty) {
      throw ArgumentError('Customer nickname is required');
    }
    if (input.creditLimit != null && input.creditLimit! < 0) {
      throw ArgumentError('Credit limit cannot be negative');
    }
    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final existing = await db.customerRows().get();
      final lower = nickname.toLowerCase();
      if (existing.any((c) => c.nickname.trim().toLowerCase() == lower)) {
        throw CustomerConflict.duplicateNickname;
      }
      final customerId = ids.v4();
      await db.customStatement(
        'INSERT INTO customers (id, nickname, mobile, address, notes, credit_limit) VALUES (?,?,?,?,?,?)',
        [
          customerId,
          nickname,
          input.mobile,
          input.address,
          input.notes,
          input.creditLimit,
        ],
      );
      return CustomerAccount(
        id: customerId,
        nickname: nickname,
        mobile: input.mobile,
        address: input.address,
        notes: input.notes,
        creditLimit: input.creditLimit,
      );
    });
  }

  @override
  Future<List<DebtActivityRecord>> listCustomerActivity(
    String customerId,
  ) async {
    final rows = await db.customerActivity(customerId).get();
    return [
      for (final r in rows)
        DebtActivityRecord(
          operationId: r.id,
          sequence: r.seq,
          customerId: r.customerId,
          kind: r.kind,
          amountDelta: r.amountDelta,
          limitOverride: r.limitOverride == 1,
          reasonCode: r.reasonCode,
          notes: r.notes,
          paymentMethod: r.paymentMethod,
          paymentReceived: r.paymentReceived,
          paymentChange: r.paymentChange,
          reversedById: r.reversedById,
          businessDate: r.businessDate,
          recordedAt: r.recordedAt,
        ),
    ];
  }

  @override
  Future<DebtActivityRecord> recordOpeningBalance(
    OpeningBalanceInput input,
  ) async {
    if (input.amount <= 0 || input.amount > maxCentavos) {
      throw ArgumentError('Invalid opening balance amount');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final customers = await db.customerRows().get();
      final customer = customers
          .where((c) => c.id == input.customerId)
          .firstOrNull;
      if (customer == null) {
        throw ArgumentError('Unknown customer ${input.customerId}');
      }
      final check = evaluateCreditLimit(
        currentBalance: customer.balance,
        addedDebt: input.amount,
        creditLimit: customer.creditLimit,
      );
      if (check.exceedsLimit && !input.limitOverride) {
        throw SaleConflict.creditLimitExceeded;
      }

      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final businessDate = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes) SELECT ?,id,?,'debt_opening',?,?,?,NULL,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          businessDate,
          'debt-open:${input.customerId}:${input.amount}',
          notesOrNull,
        ],
      );
      await db.customStatement(
        "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'opening_balance',?,?)",
        [
          ids.v4(),
          opId,
          input.customerId,
          input.amount,
          check.exceedsLimit ? 1 : 0,
        ],
      );
      return DebtActivityRecord(
        operationId: opId,
        sequence: seq,
        customerId: input.customerId,
        kind: 'opening_balance',
        amountDelta: input.amount,
        limitOverride: check.exceedsLimit,
        notes: notesOrNull,
        businessDate: businessDate,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<DebtActivityRecord> recordDebtCorrection(
    DebtCorrectionInput input,
  ) async {
    if (input.amountDelta == 0) {
      throw ArgumentError('Debt correction delta cannot be zero');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final customers = await db.customerRows().get();
      final customer = customers
          .where((c) => c.id == input.customerId)
          .firstOrNull;
      if (customer == null) {
        throw ArgumentError('Unknown customer ${input.customerId}');
      }
      if (input.amountDelta < 0 && -input.amountDelta > customer.balance) {
        throw ArgumentError('Correction cannot reduce debt below zero');
      }
      var limitExceeded = false;
      if (input.amountDelta > 0) {
        final check = evaluateCreditLimit(
          currentBalance: customer.balance,
          addedDebt: input.amountDelta,
          creditLimit: customer.creditLimit,
        );
        limitExceeded = check.exceedsLimit;
        if (limitExceeded && !input.limitOverride) {
          throw SaleConflict.creditLimitExceeded;
        }
      }

      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final businessDate = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes) SELECT ?,id,?,'debt_correction',?,?,?,?,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          businessDate,
          'debt-corr:${input.customerId}:${input.reason.code}:${input.amountDelta}',
          input.reason.code,
          notesOrNull,
        ],
      );
      await db.customStatement(
        "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'balance_correction',?,?)",
        [
          ids.v4(),
          opId,
          input.customerId,
          input.amountDelta,
          limitExceeded ? 1 : 0,
        ],
      );
      return DebtActivityRecord(
        operationId: opId,
        sequence: seq,
        customerId: input.customerId,
        kind: 'balance_correction',
        amountDelta: input.amountDelta,
        limitOverride: limitExceeded,
        reasonCode: input.reason.code,
        notes: notesOrNull,
        businessDate: businessDate,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<SavedRepayment> recordRepayment(RepaymentInput input) async {
    final isWallet = input.method == 'gcash' || input.method == 'maya';
    if (input.method != 'cash' && !isWallet) {
      throw ArgumentError('Unsupported repayment method ${input.method}');
    }
    if (input.received <= 0 || input.received > maxCentavos) {
      throw ArgumentError('Invalid repayment amount');
    }
    if (isWallet && !input.walletVerified) {
      throw ArgumentError('Wallet repayment requires owner verification');
    }
    final cleanRef = input.reference?.trim();
    final refOrNull = isWallet && cleanRef != null && cleanRef.isNotEmpty
        ? cleanRef
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final customers = await db.customerRows().get();
      final customer = customers
          .where((c) => c.id == input.customerId)
          .firstOrNull;
      if (customer == null) {
        throw ArgumentError('Unknown customer ${input.customerId}');
      }
      if (customer.balance <= 0) {
        throw ArgumentError('Customer has no outstanding debt');
      }

      final applied = input.received < customer.balance
          ? input.received
          : customer.balance;
      final excess = input.received - applied;
      final changeGiven = isWallet ? 0 : excess;
      final refundOwed = isWallet ? excess : 0;
      final remainingBalance = customer.balance - applied;

      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'repayment',?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'repay:${input.customerId}:${input.method}:${input.received}:$applied',
        ],
      );
      await db.customStatement(
        'INSERT INTO payments (id, method, received, applied, change_given, reference, verified_by_owner) VALUES (?,?,?,?,?,?,?)',
        [
          opId,
          input.method,
          input.received,
          applied,
          changeGiven,
          refOrNull,
          isWallet ? 1 : 0,
        ],
      );
      await db.customStatement(
        "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'repayment',?,0)",
        [ids.v4(), opId, input.customerId, -applied],
      );
      if (refundOwed > 0) {
        await db.customStatement(
          'INSERT INTO refunds (id, customer_id, method, amount_due) VALUES (?,?,?,?)',
          [opId, input.customerId, input.method, refundOwed],
        );
      }

      return SavedRepayment(
        operationId: opId,
        sequence: seq,
        customerId: input.customerId,
        method: input.method,
        received: input.received,
        applied: applied,
        changeGiven: changeGiven,
        refundOwed: refundOwed,
        remainingBalance: remainingBalance,
      );
    });
  }

  @override
  Future<DebtActivityRecord> reverseRepayment(
    RepaymentReversalInput input,
  ) async {
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final origOp =
          await (db.select(db.operations)
                ..where((o) => o.id.equals(input.repaymentOperationId)))
              .getSingleOrNull();
      if (origOp == null || origOp.kind != 'repayment') {
        throw RepaymentConflict.notARepayment;
      }
      final existingRev =
          await (db.select(db.operations)
                ..where((o) => o.reversesId.equals(input.repaymentOperationId)))
              .getSingleOrNull();
      if (existingRev != null) {
        throw RepaymentConflict.alreadyReversed;
      }
      final origPayment = await (db.select(
        db.payments,
      )..where((p) => p.id.equals(input.repaymentOperationId))).getSingle();
      final origDebt =
          await (db.select(
                db.debtEntries,
              )..where((d) => d.operationId.equals(input.repaymentOperationId)))
              .getSingle();

      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final businessDate = manilaDay(now);
      final revOpId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id) SELECT ?,id,?,'repayment_reversal',?,?,?,?,?,? FROM stores",
        [
          revOpId,
          seq,
          recordedAt,
          businessDate,
          'repay-rev:${input.repaymentOperationId}:${input.reason.code}',
          input.reason.code,
          notesOrNull,
          input.repaymentOperationId,
        ],
      );
      await db.customStatement(
        "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'repayment_reversal',?,0)",
        [ids.v4(), revOpId, origDebt.customerId, origPayment.applied],
      );

      return DebtActivityRecord(
        operationId: revOpId,
        sequence: seq,
        customerId: origDebt.customerId,
        kind: 'repayment_reversal',
        amountDelta: origPayment.applied,
        limitOverride: false,
        reasonCode: input.reason.code,
        notes: notesOrNull,
        businessDate: businessDate,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<List<DigitalRefundRecord>> listDigitalRefunds({
    String? customerId,
  }) async {
    final rows = await db.customSelect('''
SELECT r.id, o.seq, o.business_date, r.customer_id, c.nickname, r.method, r.amount_due,
 s.id AS settlement_id, s.reference AS settlement_ref
FROM refunds r
JOIN operations o ON o.id=r.id
JOIN customers c ON c.id=r.customer_id
LEFT JOIN settlements s ON s.refund_id=r.id
ORDER BY o.seq DESC
''').get();
    return [
      for (final r in rows)
        if (customerId == null || r.read<String>('customer_id') == customerId)
          DigitalRefundRecord(
            refundOperationId: r.read<String>('id'),
            sequence: r.read<int>('seq'),
            customerId: r.read<String>('customer_id'),
            customerNickname: r.read<String>('nickname'),
            method: r.read<String>('method'),
            amountDue: r.read<int>('amount_due'),
            settled: r.readNullable<String>('settlement_id') != null,
            settlementReference: r.readNullable<String>('settlement_ref'),
            businessDate: r.read<String>('business_date'),
          ),
    ];
  }

  @override
  Future<void> settleDigitalRefund(DigitalRefundSettlementInput input) async {
    final cleanRef = input.reference?.trim();
    final refOrNull = (cleanRef != null && cleanRef.isNotEmpty)
        ? cleanRef
        : null;
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final refund = await db
          .customSelect(
            'SELECT id, method, amount_due FROM refunds WHERE id = ?',
            variables: [Variable.withString(input.refundOperationId)],
          )
          .getSingleOrNull();
      if (refund == null) throw RefundConflict.notFound;
      final existing = await db
          .customSelect(
            'SELECT id FROM settlements WHERE refund_id = ?',
            variables: [Variable.withString(input.refundOperationId)],
          )
          .getSingleOrNull();
      if (existing != null) throw RefundConflict.alreadySettled;

      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'refund_settlement',?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'settle:${input.refundOperationId}',
        ],
      );
      await db.customStatement(
        'INSERT INTO settlements (id, refund_id, method, amount, reference) VALUES (?,?,?,?,?)',
        [
          opId,
          input.refundOperationId,
          refund.read<String>('method'),
          refund.read<int>('amount_due'),
          refOrNull,
        ],
      );
    });
  }

  @override
  Future<void> correctExpense(ExpenseCorrectionInput input) async {
    if (input.reason == null) {
      throw ArgumentError('Reason is required for expense correction');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final orig = await (db.select(
        db.operations,
      )..where((o) => o.id.equals(input.expenseOperationId))).getSingleOrNull();
      if (orig == null || orig.kind != 'expense') {
        throw ArgumentError('Unknown expense ${input.expenseOperationId}');
      }
      final existing =
          await (db.select(db.operations)
                ..where((o) => o.reversesId.equals(input.expenseOperationId)))
              .getSingleOrNull();
      if (existing != null) {
        throw StateError('Expense already corrected');
      }
      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id) SELECT ?,id,?,'expense_correction',?,?,?,?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'exp-corr:${input.expenseOperationId}:${input.reason!.code}',
          input.reason!.code,
          notesOrNull,
          input.expenseOperationId,
        ],
      );
    });
  }

  @override
  Future<List<UnknownCostPartItem>> listUnknownCostParts() async {
    final rows = await db.customSelect('''
SELECT c.id AS part_id, o.id AS sale_id, o.seq, o.business_date,
 l.name_snapshot, c.pieces, c.revenue, c.status
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
JOIN cost_parts c ON c.line_id=l.id
WHERE o.kind='sale'
 AND c.status != 'known'
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
 AND NOT EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
ORDER BY o.seq ASC, l.position ASC, c.part_no ASC
''').get();
    return [
      for (final r in rows)
        UnknownCostPartItem(
          partId: r.read<String>('part_id'),
          saleId: r.read<String>('sale_id'),
          saleSequence: r.read<int>('seq'),
          businessDate: r.read<String>('business_date'),
          productName: r.read<String>('name_snapshot'),
          pieces: r.read<int>('pieces'),
          revenue: r.read<int>('revenue'),
          status: r.read<String>('status'),
        ),
    ];
  }

  @override
  Future<int> applyCostRevision(CostRevisionInput input) async {
    if (input.reason == null) {
      throw ArgumentError('Reason is required for historical cost correction');
    }
    if (input.partIds.isEmpty || input.unitCostPerPiece < 0) {
      throw ArgumentError('Select at least one cost part and valid unit cost');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes) SELECT ?,id,?,'cost_revision',?,?,?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'cost-rev:${input.partIds.length}:${input.unitCostPerPiece}:${input.reason!.code}',
          input.reason!.code,
          notesOrNull,
        ],
      );

      var revisedCount = 0;
      for (final partId in input.partIds.toSet()) {
        final part = await db
            .customSelect(
              'SELECT id, pieces, revenue, cost_total, status FROM cost_parts WHERE id = ?',
              variables: [Variable.withString(partId)],
            )
            .getSingleOrNull();
        if (part == null) {
          throw ArgumentError('Unknown cost part $partId');
        }
        final pieces = part.read<int>('pieces');
        final revenue = part.read<int>('revenue');
        final priorCost = part.readNullable<int>('cost_total');
        final priorStatus = part.read<String>('status');
        final priorProfit = priorCost != null ? revenue - priorCost : null;
        final revisedCost = pieces * input.unitCostPerPiece;
        final revisedProfit = revenue - revisedCost;

        await db.customStatement(
          'INSERT INTO cost_revisions (id, operation_id, part_id, prior_status, prior_cost, revised_cost, prior_profit, revised_profit) VALUES (?,?,?,?,?,?,?,?)',
          [
            ids.v4(),
            opId,
            partId,
            priorStatus,
            priorCost,
            revisedCost,
            priorProfit,
            revisedProfit,
          ],
        );
        revisedCount++;
      }
      return revisedCount;
    });
  }

  @override
  Future<CreditLimitCheck?> checkCreditLimit(Sale sale) async {
    if (!sale.hasUtang || sale.customerId == null) return null;
    final customers = await db.customerRows().get();
    final customer = customers
        .where((c) => c.id == sale.customerId)
        .firstOrNull;
    if (customer == null) return null;
    return evaluateCreditLimit(
      currentBalance: customer.balance,
      addedDebt: sale.utangAmount,
      creditLimit: customer.creditLimit,
    );
  }

  @override
  Future<ExpenseRecord> recordExpense(ExpenseInput input) async {
    final category = input.category.trim();
    if (category.isEmpty ||
        input.amount <= 0 ||
        input.amount > maxCentavos ||
        (input.method != 'cash' &&
            input.method != 'gcash' &&
            input.method != 'maya')) {
      throw ArgumentError('Invalid expense input');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final businessDate = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, notes) SELECT ?,id,?,'expense',?,?,?,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          businessDate,
          'exp:$category:${input.method}:${input.amount}',
          notesOrNull,
        ],
      );
      await db.customStatement(
        'INSERT INTO expenses (id, category, method, amount, notes) VALUES (?,?,?,?,?)',
        [opId, category, input.method, input.amount, notesOrNull],
      );
      return ExpenseRecord(
        operationId: opId,
        sequence: seq,
        category: category,
        method: input.method,
        amount: input.amount,
        notes: notesOrNull,
        businessDate: businessDate,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<List<ExpenseRecord>> listExpenses() async {
    final rows = await db.expenseHistory().get();
    return [
      for (final r in rows)
        ExpenseRecord(
          operationId: r.id,
          sequence: r.seq,
          category: r.category,
          method: r.method,
          amount: r.amount,
          notes: r.notes,
          businessDate: r.businessDate,
          recordedAt: r.recordedAt,
        ),
    ];
  }

  @override
  Future<DayCountRecord> setOpeningCash(int amount) async {
    if (amount < 0 || amount > maxCentavos) {
      throw ArgumentError('Invalid opening cash amount');
    }
    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final now = clock().toUtc();
      final today = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'day_count',?,?,? FROM stores",
        [opId, seq, now.millisecondsSinceEpoch, today, 'opening-cash:$amount'],
      );
      final existing = await db.dayCountForDate(today).getSingleOrNull();
      if (existing == null) {
        await db.customStatement(
          'INSERT INTO day_counts (business_date, opening_cash, closing_cash, operation_id) VALUES (?,?,NULL,?)',
          [today, amount, opId],
        );
        return DayCountRecord(businessDate: today, openingCash: amount);
      } else {
        await db.customStatement(
          'UPDATE day_counts SET opening_cash = ?, operation_id = ? WHERE business_date = ?',
          [amount, opId, today],
        );
        return DayCountRecord(
          businessDate: today,
          openingCash: amount,
          closingCash: existing.closingCash,
        );
      }
    });
  }

  @override
  Future<DayCountRecord> setClosingCash(int amount) async {
    if (amount < 0 || amount > maxCentavos) {
      throw ArgumentError('Invalid closing cash amount');
    }
    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final now = clock().toUtc();
      final today = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'day_count',?,?,? FROM stores",
        [opId, seq, now.millisecondsSinceEpoch, today, 'closing-cash:$amount'],
      );
      final existing = await db.dayCountForDate(today).getSingleOrNull();
      if (existing == null) {
        await db.customStatement(
          'INSERT INTO day_counts (business_date, opening_cash, closing_cash, operation_id) VALUES (?,NULL,?,?)',
          [today, amount, opId],
        );
        return DayCountRecord(businessDate: today, closingCash: amount);
      } else {
        await db.customStatement(
          'UPDATE day_counts SET closing_cash = ?, operation_id = ? WHERE business_date = ?',
          [amount, opId, today],
        );
        return DayCountRecord(
          businessDate: today,
          openingCash: existing.openingCash,
          closingCash: amount,
        );
      }
    });
  }

  @override
  Future<OwnerMoveRecord> recordOwnerCashMove(OwnerCashMoveInput input) async {
    if (input.kind == OwnerMoveKind.personalConsumption ||
        input.amount <= 0 ||
        input.amount > maxCentavos) {
      throw ArgumentError('Invalid owner cash movement');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final today = manilaDay(now);
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, notes) SELECT ?,id,?,'owner_move',?,?,?,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          today,
          'owner:${input.kind.code}:${input.amount}',
          notesOrNull,
        ],
      );
      await db.customStatement(
        'INSERT INTO owner_moves (id, kind, amount, stock_move_id, notes) VALUES (?,?,?,NULL,?)',
        [opId, input.kind.code, input.amount, notesOrNull],
      );
      return OwnerMoveRecord(
        operationId: opId,
        sequence: seq,
        kind: input.kind,
        amount: input.amount,
        notes: notesOrNull,
        businessDate: today,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<OwnerMoveRecord> recordPersonalConsumption(
    PersonalConsumptionInput input,
  ) async {
    if (input.pieces <= 0) {
      throw ArgumentError('Pieces must be positive');
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final rows = await db.catalogRows().get();
      final productRow = rows
          .where((r) => r.productId == input.productId)
          .firstOrNull;
      if (productRow == null || productRow.tracked != 1) {
        throw ArgumentError('Product must be tracked for personal consumption');
      }
      final valuations = await _loadValuations();
      final currentVal =
          valuations[input.productId] ??
          const InventoryValuation(pieces: 0, knownValue: 0);
      if (input.pieces > currentVal.pieces) {
        throw ArgumentError('Consumption quantity exceeds available stock');
      }
      final allocated = currentVal.hasKnownCost
          ? currentVal.allocateSaleCost(input.pieces)
          : null;

      final now = clock().toUtc();
      final recordedAt = now.millisecondsSinceEpoch;
      final today = manilaDay(now);
      final opId = ids.v4();
      final stockMoveId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, notes) SELECT ?,id,?,'owner_move',?,?,?,? FROM stores",
        [
          opId,
          seq,
          recordedAt,
          today,
          'owner:personal:${input.productId}:${input.pieces}',
          notesOrNull,
        ],
      );
      await db.customStatement(
        "INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,?,?,0,'personal_consumption')",
        [
          stockMoveId,
          opId,
          input.productId,
          -input.pieces,
          allocated != null ? -allocated : null,
        ],
      );
      await db.customStatement(
        "INSERT INTO owner_moves (id, kind, amount, stock_move_id, notes) VALUES (?,'personal_consumption',?,?,?)",
        [opId, allocated, stockMoveId, notesOrNull],
      );
      return OwnerMoveRecord(
        operationId: opId,
        sequence: seq,
        kind: OwnerMoveKind.personalConsumption,
        amount: allocated,
        productId: input.productId,
        productName: productRow.name,
        piecesRemoved: input.pieces,
        notes: notesOrNull,
        businessDate: today,
        recordedAt: recordedAt,
      );
    });
  }

  @override
  Future<List<OwnerMoveRecord>> listOwnerMoves() async {
    final rows = await db.ownerMoveHistory().get();
    return [
      for (final r in rows)
        OwnerMoveRecord(
          operationId: r.id,
          sequence: r.seq,
          kind: OwnerMoveKind.fromCode(r.kind),
          amount: r.amount,
          productId: r.productId,
          productName: r.productName,
          piecesRemoved: r.piecesDelta != null ? -r.piecesDelta! : null,
          notes: r.notes,
          businessDate: r.businessDate,
          recordedAt: r.recordedAt,
        ),
    ];
  }

  @override
  Future<StoreReport> buildReport(
    ReportDateRange range, {
    bool isPremium = false,
  }) async {
    final todayStr = manilaDay(clock().toUtc());
    final effective = clampRangeForPlan(
      range,
      today: parseIsoDate(todayStr),
      isPremium: isPremium,
    );
    final products = await listProducts();
    final customers = await listCustomers();
    final inventoryRows = [
      for (final p in products)
        if (p.tracked)
          InventoryReportRow(
            productId: p.id,
            productName: p.name,
            available: p.available ?? 0,
            inventoryValue: p.inventoryValue,
            movingAverageCost: p.movingAverageCost,
            lowStockThreshold: p.lowStockThreshold,
          ),
    ];
    final customerBalances = [
      for (final c in customers)
        if (c.balance != 0)
          CustomerBalanceRow(nickname: c.nickname, balance: c.balance),
    ]..sort((a, b) => b.balance.compareTo(a.balance));
    final currentTotalUtang = customers.fold<int>(0, (s, c) => s + c.balance);

    if (effective.emptyBeforeCutoff) {
      return StoreReport(
        range: effective,
        saleCount: 0,
        salesTotal: 0,
        knownCogs: 0,
        knownGrossProfit: 0,
        unknownCostSales: 0,
        expensesTotal: 0,
        inventoryLosses: 0,
        cashSales: 0,
        gcashSales: 0,
        mayaSales: 0,
        newUtangSales: 0,
        cashRepaymentsNet: 0,
        digitalRepaymentsNet: 0,
        expensesByCategory: const [],
        currentTotalUtang: currentTotalUtang,
        customerBalances: customerBalances,
        cashPurchases: 0,
        cashExpenses: 0,
        ownerCapitalIn: 0,
        ownerCashWithdrawals: 0,
        withdrawalInKind: 0,
        productSales: const [],
        inventory: inventoryRows,
      );
    }

    final vars = [
      Variable.withString(effective.effectiveStart),
      Variable.withString(effective.effectiveEnd),
    ];

    final salesRow = await db.customSelect('''
SELECT
 COUNT(s.id) AS sale_count,
 COALESCE(SUM(s.total), 0) AS sales_total,
 COALESCE(SUM(CASE WHEN p.method='cash' THEN p.applied ELSE 0 END), 0) AS cash_sales,
 COALESCE(SUM(CASE WHEN p.method='gcash' THEN p.applied ELSE 0 END), 0) AS gcash_sales,
 COALESCE(SUM(CASE WHEN p.method='maya' THEN p.applied ELSE 0 END), 0) AS maya_sales
FROM operations o
JOIN sales s ON s.id=o.id
LEFT JOIN payments p ON p.id=o.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final returnsRow = await db.customSelect('''
SELECT
 COALESCE(SUM(r.total), 0) AS returns_total,
 COALESCE(SUM(r.cash_refunded), 0) AS cash_refunded
FROM operations o
JOIN returns r ON r.id=o.id
WHERE o.kind='sale_return' AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final newUtangRow = await db.customSelect('''
SELECT COALESCE(SUM(d.amount_delta), 0) AS new_utang
FROM operations o
JOIN debt_entries d ON d.operation_id=o.id
WHERE o.kind='sale' AND d.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final costRow = await db.customSelect('''
SELECT
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_cost FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.cost_total
   ELSE 0
  END
 ), 0) AS known_cogs,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_profit FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.revenue - c.cost_total
   ELSE 0
  END
 ), 0) AS known_profit,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id) THEN 0
   WHEN c.status!='known' THEN c.revenue
   ELSE 0
  END
 ), 0) AS unknown_cost_sales
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
JOIN cost_parts c ON c.line_id=l.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final repayRow = await db.customSelect('''
SELECT
 COALESCE(SUM(CASE WHEN o.kind='repayment' AND p.method='cash' THEN p.applied ELSE 0 END), 0)
  - COALESCE(SUM(CASE WHEN o.kind='repayment_reversal' AND orig_p.method='cash' THEN orig_p.applied ELSE 0 END), 0) AS cash_repay,
 COALESCE(SUM(CASE WHEN o.kind='repayment' AND p.method IN ('gcash','maya') THEN p.received ELSE 0 END), 0)
  - COALESCE(SUM(CASE WHEN o.kind='repayment_reversal' AND orig_p.method IN ('gcash','maya') THEN orig_p.received ELSE 0 END), 0)
  - COALESCE(SUM(CASE WHEN o.kind='refund_settlement' THEN st.amount ELSE 0 END), 0) AS digital_repay
FROM operations o
LEFT JOIN payments p ON p.id=o.id
LEFT JOIN payments orig_p ON orig_p.id=o.reverses_id
LEFT JOIN settlements st ON st.id=o.id
WHERE o.kind IN ('repayment','repayment_reversal','refund_settlement') AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final expenseCatRows = await db.customSelect('''
SELECT
 e.category,
 COUNT(e.id) AS entry_count,
 COALESCE(SUM(CASE WHEN e.method='cash' THEN e.amount ELSE 0 END), 0) AS cash_total,
 COALESCE(SUM(CASE WHEN e.method IN ('gcash','maya') THEN e.amount ELSE 0 END), 0) AS digital_total,
 COALESCE(SUM(e.amount), 0) AS total
FROM operations o
JOIN expenses e ON e.id=o.id
WHERE o.kind='expense'
 AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations ec WHERE ec.kind='expense_correction' AND ec.reverses_id=o.id)
GROUP BY e.category
ORDER BY total DESC, e.category ASC
''', variables: vars).get();

    final expensesByCategory = [
      for (final r in expenseCatRows)
        ExpenseCategorySummary(
          category: r.read<String>('category'),
          count: r.read<int>('entry_count'),
          cashTotal: r.read<int>('cash_total'),
          digitalTotal: r.read<int>('digital_total'),
          total: r.read<int>('total'),
        ),
    ];
    final expensesTotal = expensesByCategory.fold<int>(
      0,
      (s, c) => s + c.total,
    );
    final cashExpenses = expensesByCategory.fold<int>(
      0,
      (s, c) => s + c.cashTotal,
    );

    final lossRow = await db.customSelect('''
SELECT COALESCE(SUM(CASE WHEN m.value_delta IS NOT NULL AND m.value_delta < 0 THEN -m.value_delta ELSE 0 END), 0) AS loss_total
FROM operations o
JOIN stock_moves m ON m.operation_id=o.id
WHERE o.kind='stock_adjustment'
 AND m.adjustment_kind IN ('expired','damaged','missing')
 AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final purchaseRow = await db.customSelect('''
SELECT COALESCE(SUM(CASE WHEN p.method='cash' THEN p.total ELSE 0 END), 0) AS cash_purchases
FROM operations o
JOIN purchases p ON p.id=o.id
WHERE o.kind='purchase' AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final ownerRow = await db.customSelect('''
SELECT
 COALESCE(SUM(CASE WHEN m.kind='capital_in' THEN m.amount ELSE 0 END), 0) AS capital_in,
 COALESCE(SUM(CASE WHEN m.kind='cash_withdrawal' THEN m.amount ELSE 0 END), 0) AS cash_withdrawal,
 COALESCE(SUM(CASE WHEN m.kind='personal_consumption' AND m.amount IS NOT NULL THEN m.amount ELSE 0 END), 0) AS withdrawal_in_kind
FROM operations o
JOIN owner_moves m ON m.id=o.id
WHERE o.kind='owner_move' AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final productSalesRows = await db.customSelect('''
SELECT
 l.name_snapshot,
 COALESCE(SUM(l.quantity * l.factor), 0) AS pieces_sold,
 COALESCE(SUM(l.quantity * l.unit_price), 0) AS revenue
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
WHERE o.kind='sale'
  AND o.business_date >= ? AND o.business_date <= ?
  AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
GROUP BY l.name_snapshot
ORDER BY revenue DESC, l.name_snapshot ASC
''', variables: vars).get();

    int? openingCash;
    int? closingCash;
    if (effective.effectiveStart == effective.effectiveEnd) {
      final dc = await db
          .dayCountForDate(effective.effectiveStart)
          .getSingleOrNull();
      openingCash = dc?.openingCash;
      closingCash = dc?.closingCash;
    }

    final retAdj = await _loadReturnAdjustments(
      effective.effectiveStart,
      effective.effectiveEnd,
    );
    final adjustedProductSales = <ProductSalesRow>[];
    for (final r in productSalesRows) {
      final name = r.read<String>('name_snapshot');
      final ret = retAdj.byNameSnapshot[name];
      final netPieces = r.read<int>('pieces_sold') - (ret?.pieces ?? 0);
      final netRevenue = r.read<int>('revenue') - (ret?.revenue ?? 0);
      if (netPieces <= 0 && netRevenue <= 0) continue;
      adjustedProductSales.add(
        ProductSalesRow(
          productName: name,
          piecesSold: netPieces,
          revenue: netRevenue,
        ),
      );
    }

    return StoreReport(
      range: effective,
      saleCount: salesRow.read<int>('sale_count'),
      salesTotal:
          salesRow.read<int>('sales_total') -
          returnsRow.read<int>('returns_total'),
      knownCogs: costRow.read<int>('known_cogs') - retAdj.returnedResalableCogs,
      knownGrossProfit:
          costRow.read<int>('known_profit') - retAdj.returnedProfitDelta,
      unknownCostSales:
          (costRow.read<int>('unknown_cost_sales') -
                  retAdj.returnedUnknownCostSales)
              .clamp(0, 1 << 62),
      expensesTotal: expensesTotal,
      inventoryLosses: lossRow.read<int>('loss_total'),
      cashSales:
          salesRow.read<int>('cash_sales') -
          returnsRow.read<int>('cash_refunded'),
      gcashSales: salesRow.read<int>('gcash_sales'),
      mayaSales: salesRow.read<int>('maya_sales'),
      newUtangSales: newUtangRow.read<int>('new_utang'),
      cashRepaymentsNet: repayRow.read<int>('cash_repay'),
      digitalRepaymentsNet: repayRow.read<int>('digital_repay'),
      expensesByCategory: expensesByCategory,
      currentTotalUtang: currentTotalUtang,
      customerBalances: customerBalances,
      cashPurchases: purchaseRow.read<int>('cash_purchases'),
      cashExpenses: cashExpenses,
      ownerCapitalIn: ownerRow.read<int>('capital_in'),
      ownerCashWithdrawals: ownerRow.read<int>('cash_withdrawal'),
      withdrawalInKind: ownerRow.read<int>('withdrawal_in_kind'),
      openingCash: openingCash,
      closingCash: closingCash,
      productSales: adjustedProductSales,
      inventory: inventoryRows,
    );
  }

  Future<
    ({
      int returnedResalableCogs,
      int returnedProfitDelta,
      int returnedUnknownCostSales,
      Map<String, int> profitDeltaByDate,
      Map<
        String,
        ({
          int pieces,
          int revenue,
          int resalableCogs,
          int profitDelta,
          int unknownCostSales,
        })
      >
      byProductKey,
      Map<String, ({int pieces, int revenue})> byNameSnapshot,
    })
  >
  _loadReturnAdjustments(String startDate, String endDate) async {
    final rows = await db
        .customSelect(
          '''
SELECT
 o.business_date,
 COALESCE(l.product_id, 'quick:' || l.name_snapshot) AS product_key,
 l.name_snapshot,
 l.quantity AS line_qty,
 l.factor AS line_factor,
 rl.quantity AS ret_qty,
 rl.amount AS ret_amount,
 rl.resalable AS resalable,
 COALESCE((
  SELECT SUM(
   CASE
    WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id) OR c.status='known'
     THEN c.revenue
    ELSE 0
   END
  )
  FROM cost_parts c WHERE c.line_id=l.id
 ), 0) AS line_known_rev,
 COALESCE((
  SELECT SUM(
   CASE
    WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
     THEN (SELECT cr.revised_cost FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
    WHEN c.status='known' THEN c.cost_total
    ELSE 0
   END
  )
  FROM cost_parts c WHERE c.line_id=l.id
 ), 0) AS line_known_cost
FROM operations o
JOIN returns r ON r.id=o.id
JOIN return_lines rl ON rl.return_id=r.id
JOIN sale_lines l ON l.id=rl.sale_line_id
WHERE o.kind='sale_return' AND o.business_date >= ? AND o.business_date <= ?
''',
          variables: [
            Variable.withString(startDate),
            Variable.withString(endDate),
          ],
        )
        .get();

    var returnedResalableCogs = 0;
    var returnedProfitDelta = 0;
    var returnedUnknownCostSales = 0;
    final profitDeltaByDate = <String, int>{};
    final byProductKey =
        <
          String,
          ({
            int pieces,
            int revenue,
            int resalableCogs,
            int profitDelta,
            int unknownCostSales,
          })
        >{};
    final byNameSnapshot = <String, ({int pieces, int revenue})>{};

    for (final row in rows) {
      final lineQty = row.read<int>('line_qty');
      if (lineQty <= 0) continue;
      final retQty = row.read<int>('ret_qty');
      final retAmt = row.read<int>('ret_amount');
      final retPieces = retQty * row.read<int>('line_factor');
      final resalable = row.read<int>('resalable') == 1;
      final lineKnownRev = row.read<int>('line_known_rev');
      final lineKnownCost = row.read<int>('line_known_cost');

      final retKnownRev =
          (BigInt.from(lineKnownRev) *
                  BigInt.from(retQty) ~/
                  BigInt.from(lineQty))
              .toInt();
      final retUnknownRev = (retAmt - retKnownRev).clamp(0, retAmt);
      final retKnownCost =
          (BigInt.from(lineKnownCost) *
                  BigInt.from(retQty) ~/
                  BigInt.from(lineQty))
              .toInt();

      final resalableCogs = resalable ? retKnownCost : 0;
      final profitDelta = resalable
          ? (retKnownRev - retKnownCost)
          : retKnownRev;

      returnedResalableCogs += resalableCogs;
      returnedProfitDelta += profitDelta;
      returnedUnknownCostSales += retUnknownRev;

      final date = row.read<String>('business_date');
      profitDeltaByDate[date] = (profitDeltaByDate[date] ?? 0) + profitDelta;

      final productKey = row.read<String>('product_key');
      final prevP = byProductKey[productKey];
      byProductKey[productKey] = (
        pieces: (prevP?.pieces ?? 0) + retPieces,
        revenue: (prevP?.revenue ?? 0) + retAmt,
        resalableCogs: (prevP?.resalableCogs ?? 0) + resalableCogs,
        profitDelta: (prevP?.profitDelta ?? 0) + profitDelta,
        unknownCostSales: (prevP?.unknownCostSales ?? 0) + retUnknownRev,
      );

      final name = row.read<String>('name_snapshot');
      final prevN = byNameSnapshot[name];
      byNameSnapshot[name] = (
        pieces: (prevN?.pieces ?? 0) + retPieces,
        revenue: (prevN?.revenue ?? 0) + retAmt,
      );
    }

    return (
      returnedResalableCogs: returnedResalableCogs,
      returnedProfitDelta: returnedProfitDelta,
      returnedUnknownCostSales: returnedUnknownCostSales,
      profitDeltaByDate: profitDeltaByDate,
      byProductKey: byProductKey,
      byNameSnapshot: byNameSnapshot,
    );
  }

  Future<
    ({
      int saleCount,
      int salesTotal,
      int cashSales,
      int gcashSales,
      int mayaSales,
      int utangSales,
      int knownProfit,
      int unknownCostSales,
    })
  >
  _analyticsPeriodTotals(String startDate, String endDate) async {
    final vars = [Variable.withString(startDate), Variable.withString(endDate)];
    final salesRow = await db.customSelect('''
SELECT
 COUNT(s.id) AS sale_count,
 COALESCE(SUM(s.total), 0) AS sales_total,
 COALESCE(SUM(CASE WHEN p.method='cash' THEN p.applied ELSE 0 END), 0) AS cash_sales,
 COALESCE(SUM(CASE WHEN p.method='gcash' THEN p.applied ELSE 0 END), 0) AS gcash_sales,
 COALESCE(SUM(CASE WHEN p.method='maya' THEN p.applied ELSE 0 END), 0) AS maya_sales
FROM operations o
JOIN sales s ON s.id=o.id
LEFT JOIN payments p ON p.id=o.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final returnsRow = await db.customSelect('''
SELECT
 COALESCE(SUM(r.total), 0) AS returns_total,
 COALESCE(SUM(r.cash_refunded), 0) AS cash_refunded
FROM operations o
JOIN returns r ON r.id=o.id
WHERE o.kind='sale_return' AND o.business_date >= ? AND o.business_date <= ?
''', variables: vars).getSingle();

    final utangRow = await db.customSelect('''
SELECT COALESCE(SUM(d.amount_delta), 0) AS new_utang
FROM operations o
JOIN debt_entries d ON d.operation_id=o.id
WHERE o.kind='sale' AND d.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final costRow = await db.customSelect('''
SELECT
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_profit FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.revenue - c.cost_total
   ELSE 0
  END
 ), 0) AS known_profit,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id) THEN 0
   WHEN c.status!='known' THEN c.revenue
   ELSE 0
  END
 ), 0) AS unknown_cost_sales
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
JOIN cost_parts c ON c.line_id=l.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
''', variables: vars).getSingle();

    final retAdj = await _loadReturnAdjustments(startDate, endDate);
    final returnsTotal = returnsRow.read<int>('returns_total');
    final cashRefunded = returnsRow.read<int>('cash_refunded');
    final netSales = (salesRow.read<int>('sales_total') - returnsTotal).clamp(
      0,
      1 << 62,
    );
    final netCash = (salesRow.read<int>('cash_sales') - cashRefunded).clamp(
      0,
      1 << 62,
    );

    return (
      saleCount: salesRow.read<int>('sale_count'),
      salesTotal: netSales,
      cashSales: netCash,
      gcashSales: salesRow.read<int>('gcash_sales'),
      mayaSales: salesRow.read<int>('maya_sales'),
      utangSales: utangRow.read<int>('new_utang'),
      knownProfit:
          costRow.read<int>('known_profit') - retAdj.returnedProfitDelta,
      unknownCostSales:
          (costRow.read<int>('unknown_cost_sales') -
                  retAdj.returnedUnknownCostSales)
              .clamp(0, 1 << 62),
    );
  }

  @override
  Future<StoreAnalytics> buildAnalytics(
    ReportDateRange range, {
    bool isPremium = false,
  }) async {
    final todayStr = manilaDay(clock().toUtc());
    final effective = clampRangeForPlan(
      range,
      today: parseIsoDate(todayStr),
      isPremium: isPremium,
    );
    final activeProducts = await listProducts();
    final productById = {for (final p in activeProducts) p.id: p};

    if (effective.emptyBeforeCutoff) {
      return StoreAnalytics(
        range: effective,
        saleCount: 0,
        salesTotal: 0,
        knownProfit: 0,
        unknownCostSales: 0,
        previousSaleCount: 0,
        previousSalesTotal: 0,
        previousKnownProfit: 0,
        dailyTrend: const [],
        hourlyBuckets: const [],
        paymentMix: const [],
        productPerformance: const [],
        categoryBreakdown: const [],
        slowMovers: [
          for (final p in activeProducts)
            SlowMoverRow(
              productId: p.id,
              productName: p.name,
              category: p.category,
              availableStock: p.tracked ? p.available : null,
            ),
        ],
        restockPriority: const [],
      );
    }

    final currentTotals = await _analyticsPeriodTotals(
      effective.effectiveStart,
      effective.effectiveEnd,
    );
    final prevRange = previousPeriodRange(effective);
    final previousTotals = await _analyticsPeriodTotals(
      prevRange.startDate,
      prevRange.endDate,
    );

    final vars = [
      Variable.withString(effective.effectiveStart),
      Variable.withString(effective.effectiveEnd),
    ];

    final dailySalesRows = await db.customSelect('''
SELECT
 o.business_date,
 COUNT(s.id) AS sale_count,
 COALESCE(SUM(s.total), 0) AS sales_total
FROM operations o
JOIN sales s ON s.id=o.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
GROUP BY o.business_date
ORDER BY o.business_date ASC
''', variables: vars).get();

    final dailyReturnRows = await db.customSelect('''
SELECT
 o.business_date,
 COALESCE(SUM(r.total), 0) AS returns_total
FROM operations o
JOIN returns r ON r.id=o.id
WHERE o.kind='sale_return' AND o.business_date >= ? AND o.business_date <= ?
GROUP BY o.business_date
''', variables: vars).get();
    final returnsByDate = {
      for (final r in dailyReturnRows)
        r.read<String>('business_date'): r.read<int>('returns_total'),
    };

    final dailyProfitRows = await db.customSelect('''
SELECT
 o.business_date,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_profit FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.revenue - c.cost_total
   ELSE 0
  END
 ), 0) AS known_profit
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
JOIN cost_parts c ON c.line_id=l.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
GROUP BY o.business_date
''', variables: vars).get();
    final profitByDate = {
      for (final r in dailyProfitRows)
        r.read<String>('business_date'): r.read<int>('known_profit'),
    };

    final analyticsRetAdj = await _loadReturnAdjustments(
      effective.effectiveStart,
      effective.effectiveEnd,
    );
    final byDate =
        <String, ({int salesTotal, int knownProfit, int saleCount})>{};
    for (final r in dailySalesRows) {
      final date = r.read<String>('business_date');
      final netSales = (r.read<int>('sales_total') - (returnsByDate[date] ?? 0))
          .clamp(0, 1 << 62);
      byDate[date] = (
        salesTotal: netSales,
        knownProfit:
            (profitByDate[date] ?? 0) -
            (analyticsRetAdj.profitDeltaByDate[date] ?? 0),
        saleCount: r.read<int>('sale_count'),
      );
    }

    final dailyTrend = buildContinuousDailyTrend(
      startIso: effective.effectiveStart,
      endIso: effective.effectiveEnd,
      byDate: byDate,
    );

    final hourlyRows = await db.customSelect('''
SELECT
 ((CAST(o.recorded_at / 1000 AS INTEGER) + 28800) % 86400) / 3600 AS pht_hour,
 COUNT(s.id) AS sale_count,
 COALESCE(SUM(
  MAX(0, s.total - COALESCE((SELECT SUM(r.total) FROM returns r WHERE r.sale_id=s.id), 0))
 ), 0) AS sales_total
FROM operations o
JOIN sales s ON s.id=o.id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
GROUP BY pht_hour
ORDER BY pht_hour ASC
''', variables: vars).get();
    final hourlyBuckets = [
      for (final r in hourlyRows)
        HourlySalesBucket(
          hour: r.read<int>('pht_hour'),
          salesTotal: r.read<int>('sales_total'),
          saleCount: r.read<int>('sale_count'),
        ),
    ];

    final productRows = await db.customSelect('''
SELECT
 COALESCE(l.product_id, 'quick:' || l.name_snapshot) AS product_key,
 l.product_id,
 MAX(l.name_snapshot) AS product_name,
 MAX(p.category) AS category,
 COALESCE(SUM(c.pieces), 0) AS pieces_sold,
 COALESCE(SUM(c.revenue), 0) AS revenue,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_cost FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.cost_total
   ELSE 0
  END
 ), 0) AS known_cogs,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id)
    THEN (SELECT cr.revised_profit FROM cost_revisions cr JOIN operations ro ON ro.id=cr.operation_id WHERE cr.part_id=c.id ORDER BY ro.seq DESC LIMIT 1)
   WHEN c.status='known' THEN c.revenue - c.cost_total
   ELSE 0
  END
 ), 0) AS known_profit,
 COALESCE(SUM(
  CASE
   WHEN EXISTS (SELECT 1 FROM cost_revisions cr WHERE cr.part_id=c.id) THEN 0
   WHEN c.status!='known' THEN c.revenue
   ELSE 0
  END
 ), 0) AS unknown_cost_revenue
FROM operations o
JOIN sale_lines l ON l.sale_id=o.id
JOIN cost_parts c ON c.line_id=l.id
LEFT JOIN products p ON p.id=l.product_id
WHERE o.kind='sale' AND o.business_date >= ? AND o.business_date <= ?
 AND NOT EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id)
GROUP BY product_key, l.product_id
ORDER BY revenue DESC, product_name ASC
''', variables: vars).get();

    final soldProductIds = <String>{};
    final soldByProductId = <String, ProductAnalyticsRow>{};
    final productPerformance = <ProductAnalyticsRow>[];
    for (final r in productRows) {
      final productKey = r.read<String>('product_key');
      final ret = analyticsRetAdj.byProductKey[productKey];
      final netPieces = r.read<int>('pieces_sold') - (ret?.pieces ?? 0);
      final netRevenue = r.read<int>('revenue') - (ret?.revenue ?? 0);
      final netCogs = r.read<int>('known_cogs') - (ret?.resalableCogs ?? 0);
      final netProfit = r.read<int>('known_profit') - (ret?.profitDelta ?? 0);
      final netUnknown =
          (r.read<int>('unknown_cost_revenue') - (ret?.unknownCostSales ?? 0))
              .clamp(0, 1 << 62);
      if (netPieces <= 0 && netRevenue <= 0 && netCogs <= 0) continue;

      final pid = r.readNullable<String>('product_id');
      final active = pid != null ? productById[pid] : null;
      if (pid != null) soldProductIds.add(pid);
      final row = ProductAnalyticsRow(
        productKey: productKey,
        productId: pid,
        productName: active?.name ?? r.read<String>('product_name'),
        category: active?.category ?? r.readNullable<String>('category'),
        piecesSold: netPieces,
        revenue: netRevenue,
        knownCogs: netCogs,
        knownProfit: netProfit,
        unknownCostRevenue: netUnknown,
        availableStock: active != null && active.tracked
            ? active.available
            : null,
        lowStockThreshold: active?.lowStockThreshold,
      );
      productPerformance.add(row);
      if (pid != null) soldByProductId[pid] = row;
    }

    final slowMovers = [
      for (final p in activeProducts)
        if (!soldProductIds.contains(p.id))
          SlowMoverRow(
            productId: p.id,
            productName: p.name,
            category: p.category,
            availableStock: p.tracked ? p.available : null,
          ),
    ];

    final restockPriority =
        <ProductAnalyticsRow>[
          for (final p in activeProducts)
            if (p.tracked && p.isLowStock)
              soldByProductId[p.id] ??
                  ProductAnalyticsRow(
                    productKey: p.id,
                    productId: p.id,
                    productName: p.name,
                    category: p.category,
                    piecesSold: 0,
                    revenue: 0,
                    knownCogs: 0,
                    knownProfit: 0,
                    unknownCostRevenue: 0,
                    availableStock: p.available ?? 0,
                    lowStockThreshold: p.lowStockThreshold,
                  ),
        ]..sort((a, b) {
          final bySold = b.piecesSold.compareTo(a.piecesSold);
          if (bySold != 0) return bySold;
          return (a.availableStock ?? 0).compareTo(b.availableStock ?? 0);
        });

    return StoreAnalytics(
      range: effective,
      saleCount: currentTotals.saleCount,
      salesTotal: currentTotals.salesTotal,
      knownProfit: currentTotals.knownProfit,
      unknownCostSales: currentTotals.unknownCostSales,
      previousSaleCount: previousTotals.saleCount,
      previousSalesTotal: previousTotals.salesTotal,
      previousKnownProfit: previousTotals.knownProfit,
      dailyTrend: dailyTrend,
      hourlyBuckets: hourlyBuckets,
      paymentMix: buildPaymentMix(
        cash: currentTotals.cashSales,
        gcash: currentTotals.gcashSales,
        maya: currentTotals.mayaSales,
        utang: currentTotals.utangSales,
      ),
      productPerformance: productPerformance,
      categoryBreakdown: buildCategoryBreakdown(productPerformance),
      slowMovers: slowMovers,
      restockPriority: restockPriority,
    );
  }

  @override
  Future<OwnerLockConfig> getOwnerLockConfig() async {
    final rows = await db
        .customSelect('SELECT setting_key, setting_value FROM app_settings')
        .get();
    final map = {
      for (final r in rows)
        r.read<String>('setting_key'): r.read<String>('setting_value'),
    };
    return OwnerLockConfig(
      enabled: map['lock_enabled'] == '1',
      biometricEnabled: map['lock_biometric'] == '1',
      pinSalt: map['lock_pin_salt'],
      pinHash: map['lock_pin_hash'],
    );
  }

  @override
  Future<void> saveOwnerLockConfig(OwnerLockConfig config) async {
    await db.transaction(() async {
      Future<void> put(String k, String? v) async {
        if (v == null) {
          await db.customStatement(
            'DELETE FROM app_settings WHERE setting_key = ?',
            [k],
          );
        } else {
          await db.customStatement(
            'INSERT OR REPLACE INTO app_settings (setting_key, setting_value) VALUES (?,?)',
            [k, v],
          );
        }
      }

      await put('lock_enabled', config.enabled ? '1' : '0');
      await put('lock_biometric', config.biometricEnabled ? '1' : '0');
      await put('lock_pin_salt', config.pinSalt);
      await put('lock_pin_hash', config.pinHash);
    });
  }

  @override
  Future<SaleDetailRecord?> getSaleDetail(String saleId) async {
    final header = await db
        .customSelect(
          '''
SELECT o.id, o.seq, o.business_date, s.total, s.customer_id, c.nickname AS customer_nickname,
 p.method AS payment_method,
 EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id) AS is_voided
FROM operations o
JOIN sales s ON s.id=o.id
LEFT JOIN customers c ON c.id=s.customer_id
LEFT JOIN payments p ON p.id=o.id
WHERE o.id = ? AND o.kind = 'sale'
''',
          variables: [Variable.withString(saleId)],
        )
        .getSingleOrNull();
    if (header == null) return null;

    final lineRows = await db
        .customSelect(
          '''
SELECT l.id, l.name_snapshot, l.unit_label, l.factor, l.quantity, l.unit_price,
 COALESCE((SELECT SUM(rl.quantity) FROM return_lines rl WHERE rl.sale_line_id=l.id), 0) AS returned_qty
FROM sale_lines l
WHERE l.sale_id = ?
ORDER BY l.position ASC
''',
          variables: [Variable.withString(saleId)],
        )
        .get();

    return SaleDetailRecord(
      saleId: header.read<String>('id'),
      sequence: header.read<int>('seq'),
      businessDate: header.read<String>('business_date'),
      total: header.read<int>('total'),
      isVoided: header.read<int>('is_voided') == 1,
      customerId: header.readNullable<String>('customer_id'),
      customerNickname: header.readNullable<String>('customer_nickname'),
      paymentMethod: header.readNullable<String>('payment_method'),
      lines: [
        for (final r in lineRows)
          SaleLineDetail(
            id: r.read<String>('id'),
            productName: r.read<String>('name_snapshot'),
            unitLabel: r.read<String>('unit_label'),
            factor: r.read<int>('factor'),
            quantity: r.read<int>('quantity'),
            returnedQuantity: r.read<int>('returned_qty'),
            unitPrice: r.read<int>('unit_price'),
          ),
      ],
    );
  }

  @override
  Future<void> voidSale(VoidSaleInput input) async {
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final origOp = await (db.select(
        db.operations,
      )..where((o) => o.id.equals(input.saleOperationId))).getSingleOrNull();
      if (origOp == null || origOp.kind != 'sale') {
        throw SaleCorrectionConflict.notASale;
      }
      final existingVoid =
          await (db.select(db.operations)
                ..where((o) => o.reversesId.equals(input.saleOperationId)))
              .getSingleOrNull();
      if (existingVoid != null) {
        throw SaleCorrectionConflict.alreadyVoided;
      }
      final existingReturn = await db
          .customSelect(
            'SELECT 1 FROM returns WHERE sale_id = ? LIMIT 1',
            variables: [Variable.withString(input.saleOperationId)],
          )
          .getSingleOrNull();
      if (existingReturn != null) {
        throw SaleCorrectionConflict.hasReturns;
      }

      final now = clock().toUtc();
      final voidOpId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id) SELECT ?,id,?,'sale_void',?,?,?,?,?,? FROM stores",
        [
          voidOpId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'void:${input.saleOperationId}:${input.reason.code}',
          input.reason.code,
          notesOrNull,
          input.saleOperationId,
        ],
      );

      // Restore tracked stock movements for the voided sale.
      final saleMoves = await db
          .customSelect(
            'SELECT product_id, pieces_delta, value_delta FROM stock_moves WHERE operation_id = ? AND sale_line_id IS NOT NULL',
            variables: [Variable.withString(input.saleOperationId)],
          )
          .get();
      for (final m in saleMoves) {
        final piecesDelta = -m.read<int>('pieces_delta');
        final val = m.readNullable<int>('value_delta');
        await db.customStatement(
          "INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,?,?,0,'sale_void')",
          [
            ids.v4(),
            voidOpId,
            m.read<String>('product_id'),
            piecesDelta,
            val != null ? -val : null,
          ],
        );
      }

      // Reverse any utang debt created by the voided sale.
      final debtRows = await db
          .customSelect(
            "SELECT customer_id, amount_delta FROM debt_entries WHERE operation_id = ? AND kind = 'sale'",
            variables: [Variable.withString(input.saleOperationId)],
          )
          .get();
      for (final d in debtRows) {
        await db.customStatement(
          "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'sale_void',?,0)",
          [
            ids.v4(),
            voidOpId,
            d.read<String>('customer_id'),
            -d.read<int>('amount_delta'),
          ],
        );
      }
    });
  }

  @override
  Future<SavedReturn> returnSale(ReturnSaleInput input) async {
    if (input.lines.isEmpty) {
      throw SaleCorrectionConflict.emptyReturn;
    }
    final cleanNotes = input.notes?.trim();
    final notesOrNull = (cleanNotes != null && cleanNotes.isNotEmpty)
        ? cleanNotes
        : null;

    return db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      final saleRow = await db
          .customSelect(
            '''
SELECT o.id, o.kind, s.customer_id,
 EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id) AS is_voided
FROM operations o
JOIN sales s ON s.id=o.id
WHERE o.id = ?
''',
            variables: [Variable.withString(input.saleOperationId)],
          )
          .getSingleOrNull();
      if (saleRow == null || saleRow.read<String>('kind') != 'sale') {
        throw SaleCorrectionConflict.notASale;
      }
      if (saleRow.read<int>('is_voided') == 1) {
        throw SaleCorrectionConflict.alreadyVoided;
      }

      final origLines = await db
          .customSelect(
            '''
SELECT l.id, l.product_id, l.factor, l.quantity, l.unit_price,
 COALESCE(p.tracked, 0) AS product_tracked,
 COALESCE((SELECT SUM(rl.quantity) FROM return_lines rl WHERE rl.sale_line_id=l.id), 0) AS returned_qty,
 (SELECT sm.value_delta FROM stock_moves sm WHERE sm.sale_line_id=l.id LIMIT 1) AS stock_val_delta
FROM sale_lines l
LEFT JOIN products p ON p.id=l.product_id
WHERE l.sale_id = ?
''',
            variables: [Variable.withString(input.saleOperationId)],
          )
          .get();
      final byLineId = {for (final r in origLines) r.read<String>('id'): r};

      final requestedByLine = <String, int>{};
      var returnTotal = 0;
      for (final req in input.lines) {
        final orig = byLineId[req.saleLineId];
        if (orig == null || req.quantity <= 0) {
          throw SaleCorrectionConflict.exceedsReturnableQuantity;
        }
        final already = orig.read<int>('returned_qty');
        final prevReq = requestedByLine[req.saleLineId] ?? 0;
        if (already + prevReq + req.quantity > orig.read<int>('quantity')) {
          throw SaleCorrectionConflict.exceedsReturnableQuantity;
        }
        requestedByLine[req.saleLineId] = prevReq + req.quantity;
        returnTotal += req.quantity * orig.read<int>('unit_price');
      }

      final customerId = saleRow.readNullable<String>('customer_id');
      ReturnSettlement settlement;
      if (customerId != null) {
        final cust = (await db.customerRows().get()).firstWhere(
          (c) => c.id == customerId,
        );
        settlement = settleReturnAgainstDebt(
          returnTotal: returnTotal,
          currentCustomerBalance: cust.balance,
        );
      } else {
        settlement = ReturnSettlement(
          returnTotal: returnTotal,
          debtApplied: 0,
          refundDue: returnTotal,
        );
      }

      final cashRefunded = input.payCashRefundNow ? settlement.refundDue : 0;
      final now = clock().toUtc();
      final opId = ids.v4();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest, notes) SELECT ?,id,?,'sale_return',?,?,?,? FROM stores",
        [
          opId,
          seq,
          now.millisecondsSinceEpoch,
          manilaDay(now),
          'ret:${input.saleOperationId}:$returnTotal:$seq',
          notesOrNull,
        ],
      );
      await db.customStatement(
        'INSERT INTO returns (id, sale_id, total, debt_applied, refund_due, cash_refunded) VALUES (?,?,?,?,?,?)',
        [
          opId,
          input.saleOperationId,
          returnTotal,
          settlement.debtApplied,
          settlement.refundDue,
          cashRefunded,
        ],
      );

      for (final req in input.lines) {
        final orig = byLineId[req.saleLineId]!;
        final lineAmount = req.quantity * orig.read<int>('unit_price');
        await db.customStatement(
          'INSERT INTO return_lines (id, return_id, sale_line_id, quantity, reason, resalable, amount) VALUES (?,?,?,?,?,?,?)',
          [
            ids.v4(),
            opId,
            req.saleLineId,
            req.quantity,
            req.reason.code,
            req.resalable ? 1 : 0,
            lineAmount,
          ],
        );

        final productId = orig.readNullable<String>('product_id');
        final productTracked = orig.read<int>('product_tracked') == 1;
        if (req.resalable && productId != null && productTracked) {
          final piecesBack = req.quantity * orig.read<int>('factor');
          final origStockVal = orig.readNullable<int>('stock_val_delta');
          final origTotalPieces =
              orig.read<int>('quantity') * orig.read<int>('factor');
          int? restoredVal;
          if (origStockVal != null && origStockVal < 0 && origTotalPieces > 0) {
            restoredVal =
                (BigInt.from(-origStockVal) *
                        BigInt.from(piecesBack) ~/
                        BigInt.from(origTotalPieces))
                    .toInt();
          }
          await db.customStatement(
            "INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,?,?,0,'sale_return')",
            [ids.v4(), opId, productId, piecesBack, restoredVal],
          );
        }
      }

      if (settlement.debtApplied > 0 && customerId != null) {
        await db.customStatement(
          "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'return_credit',?,0)",
          [ids.v4(), opId, customerId, -settlement.debtApplied],
        );
      }

      return SavedReturn(
        operationId: opId,
        sequence: seq,
        saleId: input.saleOperationId,
        total: returnTotal,
        debtApplied: settlement.debtApplied,
        refundDue: settlement.refundDue,
        cashRefunded: cashRefunded,
      );
    });
  }

  @override
  Future<List<FinancialHistoryEntry>> listFinancialHistory() async {
    final rows = await db.customSelect('''
SELECT o.id, o.seq, o.kind, o.business_date, o.recorded_at, o.reason_code, o.notes,
 rev_orig.seq AS reverses_seq,
 s.total AS sale_total,
 p.method AS pay_method,
 p.applied AS pay_applied,
 pur.total AS pur_total,
 pur.supplier AS pur_supplier,
 pur.method AS pur_method,
 exp.category AS exp_category,
 exp.amount AS exp_amount,
 exp.method AS exp_method,
 ret.total AS ret_total,
 ret.debt_applied AS ret_debt,
 ret.refund_due AS ret_refund,
 ret_sale_op.seq AS ret_sale_seq,
 om.kind AS owner_kind,
 om.amount AS owner_amount,
 pc.old_price AS pc_old,
 pc.new_price AS pc_new,
 pc_prod.name AS pc_product,
 pc_unit.label AS pc_unit,
 de.amount_delta AS debt_delta,
 cust.nickname AS debt_customer,
 EXISTS (SELECT 1 FROM operations v WHERE v.kind='sale_void' AND v.reverses_id=o.id) AS is_voided
FROM operations o
LEFT JOIN operations rev_orig ON rev_orig.id=o.reverses_id
LEFT JOIN sales s ON s.id=o.id
LEFT JOIN payments p ON p.id=o.id
LEFT JOIN purchases pur ON pur.id=o.id
LEFT JOIN expenses exp ON exp.id=o.id
LEFT JOIN returns ret ON ret.id=o.id
LEFT JOIN operations ret_sale_op ON ret_sale_op.id=ret.sale_id
LEFT JOIN owner_moves om ON om.id=o.id
LEFT JOIN price_changes pc ON pc.operation_id=o.id
LEFT JOIN units pc_unit ON pc_unit.id=pc.unit_id
LEFT JOIN products pc_prod ON pc_prod.id=pc_unit.product_id
LEFT JOIN debt_entries de ON de.operation_id=o.id
LEFT JOIN customers cust ON cust.id=de.customer_id
WHERE o.kind != 'opening'
ORDER BY o.seq DESC
''').get();

    final seen = <String>{};
    final result = <FinancialHistoryEntry>[];
    for (final r in rows) {
      final id = r.read<String>('id');
      if (!seen.add(id)) continue;
      final seq = r.read<int>('seq');
      final kind = r.read<String>('kind');
      final isVoided = r.read<int>('is_voided') == 1;
      final revSeq = r.readNullable<int>('reverses_seq');
      final retSaleSeq = r.readNullable<int>('ret_sale_seq');

      String title;
      String summary;
      int? amount;
      int? refSeq = revSeq ?? retSaleSeq;

      switch (kind) {
        case 'sale':
          amount = r.readNullable<int>('sale_total');
          final m = r.readNullable<String>('pay_method') ?? 'utang';
          title = isVoided ? 'Sale #$seq (VOIDED)' : 'Sale #$seq';
          summary = 'Method: $m';
        case 'sale_void':
          title = 'Void of Sale #${revSeq ?? '?'}';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        case 'sale_return':
          amount = r.readNullable<int>('ret_total');
          title = 'Return on Sale #${retSaleSeq ?? '?'}';
          final debtApp = r.readNullable<int>('ret_debt') ?? 0;
          final refDue = r.readNullable<int>('ret_refund') ?? 0;
          summary = 'Debt reduced ${pesos(debtApp)} · Refund ${pesos(refDue)}';
        case 'purchase':
          amount = r.readNullable<int>('pur_total');
          final sup = r.readNullable<String>('pur_supplier');
          title = 'Purchase #$seq';
          summary =
              '${r.readNullable<String>('pur_method') ?? 'cash'}${sup != null ? ' · $sup' : ''}';
        case 'price_change':
          final prod = r.readNullable<String>('pc_product') ?? 'Product';
          final unit = r.readNullable<String>('pc_unit') ?? 'piece';
          final oldP = r.readNullable<int>('pc_old') ?? 0;
          final newP = r.readNullable<int>('pc_new') ?? 0;
          title = 'Price change · $prod ($unit)';
          summary = '${pesos(oldP)} → ${pesos(newP)}';
          amount = newP;
        case 'stock_adjustment':
          title = 'Stock adjustment #$seq';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        case 'debt_opening':
          amount = r.readNullable<int>('debt_delta');
          title =
              'Opening utang · ${r.readNullable<String>('debt_customer') ?? ''}';
          summary = 'Notebook balance';
        case 'debt_correction':
          amount = r.readNullable<int>('debt_delta');
          title =
              'Utang adjustment · ${r.readNullable<String>('debt_customer') ?? ''}';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        case 'repayment':
          amount = r.readNullable<int>('pay_applied');
          title =
              'Utang repayment · ${r.readNullable<String>('debt_customer') ?? ''}';
          summary = 'Method: ${r.readNullable<String>('pay_method') ?? 'cash'}';
        case 'repayment_reversal':
          amount = r.readNullable<int>('debt_delta');
          title = 'Reversal of Repayment #${revSeq ?? '?'}';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        case 'expense':
          amount = r.readNullable<int>('exp_amount');
          title = 'Expense · ${r.readNullable<String>('exp_category') ?? ''}';
          summary = 'Method: ${r.readNullable<String>('exp_method') ?? 'cash'}';
        case 'owner_move':
          amount = r.readNullable<int>('owner_amount');
          title = 'Owner move (${r.readNullable<String>('owner_kind') ?? ''})';
          summary = r.readNullable<String>('notes') ?? 'Owner entry';
        case 'day_count':
          title = 'Drawer count #$seq';
          summary = r.read<String>('business_date');
        case 'refund_settlement':
          title = 'Digital refund settled #$seq';
          summary = r.read<String>('business_date');
        case 'cost_revision':
          title = 'Historical cost correction #$seq';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        case 'expense_correction':
          title = 'Expense correction (reverses #${revSeq ?? '?'})';
          summary = 'Reason: ${r.readNullable<String>('reason_code') ?? ''}';
        default:
          title = '$kind #$seq';
          summary = r.read<String>('business_date');
      }

      result.add(
        FinancialHistoryEntry(
          operationId: id,
          sequence: seq,
          kind: kind,
          businessDate: r.read<String>('business_date'),
          recordedAt: r.read<int>('recorded_at'),
          title: title,
          summary: summary,
          amount: amount,
          reasonCode: r.readNullable<String>('reason_code'),
          notes: r.readNullable<String>('notes'),
          referencesSequence: refSeq,
          isVoided: isVoided,
        ),
      );
    }
    return result;
  }

  static const _snapshotTables = <String>[
    'stores',
    'operations',
    'products',
    'units',
    'customers',
    'sales',
    'sale_lines',
    'cost_parts',
    'payments',
    'purchases',
    'purchase_lines',
    'price_changes',
    'returns',
    'return_lines',
    'stock_moves',
    'debt_entries',
    'expenses',
    'owner_moves',
    'day_counts',
    'refunds',
    'settlements',
    'cost_revisions',
  ];

  Future<Map<String, String>> _readSettings() async {
    final rows = await db
        .customSelect('SELECT setting_key, setting_value FROM app_settings')
        .get();
    return {
      for (final r in rows)
        r.read<String>('setting_key'): r.read<String>('setting_value'),
    };
  }

  Future<void> _putSetting(String key, String? value) async {
    if (value == null) {
      await db.customStatement(
        'DELETE FROM app_settings WHERE setting_key = ?',
        [key],
      );
    } else {
      await db.customStatement(
        'INSERT OR REPLACE INTO app_settings (setting_key, setting_value) VALUES (?,?)',
        [key, value],
      );
    }
  }

  static const _kProductCategoriesKey = 'product_categories_json';
  static const _kProductCategoryColorsKey = 'product_category_colors_json';

  Future<List<String>> _readSavedCategories() async {
    final map = await _readSettings();
    final raw = map[_kProductCategoriesKey];
    if (raw == null) return List<String>.of(kDefaultProductCategories);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return [
          for (final item in decoded)
            if (item is String && normalizeCategoryName(item).isNotEmpty)
              normalizeCategoryName(item),
        ];
      }
    } catch (_) {
      // Fallback to starter defaults if corrupted.
    }
    return List<String>.of(kDefaultProductCategories);
  }

  Future<Map<String, String>> _readCategoryColors() async {
    final map = await _readSettings();
    final raw = map[_kProductCategoryColorsKey];
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return {
          for (final e in decoded.entries)
            if (e.key is String &&
                e.value is String &&
                kCategoryColorKeys.contains(e.value))
              normalizeCategoryName(e.key as String).toLowerCase():
                  e.value as String,
        };
      }
    } catch (_) {
      // Fallback to defaults if corrupted.
    }
    return {};
  }

  @override
  Future<List<ProductCategorySummary>> listProductCategories() async {
    final saved = await _readSavedCategories();
    final colors = await _readCategoryColors();
    final rows = await db
        .customSelect(
          'SELECT category FROM products '
          'WHERE archived_at IS NULL '
          'AND category IS NOT NULL '
          'AND length(trim(category)) > 0',
        )
        .get();
    return buildCategorySummaries(
      saved: saved,
      productCategories: rows.map((r) => r.readNullable<String>('category')),
      customColors: colors,
    );
  }

  @override
  Future<void> addProductCategory(String name, {String? colorKey}) async {
    final existing = await listProductCategories();
    final validation = validateCategoryName(name, existing.map((c) => c.name));
    if (validation.error == CategoryValidationError.blankName) {
      throw ArgumentError('Category name is required.');
    }
    if (validation.error == CategoryValidationError.duplicateName) {
      throw CategoryConflict.duplicateName;
    }
    final clean = validation.value!;
    final saved = await _readSavedCategories();
    final updated = mergeCategoryNames([...saved, clean], const []);
    await _putSetting(_kProductCategoriesKey, jsonEncode(updated));
    if (colorKey != null && kCategoryColorKeys.contains(colorKey)) {
      final colors = await _readCategoryColors();
      colors[clean.toLowerCase()] = colorKey;
      await _putSetting(_kProductCategoryColorsKey, jsonEncode(colors));
    }
  }

  @override
  Future<void> renameProductCategory(
    String oldName,
    String newName, {
    String? colorKey,
  }) async {
    final cleanOld = normalizeCategoryName(oldName);
    if (cleanOld.isEmpty) {
      throw ArgumentError('Original category name is required.');
    }
    final existing = await listProductCategories();
    final validation = validateCategoryName(
      newName,
      existing.map((c) => c.name),
      ignoreName: cleanOld,
    );
    if (validation.error == CategoryValidationError.blankName) {
      throw ArgumentError('Category name is required.');
    }
    if (validation.error == CategoryValidationError.duplicateName) {
      throw CategoryConflict.duplicateName;
    }
    final cleanNew = validation.value!;
    final oldLower = cleanOld.toLowerCase();
    final newLower = cleanNew.toLowerCase();

    await db.transaction(() async {
      await db.customStatement(
        'UPDATE products SET category = ? '
        'WHERE category IS NOT NULL AND lower(trim(category)) = ?',
        [cleanNew, oldLower],
      );
      final saved = await _readSavedCategories();
      final replaced = <String>[
        for (final item in saved)
          if (normalizeCategoryName(item).toLowerCase() == oldLower)
            cleanNew
          else
            item,
      ];
      if (!replaced.any((c) => c.toLowerCase() == newLower)) {
        replaced.add(cleanNew);
      }
      final updated = mergeCategoryNames(replaced, const []);
      await _putSetting(_kProductCategoriesKey, jsonEncode(updated));

      final colors = await _readCategoryColors();
      final prevColor = colors.remove(oldLower);
      final nextColor =
          (colorKey != null && kCategoryColorKeys.contains(colorKey))
          ? colorKey
          : prevColor;
      if (nextColor != null) {
        colors[newLower] = nextColor;
      }
      await _putSetting(_kProductCategoryColorsKey, jsonEncode(colors));
    });
  }

  @override
  Future<int> deleteProductCategory(String name) async {
    final clean = normalizeCategoryName(name);
    if (clean.isEmpty) return 0;
    final targetLower = clean.toLowerCase();

    return db.transaction(() async {
      final countRow = await db
          .customSelect(
            'SELECT COUNT(*) AS c FROM products '
            'WHERE archived_at IS NULL '
            'AND category IS NOT NULL '
            'AND lower(trim(category)) = ?',
            variables: [Variable<String>(targetLower)],
          )
          .getSingle();
      final affected = countRow.read<int>('c');

      await db.customStatement(
        'UPDATE products SET category = NULL '
        'WHERE category IS NOT NULL AND lower(trim(category)) = ?',
        [targetLower],
      );
      final saved = await _readSavedCategories();
      final remaining = saved
          .where(
            (item) => normalizeCategoryName(item).toLowerCase() != targetLower,
          )
          .toList();
      await _putSetting(_kProductCategoriesKey, jsonEncode(remaining));

      final colors = await _readCategoryColors();
      if (colors.remove(targetLower) != null) {
        await _putSetting(_kProductCategoryColorsKey, jsonEncode(colors));
      }
      return affected;
    });
  }

  @override
  Future<AccountBinding?> getAccountBinding() async {
    final map = await _readSettings();
    final ownerId = map['acct_owner_id'];
    final email = map['acct_email'];
    final storeId = map['acct_store_id'];
    final storeName = map['acct_store_name'];
    final regAt = int.tryParse(map['acct_registered_at'] ?? '');
    if (ownerId == null ||
        email == null ||
        storeId == null ||
        storeName == null ||
        regAt == null) {
      return null;
    }
    return AccountBinding(
      ownerId: ownerId,
      email: email,
      storeId: storeId,
      storeName: storeName,
      ownerName: map['acct_owner_name'] ?? '',
      registeredAt: regAt,
      setupCompletedAt: int.tryParse(map['acct_setup_completed_at'] ?? ''),
    );
  }

  Future<void> _saveAccountBinding(AccountBinding b) async {
    await _putSetting('acct_owner_id', b.ownerId);
    await _putSetting('acct_email', b.email);
    await _putSetting('acct_store_id', b.storeId);
    await _putSetting('acct_store_name', b.storeName);
    await _putSetting('acct_owner_name', b.ownerName);
    await _putSetting('acct_registered_at', '${b.registeredAt}');
    await _putSetting(
      'acct_setup_completed_at',
      b.setupCompletedAt != null ? '${b.setupCompletedAt}' : null,
    );
  }

  Future<PlanRecord> _readPlanRecord() async {
    final map = await _readSettings();
    return PlanRecord(
      setupCompletedAt: int.tryParse(map['acct_setup_completed_at'] ?? ''),
      trialStartsAt: int.tryParse(map['plan_trial_starts_at'] ?? ''),
      trialEndsAt: int.tryParse(map['plan_trial_ends_at'] ?? ''),
      paidExpiresAt: int.tryParse(map['plan_paid_expires_at'] ?? ''),
      offlineClockWatermark: int.tryParse(map['plan_clock_watermark'] ?? ''),
      confirmedOnlineExpiredAt: int.tryParse(
        map['plan_confirmed_expired_at'] ?? '',
      ),
    );
  }

  Future<void> _savePlanRecord(PlanRecord record) async {
    await _putSetting(
      'acct_setup_completed_at',
      record.setupCompletedAt != null ? '${record.setupCompletedAt}' : null,
    );
    await _putSetting(
      'plan_trial_starts_at',
      record.trialStartsAt != null ? '${record.trialStartsAt}' : null,
    );
    await _putSetting(
      'plan_trial_ends_at',
      record.trialEndsAt != null ? '${record.trialEndsAt}' : null,
    );
    await _putSetting(
      'plan_paid_expires_at',
      record.paidExpiresAt != null ? '${record.paidExpiresAt}' : null,
    );
    await _putSetting(
      'plan_clock_watermark',
      record.offlineClockWatermark != null
          ? '${record.offlineClockWatermark}'
          : null,
    );
    await _putSetting(
      'plan_confirmed_expired_at',
      record.confirmedOnlineExpiredAt != null
          ? '${record.confirmedOnlineExpiredAt}'
          : null,
    );
  }

  @override
  Future<AccountBinding> registerOnlineAccount({
    required CloudGateway gateway,
    required String email,
    required String storeName,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
  }) async {
    final storeRow = await db
        .customSelect('SELECT id FROM stores LIMIT 1')
        .getSingle();
    final localStoreId = storeRow.read<String>('id');
    final now = clock().toUtc();
    final binding = await gateway.registerOnline(
      email: email,
      storeName: storeName,
      localStoreId: localStoreId,
      ownerName: ownerName,
      password: password,
      completeSetup: completeSetup,
      rejectExisting: rejectExisting,
      now: now,
    );
    final existingPlan = await _readPlanRecord();
    final nextPlan = completeSetup
        ? existingPlan.completeSetup(now)
        : existingPlan;
    await db.transaction(() async {
      await _saveAccountBinding(binding);
      await _savePlanRecord(nextPlan);
    });
    return binding;
  }

  @override
  Future<({AccountBinding binding, bool restoredBackup})> signInOnlineAccount({
    required CloudGateway gateway,
    required String email,
    String? password,
    bool autoRestoreLatest = true,
  }) async {
    final binding = await gateway.signInOnline(
      email: email,
      password: password,
    );
    final remotePlan = await gateway.fetchPlanRecord(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
    );
    var restored = false;
    if (autoRestoreLatest) {
      final backups = await gateway.listBackups(
        ownerId: binding.ownerId,
        storeId: binding.storeId,
      );
      if (backups.isNotEmpty) {
        final payload = await gateway.downloadBackupPayload(
          ownerId: binding.ownerId,
          storeId: binding.storeId,
          versionId: backups.first.versionId,
        );
        await restoreFromPayload(payload, expectedOwnerId: binding.ownerId);
        restored = true;
      }
    }
    await db.transaction(() async {
      await _saveAccountBinding(binding);
      if (remotePlan != null) {
        await _savePlanRecord(remotePlan);
      }
    });
    return (binding: binding, restoredBackup: restored);
  }

  @override
  Future<void> signOutAccount({CloudGateway? gateway}) async {
    if (gateway != null) {
      try {
        await gateway.signOutOnline();
      } catch (_) {
        // Allow local sign-out even while offline.
      }
    }
    await _clearLocalAccountSettings();
  }

  @override
  Future<void> deleteAccount({required CloudGateway gateway}) async {
    final account = await getAccountBinding();
    if (account == null) throw BackupConflict.unauthorizedAccount;
    await gateway.deleteAccountOnline(
      ownerId: account.ownerId,
      storeId: account.storeId,
    );
    await _clearLocalAccountSettings();
  }

  Future<void> _clearLocalAccountSettings() async {
    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      await db.customStatement('UPDATE operations SET reverses_id = NULL');
      for (final table in _snapshotTables.reversed) {
        if (table == 'stores') continue;
        await db.customStatement('DELETE FROM $table');
      }
      await db.customStatement('DELETE FROM app_settings');
    });
    await clearAllLocalProductPhotos();
  }

  @override
  Future<PlanEntitlement> completeStoreSetup({
    CloudGateway? gateway,
    String? ownerName,
    String? storeName,
  }) async {
    final binding = await getAccountBinding();
    if (binding == null) throw BackupConflict.notRegistered;
    final cleanOwner = ownerName?.trim();
    final cleanStore = storeName?.trim();
    if (storeName != null && (cleanStore == null || cleanStore.isEmpty)) {
      throw ArgumentError('Store name cannot be empty');
    }
    final now = clock().toUtc();
    final current = await _readPlanRecord();
    final next = current.completeSetup(now);
    final updatedBinding = AccountBinding(
      ownerId: binding.ownerId,
      email: binding.email,
      storeId: binding.storeId,
      storeName: (cleanStore != null && cleanStore.isNotEmpty)
          ? cleanStore
          : binding.storeName,
      ownerName: (cleanOwner != null && cleanOwner.isNotEmpty)
          ? cleanOwner
          : binding.ownerName,
      registeredAt: binding.registeredAt,
      setupCompletedAt: next.setupCompletedAt,
    );
    await db.transaction(() async {
      await _saveAccountBinding(updatedBinding);
      await _savePlanRecord(next);
    });
    if (gateway != null) {
      await gateway.savePlanRecord(
        ownerId: updatedBinding.ownerId,
        storeId: updatedBinding.storeId,
        storeName: updatedBinding.storeName,
        ownerName: updatedBinding.ownerName,
        record: next,
      );
    }
    return evaluatePlanEntitlement(
      record: next,
      now: now,
      isOnline: gateway != null,
    );
  }

  @override
  Future<AccountBinding> updateStoreProfile({
    required String storeName,
    String? ownerName,
    CloudGateway? gateway,
  }) async {
    final binding = await getAccountBinding();
    if (binding == null) throw BackupConflict.notRegistered;
    final cleanStore = storeName.trim();
    if (cleanStore.isEmpty) throw ArgumentError('Store name cannot be empty');
    final cleanOwner = ownerName?.trim();
    final updated = AccountBinding(
      ownerId: binding.ownerId,
      email: binding.email,
      storeId: binding.storeId,
      storeName: cleanStore,
      ownerName: cleanOwner ?? binding.ownerName,
      registeredAt: binding.registeredAt,
      setupCompletedAt: binding.setupCompletedAt,
    );
    await db.transaction(() => _saveAccountBinding(updated));
    if (gateway != null) {
      final plan = await _readPlanRecord();
      await gateway.savePlanRecord(
        ownerId: updated.ownerId,
        storeId: updated.storeId,
        storeName: updated.storeName,
        ownerName: updated.ownerName,
        record: plan,
      );
    }
    return updated;
  }

  @override
  Future<AccountBinding> updateUserProfile({
    required String ownerName,
    CloudGateway? gateway,
  }) async {
    final binding = await getAccountBinding();
    if (binding == null) throw BackupConflict.notRegistered;
    final cleanOwner = ownerName.trim();
    if (cleanOwner.isEmpty) throw ArgumentError('Owner name cannot be empty');
    return updateStoreProfile(
      storeName: binding.storeName,
      ownerName: cleanOwner,
      gateway: gateway,
    );
  }

  @override
  Future<PlanEntitlement> getPlanEntitlement({bool isOnline = false}) async {
    final now = clock().toUtc();
    final nowMs = now.millisecondsSinceEpoch;
    var record = await _readPlanRecord();
    // Advance monotonic offline clock watermark so offline restarts cannot
    // extend the 7-day grace window.
    if (record.offlineClockWatermark == null ||
        nowMs > record.offlineClockWatermark!) {
      record = record.copyWith(offlineClockWatermark: nowMs);
      await db.transaction(() => _savePlanRecord(record));
    }
    return evaluatePlanEntitlement(
      record: record,
      now: now,
      isOnline: isOnline,
    );
  }

  @override
  Future<PlanEntitlement> syncPlanWithCloud(CloudGateway gateway) =>
      SyncActivity.instance.track(() async {
        final binding = await getAccountBinding();
        if (binding == null) throw BackupConflict.notRegistered;
        final now = clock().toUtc();
        final nowMs = now.millisecondsSinceEpoch;
        final local = await _readPlanRecord();
        final remote = await gateway.fetchPlanRecord(
          ownerId: binding.ownerId,
          storeId: binding.storeId,
        );

        // Merge remote renewal/setup state while strictly preserving immutable
        // trial start/end timestamps.
        var merged = PlanRecord(
          setupCompletedAt: local.setupCompletedAt ?? remote?.setupCompletedAt,
          trialStartsAt: local.trialStartsAt ?? remote?.trialStartsAt,
          trialEndsAt: local.trialEndsAt ?? remote?.trialEndsAt,
          paidExpiresAt: _laterMs(local.paidExpiresAt, remote?.paidExpiresAt),
          offlineClockWatermark: _laterMs(local.offlineClockWatermark, nowMs),
          confirmedOnlineExpiredAt: local.confirmedOnlineExpiredAt,
        );

        final onlineEval = evaluatePlanEntitlement(
          record: merged,
          now: now,
          isOnline: true,
        );
        if (!onlineEval.isPremium &&
            (onlineEval.status == PlanStatus.trialExpired ||
                onlineEval.status == PlanStatus.paidExpired)) {
          merged = merged.copyWith(confirmedOnlineExpiredAt: nowMs);
        } else if (onlineEval.isPremium) {
          merged = merged.copyWith(clearConfirmedExpired: true);
        }

        await db.transaction(() => _savePlanRecord(merged));
        final finalEval = evaluatePlanEntitlement(
          record: merged,
          now: now,
          isOnline: true,
        );
        // If paid expiry is past its 30-day recovery version transition, prune
        // older cloud backups while leaving local history intact.
        if (finalEval.status == PlanStatus.paidExpired &&
            !finalEval.canRestoreOlderBackups) {
          await gateway.pruneExpiredPaidBackups(
            ownerId: binding.ownerId,
            storeId: binding.storeId,
          );
        }
        return finalEval;
      });

  @override
  Future<PlanEntitlement> applyPaidSubscription({
    required DateTime paidExpiresAt,
    CloudGateway? gateway,
  }) async {
    final binding = await getAccountBinding();
    if (binding == null) throw BackupConflict.notRegistered;
    final now = clock().toUtc();
    final current = await _readPlanRecord();
    final next = current.withPaidExpiry(paidExpiresAt, verifiedAt: now);
    await db.transaction(() => _savePlanRecord(next));
    if (gateway != null) {
      await gateway.savePlanRecord(
        ownerId: binding.ownerId,
        storeId: binding.storeId,
        storeName: binding.storeName,
        record: next,
      );
    }
    return evaluatePlanEntitlement(
      record: next,
      now: now,
      isOnline: gateway != null,
    );
  }

  @override
  Future<RecoveryState> getRecoveryState() async {
    final map = await _readSettings();
    final maxSeqRow = await db
        .customSelect('SELECT COALESCE(MAX(seq), 0) AS max_seq FROM operations')
        .getSingle();
    return RecoveryState(
      generation: int.tryParse(map['rec_generation'] ?? '') ?? 1,
      acknowledgedSeq: int.tryParse(map['rec_ack_seq'] ?? '') ?? 0,
      highestSeq: maxSeqRow.read<int>('max_seq'),
      lastSuccessAt: int.tryParse(map['rec_last_success_at'] ?? ''),
      lastVersionId: map['rec_last_version_id'],
    );
  }

  Future<StoreSnapshot> _exportSnapshot(AccountBinding binding) async {
    return db.transaction(() async {
      final maxSeqRow = await db
          .customSelect(
            'SELECT COALESCE(MAX(seq), 0) AS max_seq FROM operations',
          )
          .getSingle();
      final throughSeq = maxSeqRow.read<int>('max_seq');
      final tables = <String, List<Map<String, Object?>>>{};
      for (final table in _snapshotTables) {
        final orderBy = table == 'operations' ? ' ORDER BY seq ASC' : '';
        final rows = await db
            .customSelect('SELECT * FROM $table$orderBy')
            .get();
        tables[table] = [
          for (final r in rows) Map<String, Object?>.from(r.data),
        ];
      }
      final portableSettings = await db
          .customSelect(
            "SELECT setting_key, setting_value FROM app_settings "
            "WHERE setting_key IN ('product_categories_json', 'product_category_colors_json')",
          )
          .get();
      if (portableSettings.isNotEmpty) {
        tables['app_settings'] = [
          for (final r in portableSettings) Map<String, Object?>.from(r.data),
        ];
      }
      final hash = StoreSnapshot.computeManifestHash(
        schemaVersion: db.schemaVersion,
        throughSeq: throughSeq,
        tables: tables,
      );
      return StoreSnapshot(
        versionId: ids.v4(),
        ownerId: binding.ownerId,
        storeId: binding.storeId,
        schemaVersion: db.schemaVersion,
        throughSeq: throughSeq,
        createdAt: clock().toUtc().millisecondsSinceEpoch,
        tables: tables,
        manifestHash: hash,
      );
    });
  }

  Future<void> _ackBackup(CloudBackupMeta meta) => db.transaction(() async {
    await _putSetting('rec_ack_seq', '${meta.throughSeq}');
    await _putSetting('rec_last_success_at', '${meta.publishedAt}');
    await _putSetting('rec_last_version_id', meta.versionId);
  });

  @override
  Future<CloudBackupMeta> backupNow(CloudGateway gateway) => _runSerializedSync(
    () => SyncActivity.instance.track(() async {
      final binding = await getAccountBinding();
      if (binding == null) throw BackupConflict.notRegistered;
      final entitlement = await getPlanEntitlement(isOnline: true);
      final snapshot = await _exportSnapshot(binding);
      final todayKey = manilaDay(clock().toUtc());
      final meta = entitlement.isPremium
          ? await gateway.uploadPremiumBackup(
              ownerId: binding.ownerId,
              storeId: binding.storeId,
              snapshot: snapshot,
              recordDailyPoint: true,
              dayKey: todayKey,
            )
          : await gateway.uploadFreeBackup(
              ownerId: binding.ownerId,
              storeId: binding.storeId,
              snapshot: snapshot,
            );
      // Acknowledge locally only after cloud publication succeeds.
      await _ackBackup(meta);
      if (entitlement.isPremium) {
        await _putSetting('rec_last_daily_key', todayKey);
      }
      return meta;
    }),
  );

  @override
  Future<CloudBackupMeta?> autoSyncIfEligible(
    CloudGateway gateway, {
    bool recordDailyPoint = false,
  }) => _runSerializedSync(
    () => SyncActivity.instance.track(() async {
      final binding = await getAccountBinding();
      if (binding == null) return null;
      final entitlement = await getPlanEntitlement(isOnline: true);
      if (!entitlement.canAutoBackup) return null;
      final rec = await getRecoveryState();
      final todayKey = manilaDay(clock().toUtc());
      final lastDailyKey = (await _readSettings())['rec_last_daily_key'];
      final needsDailyPoint = recordDailyPoint && lastDailyKey != todayKey;
      if (!rec.hasPendingChanges && !needsDailyPoint) return null;
      final snapshot = await _exportSnapshot(binding);
      final meta = await gateway.uploadPremiumBackup(
        ownerId: binding.ownerId,
        storeId: binding.storeId,
        snapshot: snapshot,
        recordDailyPoint: needsDailyPoint,
        dayKey: todayKey,
      );
      await _ackBackup(meta);
      if (needsDailyPoint) {
        await _putSetting('rec_last_daily_key', todayKey);
      }
      return meta;
    }),
  );

  @override
  Future<List<CloudBackupMeta>> listCloudBackups(CloudGateway gateway) async {
    final binding = await getAccountBinding();
    if (binding == null) throw BackupConflict.notRegistered;
    final entitlement = await getPlanEntitlement(isOnline: true);
    if (entitlement.status == PlanStatus.paidExpired &&
        !entitlement.canRestoreOlderBackups) {
      await gateway.pruneExpiredPaidBackups(
        ownerId: binding.ownerId,
        storeId: binding.storeId,
      );
    }
    final backups = await gateway.listBackups(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
    );
    if (!entitlement.canRestoreOlderBackups && backups.length > 1) {
      return [backups.first];
    }
    return backups;
  }

  @override
  Future<void> restoreFromPayload(
    String rawPayload, {
    required String expectedOwnerId,
  }) async {
    final snapshot = StoreSnapshot.parseAndVerify(
      rawPayload,
      expectedOwnerId: expectedOwnerId,
      maxSupportedSchema: db.schemaVersion,
    );

    await db.transaction(() async {
      await db.customStatement('UPDATE stores SET singleton=singleton WHERE 0');
      await db.customStatement('UPDATE operations SET reverses_id = NULL');
      for (final table in _snapshotTables.reversed) {
        await db.customStatement('DELETE FROM $table');
      }
      for (final table in _snapshotTables) {
        final rows = snapshot.tables[table] ?? const [];
        if (rows.isEmpty) continue;
        final tableInfo = await db
            .customSelect('PRAGMA table_info("$table")')
            .get();
        final validCols = {for (final r in tableInfo) r.read<String>('name')};
        for (final row in rows) {
          final cols = row.keys.toList();
          if (cols.isEmpty || cols.any((c) => !validCols.contains(c))) {
            throw BackupConflict.invalidSnapshotFormat;
          }
          final quotedCols = cols.map((c) => '"$c"').join(',');
          final placeholders = List.filled(cols.length, '?').join(',');
          final values = [for (final c in cols) row[c]];
          await db.customStatement(
            'INSERT INTO "$table" ($quotedCols) VALUES ($placeholders)',
            values,
          );
        }
      }
      final fkErrors = await db.customSelect('PRAGMA foreign_key_check').get();
      if (fkErrors.isNotEmpty) {
        throw StateError('Snapshot failed foreign key validation');
      }
      const allowedPortableKeys = {
        'product_categories_json',
        'product_category_colors_json',
      };
      for (final row in snapshot.tables['app_settings'] ?? const []) {
        final key = row['setting_key'] as String?;
        final value = row['setting_value'] as String?;
        if (key != null && allowedPortableKeys.contains(key)) {
          await _putSetting(key, value);
        }
      }
      final currentGen =
          int.tryParse((await _readSettings())['rec_generation'] ?? '') ?? 1;
      await _putSetting('rec_generation', '${currentGen + 1}');
      await _putSetting('rec_ack_seq', '${snapshot.throughSeq}');
      await _putSetting('rec_last_success_at', '${snapshot.createdAt}');
      await _putSetting('rec_last_version_id', snapshot.versionId);
    });
  }

  @override
  Future<void> restoreFromCloud({
    required CloudGateway gateway,
    required String email,
    String? password,
    String? versionId,
  }) => SyncActivity.instance.track(() async {
    final binding = await gateway.signInOnline(
      email: email,
      password: password,
    );
    final remotePlan = await gateway.fetchPlanRecord(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
    );
    final now = clock().toUtc();
    if (remotePlan != null) {
      final ent = evaluatePlanEntitlement(
        record: remotePlan,
        now: now,
        isOnline: true,
      );
      if (ent.status == PlanStatus.paidExpired && !ent.canRestoreOlderBackups) {
        await gateway.pruneExpiredPaidBackups(
          ownerId: binding.ownerId,
          storeId: binding.storeId,
        );
      }
    }
    final backups = await gateway.listBackups(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
    );
    if (backups.isEmpty) throw BackupConflict.noBackupFound;
    final target = versionId != null
        ? backups.firstWhere(
            (b) => b.versionId == versionId,
            orElse: () => throw BackupConflict.noBackupFound,
          )
        : backups.first;
    final payload = await gateway.downloadBackupPayload(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
      versionId: target.versionId,
    );
    await restoreFromPayload(payload, expectedOwnerId: binding.ownerId);
    await db.transaction(() async {
      await _saveAccountBinding(binding);
      if (remotePlan != null) {
        await _savePlanRecord(remotePlan);
      }
    });
  });

  static int? _laterMs(int? a, int? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a >= b ? a : b;
  }

  @override
  Future<DailySummary> dailySummary() async {
    final today = manilaDay(clock().toUtc());
    final salesRow = await db.dailySalesSummary(today).getSingle();
    final costRow = await db.dailyCostSummary(today).getSingle();
    final returnsRow = await db.dailyReturnsSummary(today).getSingle();
    final retAdj = await _loadReturnAdjustments(today, today);
    final cashPurchases = await db.dailyCashPurchases(today).getSingle();
    final netCashRepayments = await db.dailyCashRepayments(today).getSingle();
    final expenseRow = await db.dailyExpensesSummary(today).getSingle();
    final ownerRow = await db.dailyOwnerMovesSummary(today).getSingle();
    final dayCount = await db.dayCountForDate(today).getSingleOrNull();
    final losses = await db.dailyInventoryLosses(today).getSingle();
    final totalUtang = await db.totalOutstandingUtang().getSingle();
    final stockCounts = await db
        .customSelect(
          'WITH active_stock AS ('
          '  SELECT p.id, p.tracked, p.low_stock_threshold, '
          '         COALESCE(SUM(m.pieces_delta), 0) AS avail '
          '  FROM products p '
          '  LEFT JOIN stock_moves m ON m.product_id = p.id '
          '  WHERE p.archived_at IS NULL '
          '  GROUP BY p.id'
          ') '
          'SELECT '
          '  COUNT(*) AS active_products, '
          '  COALESCE(SUM(CASE WHEN tracked = 1 AND avail <= 0 THEN 1 ELSE 0 END), 0) AS out_of_stock, '
          '  COALESCE(SUM(CASE WHEN tracked = 1 AND avail > 0 AND low_stock_threshold IS NOT NULL AND avail < low_stock_threshold THEN 1 ELSE 0 END), 0) AS low_stock '
          'FROM active_stock',
        )
        .getSingle();
    final customerCountRow = await db
        .customSelect(
          'SELECT COUNT(*) AS active_customers FROM customers WHERE archived_at IS NULL',
        )
        .getSingle();
    final receipt = await latest();
    String? lastReceiptBusinessDate;
    int? lastReceiptRecordedAt;
    String? lastReceiptMethod;
    if (receipt != null) {
      final meta = await db
          .customSelect(
            'SELECT o.business_date, o.recorded_at, p.method, p.applied, s.total '
            'FROM operations o '
            'JOIN sales s ON s.id = o.id '
            'LEFT JOIN payments p ON p.id = o.id '
            'WHERE o.id = ? LIMIT 1',
            variables: [Variable.withString(receipt.id)],
          )
          .getSingleOrNull();
      if (meta != null) {
        lastReceiptBusinessDate = meta.read<String>('business_date');
        lastReceiptRecordedAt = meta.read<int>('recorded_at');
        final method = meta.readNullable<String>('method');
        final applied = meta.readNullable<int>('applied') ?? 0;
        final total = meta.read<int>('total');
        if (method == null) {
          lastReceiptMethod = 'utang';
        } else if (applied < total) {
          lastReceiptMethod = '$method+utang';
        } else {
          lastReceiptMethod = method;
        }
      }
    }
    return DailySummary(
      businessDate: today,
      saleCount: salesRow.saleCount,
      salesTotal: salesRow.salesTotal - returnsRow.returnsTotal,
      knownProfit: costRow.knownProfit - retAdj.returnedProfitDelta,
      unknownCostSales:
          (costRow.unknownCostSales - retAdj.returnedUnknownCostSales).clamp(
            0,
            1 << 62,
          ),
      expensesTotal: expenseRow.totalExpenses,
      inventoryLosses: losses,
      cashMovement:
          salesRow.cashApplied +
          netCashRepayments +
          ownerRow.capitalIn -
          cashPurchases -
          expenseRow.cashExpenses -
          ownerRow.cashWithdrawal -
          returnsRow.cashRefunded,
      openingCash: dayCount?.openingCash,
      closingCash: dayCount?.closingCash,
      gcashTotal: salesRow.gcashTotal,
      mayaTotal: salesRow.mayaTotal,
      ownerCapitalIn: ownerRow.capitalIn,
      ownerCashWithdrawals: ownerRow.cashWithdrawal,
      withdrawalInKind: ownerRow.withdrawalInKind,
      outstandingUtang: totalUtang,
      lowStockCount: stockCounts.read<int>('low_stock'),
      outOfStockCount: stockCounts.read<int>('out_of_stock'),
      activeProductCount: stockCounts.read<int>('active_products'),
      activeCustomerCount: customerCountRow.read<int>('active_customers'),
      lastReceipt: receipt,
      lastReceiptBusinessDate: lastReceiptBusinessDate,
      lastReceiptRecordedAt: lastReceiptRecordedAt,
      lastReceiptMethod: lastReceiptMethod,
    );
  }

  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    if (id.isEmpty || !sale.canConfirm) {
      throw ArgumentError('Invalid cash sale');
    }
    final lines = sale.items.entries.toList();
    final unitLines = sale.unitItems.entries.toList();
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
              sale.shortageOverride,
              sale.customerId,
              sale.limitOverride,
              sale.splitToUtang,
              sale.received,
              sale.total,
              for (final line in lines)
                [unitId(line.key.name), line.key.price, line.value],
              for (final u in unitLines)
                ['unit', u.key.unitId, u.key.factor, u.key.price, u.value],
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
        final s = await (db.select(
          db.sales,
        )..where((s) => s.id.equals(id))).getSingle();
        final p = await (db.select(
          db.payments,
        )..where((p) => p.id.equals(id))).getSingleOrNull();
        return (
          id: id,
          sequence: prior.seq,
          total: s.total,
          received: p?.received ?? 0,
          change: p?.changeGiven ?? 0,
        );
      }

      final catalogRows = await db.catalogRows().get();
      final unitsById = {for (final u in catalogRows) u.id: u};
      final unitsByName = {
        for (final u in catalogRows)
          if (u.piecesPerUnit == 1) u.name: u,
      };
      CatalogRowsResult? resolveBaseUnit(Product product) =>
          unitsById[unitId(product.name)] ?? unitsByName[product.name];

      final resolvedLines = <(CatalogRowsResult unit, int qty)>[];
      final requiredPiecesByProduct = <String, int>{};

      for (final line in lines) {
        final u = resolveBaseUnit(line.key);
        if (u == null ||
            u.price != line.key.price ||
            u.name != line.key.name ||
            u.piecesPerUnit != 1 ||
            u.label != 'piece') {
          throw SaleConflict.changedProduct;
        }
        resolvedLines.add((u, line.value));
        if (u.tracked == 1) {
          requiredPiecesByProduct[u.productId] =
              (requiredPiecesByProduct[u.productId] ?? 0) + line.value;
        }
      }

      for (final entry in unitLines) {
        final u = unitsById[entry.key.unitId];
        if (u == null ||
            u.productId != entry.key.productId ||
            u.name != entry.key.productName ||
            u.label != entry.key.unitLabel ||
            u.piecesPerUnit != entry.key.factor ||
            u.price != entry.key.price) {
          throw SaleConflict.changedProduct;
        }
        resolvedLines.add((u, entry.value));
        if (u.tracked == 1) {
          requiredPiecesByProduct[u.productId] =
              (requiredPiecesByProduct[u.productId] ?? 0) +
              (entry.value * u.piecesPerUnit);
        }
      }

      for (final entry in requiredPiecesByProduct.entries) {
        final available =
            catalogRows.firstWhere((r) => r.productId == entry.key).available ??
            0;
        if (available < entry.value && !sale.shortageOverride) {
          throw SaleConflict.insufficientStock;
        }
      }

      var limitExceeded = false;
      if (sale.hasUtang) {
        final customers = await db.customerRows().get();
        final customer = customers
            .where((c) => c.id == sale.customerId)
            .firstOrNull;
        if (customer == null) {
          throw ArgumentError('Unknown customer ${sale.customerId}');
        }
        final limitCheck = evaluateCreditLimit(
          currentBalance: customer.balance,
          addedDebt: sale.utangAmount,
          creditLimit: customer.creditLimit,
        );
        limitExceeded = limitCheck.exceedsLimit;
        if (limitExceeded && !sale.limitOverride) {
          throw SaleConflict.creditLimitExceeded;
        }
      }

      final valuations = await _loadValuations();
      final now = clock().toUtc();
      final seq = await _nextSeq();
      await db.customStatement(
        "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) SELECT ?,id,?,'sale',?,?,? FROM stores",
        [id, seq, now.millisecondsSinceEpoch, manilaDay(now), digest],
      );
      await db.customStatement(
        'INSERT INTO sales (id, total, customer_id) VALUES (?,?,?)',
        [id, sale.total, sale.hasUtang ? sale.customerId : null],
      );

      var total = 0;
      for (final (index, item) in resolvedLines.indexed) {
        final u = item.$1;
        final qty = item.$2;
        final lineId = ids.v4();
        final revenue = qty * u.price;
        final piecesSold = qty * u.piecesPerUnit;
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
            qty,
            u.price,
          ],
        );

        if (u.tracked == 1) {
          final currentVal =
              valuations[u.productId] ??
              const InventoryValuation(pieces: 0, knownValue: 0);
          final split = splitSaleLineCost(
            valuation: currentVal,
            piecesSold: piecesSold,
            revenue: revenue,
          );
          valuations[u.productId] = split.nextValuation;

          var partNo = 1;
          if (split.coveredPieces > 0) {
            if (split.coveredStatus == 'known' && split.coveredCost != null) {
              await db.customStatement(
                "INSERT INTO cost_parts VALUES (?,?,?,?,?,?,'known')",
                [
                  ids.v4(),
                  lineId,
                  partNo++,
                  split.coveredPieces,
                  split.coveredRevenue,
                  split.coveredCost,
                ],
              );
            } else {
              await db.customStatement(
                "INSERT INTO cost_parts VALUES (?,?,?,?,?,NULL,'unknown')",
                [
                  ids.v4(),
                  lineId,
                  partNo++,
                  split.coveredPieces,
                  split.coveredRevenue,
                ],
              );
            }
          }
          if (split.shortagePieces > 0) {
            await db.customStatement(
              "INSERT INTO cost_parts VALUES (?,?,?,?,?,NULL,'shortage')",
              [
                ids.v4(),
                lineId,
                partNo,
                split.shortagePieces,
                split.shortageRevenue,
              ],
            );
          }

          await db.customStatement(
            'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,?,NULL,?,?,?,NULL)',
            [
              ids.v4(),
              id,
              u.productId,
              lineId,
              -piecesSold,
              split.stockValueDelta,
              split.hasShortage ? 1 : 0,
            ],
          );
        } else {
          // Untracked registered products have no stock movements and unknown cost.
          await db.customStatement(
            "INSERT INTO cost_parts VALUES (?,?,1,?,?,NULL,'unknown')",
            [ids.v4(), lineId, piecesSold, revenue],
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
            resolvedLines.length + qIndex,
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
      if (sale.isUtang) {
        await db.customStatement(
          "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'sale',?,?)",
          [ids.v4(), id, sale.customerId!, total, limitExceeded ? 1 : 0],
        );
        return (id: id, sequence: seq, total: total, received: 0, change: 0);
      }
      if (sale.isPartialUtang) {
        final applied = sale.paidNow;
        final utang = sale.utangAmount;
        if (applied <= 0 || utang <= 0 || applied + utang != total) {
          throw StateError('Invalid partial utang split');
        }
        await db.customStatement(
          'INSERT INTO payments (id, method, received, applied, change_given, reference, verified_by_owner) VALUES (?,?,?,?,?,?,?)',
          [
            id,
            sale.method.name,
            applied,
            applied,
            0,
            refOrNull,
            sale.isWallet ? 1 : 0,
          ],
        );
        await db.customStatement(
          "INSERT INTO debt_entries (id, operation_id, customer_id, kind, amount_delta, limit_override) VALUES (?,?,?,'sale',?,?)",
          [ids.v4(), id, sale.customerId!, utang, limitExceeded ? 1 : 0],
        );
        return (
          id: id,
          sequence: seq,
          total: total,
          received: applied,
          change: 0,
        );
      }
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

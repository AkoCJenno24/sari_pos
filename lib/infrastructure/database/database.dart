import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../features/checkout/data/catalog.dart';
part 'database.g.dart';

const ids = Uuid();
// Stable unit identities for the two fixed demo products only.
String unitId(String name) =>
    ids.v5(Namespace.url.value, 'sari-pos/fixture/$name');
String manilaDay(DateTime utc) => utc
    .toUtc()
    .add(const Duration(hours: 8))
    .toIso8601String()
    .substring(0, 10);

@DriftDatabase(include: {'schema.drift'})
class StoreDatabase extends _$StoreDatabase {
  StoreDatabase(super.e);
  @override
  int get schemaVersion => 2;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await seed();
    }),
    onUpgrade: (m, from, to) async {
      if (from == 1 && to == 2) {
        await transaction(() async {
          await customStatement(
            'ALTER TABLE products ADD COLUMN category TEXT',
          );
          await customStatement(
            'ALTER TABLE products ADD COLUMN favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1))',
          );
          await customStatement(
            'ALTER TABLE products ADD COLUMN image_key TEXT',
          );
          await customStatement(
            'ALTER TABLE products ADD COLUMN low_stock_threshold INTEGER CHECK(low_stock_threshold IS NULL OR low_stock_threshold>=0)',
          );
          await customStatement(
            'ALTER TABLE units ADD COLUMN barcode TEXT CHECK(barcode IS NULL OR length(trim(barcode))>0)',
          );
          await customStatement(
            'CREATE UNIQUE INDEX unit_barcode ON units(barcode) WHERE barcode IS NOT NULL',
          );
        });
        return;
      }
      throw StateError('Unsupported schema $from');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.versionNow != schemaVersion) {
        throw StateError('Unsupported database version');
      }
    },
  );
  Future<void> seed() async {
    final storeId = ids.v4();
    final opening = ids.v4();
    final now = DateTime.now().toUtc();
    await customStatement("INSERT INTO stores VALUES (?,1,'Asia/Manila')", [
      storeId,
    ]);
    await customStatement(
      "INSERT INTO operations VALUES (?,?,1,'opening',?,?,'fixture-v1')",
      [opening, storeId, now.millisecondsSinceEpoch, manilaDay(now)],
    );
    for (final item in catalog) {
      final product = ids.v4();
      final iconKey = item.name.toLowerCase();
      await customStatement(
        'INSERT INTO products VALUES (?,?,1,NULL,0,?,NULL)',
        [product, item.name, iconKey],
      );
      await customStatement("INSERT INTO units VALUES (?,?,'piece',1,?,NULL)", [
        unitId(item.name),
        product,
        item.price,
      ]);
      await customStatement(
        'INSERT INTO stock_moves VALUES (?,?,?,NULL,100,NULL)',
        [ids.v4(), opening, product],
      );
    }
  }
}

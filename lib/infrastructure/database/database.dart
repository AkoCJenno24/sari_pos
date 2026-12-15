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
  int get schemaVersion => 4;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await seed();
    }),
    onUpgrade: (m, from, to) async {
      if ((from == 1 || from == 2 || from == 3) && to == 4) {
        await transaction(() async {
          if (from < 2) {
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
          }
          if (from < 3) {
            await customStatement('''
CREATE TABLE sale_lines_v3 (
 id TEXT PRIMARY KEY NOT NULL,
 sale_id TEXT NOT NULL REFERENCES sales(id),
 position INTEGER NOT NULL,
 unit_id TEXT,
 product_id TEXT,
 name_snapshot TEXT NOT NULL,
 unit_label TEXT NOT NULL,
 factor INTEGER NOT NULL CHECK(factor>0),
 quantity INTEGER NOT NULL CHECK(quantity>0),
 unit_price INTEGER NOT NULL CHECK(unit_price>=0),
 CHECK((unit_id IS NULL AND product_id IS NULL) OR (unit_id IS NOT NULL AND product_id IS NOT NULL)),
 FOREIGN KEY(unit_id,product_id) REFERENCES units(id,product_id),
 UNIQUE(sale_id,position),
 UNIQUE(id,sale_id,product_id)
)''');
            await customStatement(
              'INSERT INTO sale_lines_v3 SELECT id, sale_id, position, unit_id, product_id, name_snapshot, unit_label, factor, quantity, unit_price FROM sale_lines',
            );
            await customStatement('DROP TABLE sale_lines');
            await customStatement(
              'ALTER TABLE sale_lines_v3 RENAME TO sale_lines',
            );
            await customStatement(
              'CREATE INDEX sold_unit ON sale_lines(unit_id)',
            );
          }
          if (from < 4) {
            await customStatement('''
CREATE TABLE payments_v4 (
 id TEXT PRIMARY KEY NOT NULL,
 method TEXT NOT NULL CHECK(method IN ('cash','gcash','maya')),
 received INTEGER NOT NULL CHECK(received>=0),
 applied INTEGER NOT NULL CHECK(applied>=0),
 change_given INTEGER NOT NULL CHECK(change_given>=0 AND received=applied+change_given),
 reference TEXT CHECK(reference IS NULL OR length(trim(reference))>0),
 verified_by_owner INTEGER NOT NULL DEFAULT 0 CHECK(verified_by_owner IN (0,1)),
 CHECK((method='cash' AND reference IS NULL) OR (method IN ('gcash','maya') AND verified_by_owner=1 AND change_given=0)),
 FOREIGN KEY(id,applied) REFERENCES sales(id,total)
)''');
            await customStatement(
              'INSERT INTO payments_v4 SELECT id, method, received, applied, change_given, NULL, 0 FROM payments',
            );
            await customStatement('DROP TABLE payments');
            await customStatement('ALTER TABLE payments_v4 RENAME TO payments');
          }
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

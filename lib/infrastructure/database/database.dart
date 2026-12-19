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
  StoreDatabase(super.e, {this.seedDemoData = true});

  /// When `false` (used by production native installs), fresh databases start
  /// with an empty product catalog instead of fictional Coffee/Soap fixtures.
  final bool seedDemoData;
  @override
  int get schemaVersion => 11;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await seed();
    }),
    onUpgrade: (m, from, to) async {
      if ((from >= 1 && from <= 10) && to == 11) {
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
          if (from < 5) {
            await customStatement('''
CREATE TABLE operations_v5 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL
)''');
            await customStatement(
              'INSERT INTO operations_v5 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v5 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE purchases (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 supplier TEXT CHECK(supplier IS NULL OR length(trim(supplier))>0),
 method TEXT NOT NULL CHECK(method IN ('cash','gcash','maya')),
 total INTEGER NOT NULL CHECK(total>=0)
)''');
            await customStatement('''
CREATE TABLE purchase_lines (
 id TEXT PRIMARY KEY NOT NULL,
 purchase_id TEXT NOT NULL REFERENCES purchases(id),
 position INTEGER NOT NULL,
 unit_id TEXT NOT NULL,
 product_id TEXT NOT NULL,
 unit_label TEXT NOT NULL,
 factor INTEGER NOT NULL CHECK(factor>0),
 quantity INTEGER NOT NULL CHECK(quantity>0),
 cost_total INTEGER NOT NULL CHECK(cost_total>=0),
 FOREIGN KEY(unit_id,product_id) REFERENCES units(id,product_id),
 UNIQUE(purchase_id,position),
 UNIQUE(id,purchase_id,product_id)
)''');
            await customStatement(
              'CREATE INDEX purchased_unit ON purchase_lines(unit_id)',
            );
            await customStatement('''
CREATE TABLE price_changes (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 unit_id TEXT NOT NULL REFERENCES units(id),
 old_price INTEGER NOT NULL CHECK(old_price>=0),
 new_price INTEGER NOT NULL CHECK(new_price>=0)
)''');
            await customStatement(
              'CREATE INDEX unit_price_changes ON price_changes(unit_id,operation_id)',
            );
            await customStatement('''
CREATE TABLE stock_moves_v5 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 product_id TEXT NOT NULL REFERENCES products(id),
 sale_line_id TEXT UNIQUE,
 purchase_line_id TEXT UNIQUE,
 pieces_delta INTEGER NOT NULL,
 value_delta INTEGER,
 CHECK(NOT (sale_line_id IS NOT NULL AND purchase_line_id IS NOT NULL)),
 CHECK(
  (sale_line_id IS NOT NULL AND pieces_delta<0)
  OR (purchase_line_id IS NOT NULL AND pieces_delta>0 AND value_delta IS NOT NULL AND value_delta>=0)
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND pieces_delta>=0)
 ),
 FOREIGN KEY(sale_line_id,operation_id,product_id) REFERENCES sale_lines(id,sale_id,product_id),
 FOREIGN KEY(purchase_line_id,operation_id,product_id) REFERENCES purchase_lines(id,purchase_id,product_id)
)''');
            await customStatement(
              'INSERT INTO stock_moves_v5 SELECT id, operation_id, product_id, sale_line_id, NULL, pieces_delta, value_delta FROM stock_moves',
            );
            await customStatement('DROP TABLE stock_moves');
            await customStatement(
              'ALTER TABLE stock_moves_v5 RENAME TO stock_moves',
            );
            await customStatement(
              'CREATE INDEX stock_history ON stock_moves(product_id,operation_id)',
            );
          }
          if (from < 6) {
            await customStatement('''
CREATE TABLE operations_v6 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction'))
)''');
            await customStatement(
              'INSERT INTO operations_v6 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, NULL, NULL FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v6 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE stock_moves_v6 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 product_id TEXT NOT NULL REFERENCES products(id),
 sale_line_id TEXT UNIQUE,
 purchase_line_id TEXT UNIQUE,
 pieces_delta INTEGER NOT NULL,
 value_delta INTEGER,
 shortage_override INTEGER NOT NULL DEFAULT 0 CHECK(shortage_override IN (0,1)),
 adjustment_kind TEXT CHECK(adjustment_kind IS NULL OR adjustment_kind IN ('expired','damaged','missing','count_correction')),
 CHECK(NOT (sale_line_id IS NOT NULL AND purchase_line_id IS NOT NULL)),
 CHECK(
  (sale_line_id IS NOT NULL AND pieces_delta<0 AND adjustment_kind IS NULL)
  OR (purchase_line_id IS NOT NULL AND pieces_delta>0 AND value_delta IS NOT NULL AND value_delta>=0 AND adjustment_kind IS NULL AND shortage_override=0)
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NOT NULL AND pieces_delta!=0 AND shortage_override=0 AND (adjustment_kind='count_correction' OR pieces_delta<0))
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NULL AND pieces_delta>=0 AND shortage_override=0)
 ),
 FOREIGN KEY(sale_line_id,operation_id,product_id) REFERENCES sale_lines(id,sale_id,product_id),
 FOREIGN KEY(purchase_line_id,operation_id,product_id) REFERENCES purchase_lines(id,purchase_id,product_id)
)''');
            await customStatement(
              'INSERT INTO stock_moves_v6 SELECT id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, 0, NULL FROM stock_moves',
            );
            await customStatement('DROP TABLE stock_moves');
            await customStatement(
              'ALTER TABLE stock_moves_v6 RENAME TO stock_moves',
            );
            await customStatement(
              'CREATE INDEX stock_history ON stock_moves(product_id,operation_id)',
            );
          }
          if (from < 7) {
            await customStatement('''
CREATE TABLE operations_v7 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment','debt_opening','debt_correction')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction')),
 CHECK(kind != 'debt_correction' OR reason_code IN ('notebook_overstatement','notebook_understatement','entry_error'))
)''');
            await customStatement(
              'INSERT INTO operations_v7 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v7 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE customers (
 id TEXT PRIMARY KEY NOT NULL,
 nickname TEXT NOT NULL CHECK(length(trim(nickname))>0),
 mobile TEXT CHECK(mobile IS NULL OR length(trim(mobile))>0),
 address TEXT CHECK(address IS NULL OR length(trim(address))>0),
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 credit_limit INTEGER CHECK(credit_limit IS NULL OR credit_limit>=0)
)''');
            await customStatement(
              'ALTER TABLE sales ADD COLUMN customer_id TEXT REFERENCES customers(id)',
            );
            await customStatement('''
CREATE TABLE debt_entries (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 customer_id TEXT NOT NULL REFERENCES customers(id),
 kind TEXT NOT NULL CHECK(kind IN ('opening_balance','sale','balance_correction')),
 amount_delta INTEGER NOT NULL CHECK(amount_delta!=0),
 limit_override INTEGER NOT NULL DEFAULT 0 CHECK(limit_override IN (0,1))
)''');
            await customStatement(
              'CREATE INDEX customer_debt ON debt_entries(customer_id,operation_id)',
            );
          }
          if (from < 8) {
            await customStatement('''
CREATE TABLE operations_v8 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment','debt_opening','debt_correction','repayment','repayment_reversal')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 reverses_id TEXT UNIQUE REFERENCES operations(id),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction')),
 CHECK(kind != 'debt_correction' OR reason_code IN ('notebook_overstatement','notebook_understatement','entry_error')),
 CHECK(kind != 'repayment_reversal' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_amount','wrong_customer','wrong_method','duplicate_entry')))
)''');
            await customStatement(
              'INSERT INTO operations_v8 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, NULL FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v8 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE payments_v8 (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 method TEXT NOT NULL CHECK(method IN ('cash','gcash','maya')),
 received INTEGER NOT NULL CHECK(received>=0),
 applied INTEGER NOT NULL CHECK(applied>0),
 change_given INTEGER NOT NULL CHECK(change_given>=0 AND received=applied+change_given),
 reference TEXT CHECK(reference IS NULL OR length(trim(reference))>0),
 verified_by_owner INTEGER NOT NULL DEFAULT 0 CHECK(verified_by_owner IN (0,1)),
 CHECK((method='cash' AND reference IS NULL) OR (method IN ('gcash','maya') AND verified_by_owner=1 AND change_given=0))
)''');
            await customStatement(
              'INSERT INTO payments_v8 SELECT id, method, received, applied, change_given, reference, verified_by_owner FROM payments',
            );
            await customStatement('DROP TABLE payments');
            await customStatement('ALTER TABLE payments_v8 RENAME TO payments');
            await customStatement('''
CREATE TABLE debt_entries_v8 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 customer_id TEXT NOT NULL REFERENCES customers(id),
 kind TEXT NOT NULL CHECK(kind IN ('opening_balance','sale','balance_correction','repayment','repayment_reversal')),
 amount_delta INTEGER NOT NULL CHECK(amount_delta!=0),
 limit_override INTEGER NOT NULL DEFAULT 0 CHECK(limit_override IN (0,1))
)''');
            await customStatement(
              'INSERT INTO debt_entries_v8 SELECT id, operation_id, customer_id, kind, amount_delta, limit_override FROM debt_entries',
            );
            await customStatement('DROP TABLE debt_entries');
            await customStatement(
              'ALTER TABLE debt_entries_v8 RENAME TO debt_entries',
            );
            await customStatement(
              'CREATE INDEX customer_debt ON debt_entries(customer_id,operation_id)',
            );
          }
          if (from < 9) {
            await customStatement('''
CREATE TABLE operations_v9 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment','debt_opening','debt_correction','repayment','repayment_reversal','expense','day_count','owner_move')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 reverses_id TEXT UNIQUE REFERENCES operations(id),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction')),
 CHECK(kind != 'debt_correction' OR reason_code IN ('notebook_overstatement','notebook_understatement','entry_error')),
 CHECK(kind != 'repayment_reversal' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_amount','wrong_customer','wrong_method','duplicate_entry')))
)''');
            await customStatement(
              'INSERT INTO operations_v9 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v9 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE stock_moves_v9 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 product_id TEXT NOT NULL REFERENCES products(id),
 sale_line_id TEXT UNIQUE,
 purchase_line_id TEXT UNIQUE,
 pieces_delta INTEGER NOT NULL,
 value_delta INTEGER,
 shortage_override INTEGER NOT NULL DEFAULT 0 CHECK(shortage_override IN (0,1)),
 adjustment_kind TEXT CHECK(adjustment_kind IS NULL OR adjustment_kind IN ('expired','damaged','missing','count_correction','personal_consumption')),
 CHECK(NOT (sale_line_id IS NOT NULL AND purchase_line_id IS NOT NULL)),
 CHECK(
  (sale_line_id IS NOT NULL AND pieces_delta<0 AND adjustment_kind IS NULL)
  OR (purchase_line_id IS NOT NULL AND pieces_delta>0 AND value_delta IS NOT NULL AND value_delta>=0 AND adjustment_kind IS NULL AND shortage_override=0)
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NOT NULL AND pieces_delta!=0 AND shortage_override=0 AND (adjustment_kind='count_correction' OR pieces_delta<0))
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NULL AND pieces_delta>=0 AND shortage_override=0)
 ),
 FOREIGN KEY(sale_line_id,operation_id,product_id) REFERENCES sale_lines(id,sale_id,product_id),
 FOREIGN KEY(purchase_line_id,operation_id,product_id) REFERENCES purchase_lines(id,purchase_id,product_id)
)''');
            await customStatement(
              'INSERT INTO stock_moves_v9 SELECT id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind FROM stock_moves',
            );
            await customStatement('DROP TABLE stock_moves');
            await customStatement(
              'ALTER TABLE stock_moves_v9 RENAME TO stock_moves',
            );
            await customStatement(
              'CREATE INDEX stock_history ON stock_moves(product_id,operation_id)',
            );
            await customStatement('''
CREATE TABLE expenses (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 category TEXT NOT NULL CHECK(length(trim(category))>0),
 method TEXT NOT NULL CHECK(method IN ('cash','gcash','maya')),
 amount INTEGER NOT NULL CHECK(amount>0),
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0)
)''');
            await customStatement('''
CREATE TABLE owner_moves (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 kind TEXT NOT NULL CHECK(kind IN ('capital_in','cash_withdrawal','personal_consumption')),
 amount INTEGER CHECK(amount IS NULL OR amount>=0),
 stock_move_id TEXT UNIQUE REFERENCES stock_moves(id),
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 CHECK(
  (kind IN ('capital_in','cash_withdrawal') AND amount IS NOT NULL AND amount>0 AND stock_move_id IS NULL)
  OR (kind='personal_consumption' AND stock_move_id IS NOT NULL)
 )
)''');
            await customStatement('''
CREATE TABLE day_counts (
 business_date TEXT PRIMARY KEY NOT NULL,
 opening_cash INTEGER CHECK(opening_cash IS NULL OR opening_cash>=0),
 closing_cash INTEGER CHECK(closing_cash IS NULL OR closing_cash>=0),
 operation_id TEXT NOT NULL REFERENCES operations(id)
)''');
          }
          if (from < 10) {
            await customStatement('''
CREATE TABLE operations_v10 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment','debt_opening','debt_correction','repayment','repayment_reversal','expense','day_count','owner_move','sale_void','sale_return')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 reverses_id TEXT UNIQUE REFERENCES operations(id),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction')),
 CHECK(kind != 'debt_correction' OR reason_code IN ('notebook_overstatement','notebook_understatement','entry_error')),
 CHECK(kind != 'repayment_reversal' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_amount','wrong_customer','wrong_method','duplicate_entry'))),
 CHECK(kind != 'sale_void' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_items','wrong_quantity','wrong_payment','customer_cancelled')))
)''');
            await customStatement(
              'INSERT INTO operations_v10 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v10 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE stock_moves_v10 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 product_id TEXT NOT NULL REFERENCES products(id),
 sale_line_id TEXT UNIQUE,
 purchase_line_id TEXT UNIQUE,
 pieces_delta INTEGER NOT NULL,
 value_delta INTEGER,
 shortage_override INTEGER NOT NULL DEFAULT 0 CHECK(shortage_override IN (0,1)),
 adjustment_kind TEXT CHECK(adjustment_kind IS NULL OR adjustment_kind IN ('expired','damaged','missing','count_correction','personal_consumption','sale_void','sale_return')),
 CHECK(NOT (sale_line_id IS NOT NULL AND purchase_line_id IS NOT NULL)),
 CHECK(
  (sale_line_id IS NOT NULL AND pieces_delta<0 AND adjustment_kind IS NULL)
  OR (purchase_line_id IS NOT NULL AND pieces_delta>0 AND value_delta IS NOT NULL AND value_delta>=0 AND adjustment_kind IS NULL AND shortage_override=0)
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NOT NULL AND pieces_delta!=0 AND shortage_override=0 AND (adjustment_kind IN ('count_correction','sale_void','sale_return') OR pieces_delta<0))
  OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NULL AND pieces_delta>=0 AND shortage_override=0)
 ),
 FOREIGN KEY(sale_line_id,operation_id,product_id) REFERENCES sale_lines(id,sale_id,product_id),
 FOREIGN KEY(purchase_line_id,operation_id,product_id) REFERENCES purchase_lines(id,purchase_id,product_id)
)''');
            await customStatement(
              'INSERT INTO stock_moves_v10 SELECT id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind FROM stock_moves',
            );
            await customStatement('DROP TABLE stock_moves');
            await customStatement(
              'ALTER TABLE stock_moves_v10 RENAME TO stock_moves',
            );
            await customStatement(
              'CREATE INDEX stock_history ON stock_moves(product_id,operation_id)',
            );
            await customStatement('''
CREATE TABLE debt_entries_v10 (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 customer_id TEXT NOT NULL REFERENCES customers(id),
 kind TEXT NOT NULL CHECK(kind IN ('opening_balance','sale','balance_correction','repayment','repayment_reversal','sale_void','return_credit')),
 amount_delta INTEGER NOT NULL CHECK(amount_delta!=0),
 limit_override INTEGER NOT NULL DEFAULT 0 CHECK(limit_override IN (0,1))
)''');
            await customStatement(
              'INSERT INTO debt_entries_v10 SELECT id, operation_id, customer_id, kind, amount_delta, limit_override FROM debt_entries',
            );
            await customStatement('DROP TABLE debt_entries');
            await customStatement(
              'ALTER TABLE debt_entries_v10 RENAME TO debt_entries',
            );
            await customStatement(
              'CREATE INDEX customer_debt ON debt_entries(customer_id,operation_id)',
            );
            await customStatement('''
CREATE TABLE returns (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 sale_id TEXT NOT NULL REFERENCES sales(id),
 total INTEGER NOT NULL CHECK(total>0),
 debt_applied INTEGER NOT NULL DEFAULT 0 CHECK(debt_applied>=0),
 refund_due INTEGER NOT NULL DEFAULT 0 CHECK(refund_due>=0 AND total=debt_applied+refund_due),
 cash_refunded INTEGER NOT NULL DEFAULT 0 CHECK(cash_refunded>=0 AND cash_refunded<=refund_due)
)''');
            await customStatement('''
CREATE TABLE return_lines (
 id TEXT PRIMARY KEY NOT NULL,
 return_id TEXT NOT NULL REFERENCES returns(id),
 sale_line_id TEXT NOT NULL REFERENCES sale_lines(id),
 quantity INTEGER NOT NULL CHECK(quantity>0),
 reason TEXT NOT NULL CHECK(reason IN ('damaged','expired','wrong_item','customer_changed_mind')),
 resalable INTEGER NOT NULL CHECK(resalable IN (0,1)),
 amount INTEGER NOT NULL CHECK(amount>=0)
)''');
            await customStatement('''
CREATE TABLE app_settings (
 setting_key TEXT PRIMARY KEY NOT NULL,
 setting_value TEXT NOT NULL
)''');
          }
          if (from < 11) {
            await customStatement(
              'ALTER TABLE products ADD COLUMN archived_at INTEGER',
            );
            await customStatement(
              'ALTER TABLE customers ADD COLUMN archived_at INTEGER',
            );
            await customStatement('''
CREATE TABLE operations_v11 (
 id TEXT PRIMARY KEY NOT NULL,
 store_id TEXT NOT NULL REFERENCES stores(id),
 seq INTEGER NOT NULL UNIQUE,
 kind TEXT NOT NULL CHECK(kind IN ('opening','sale','purchase','price_change','stock_adjustment','debt_opening','debt_correction','repayment','repayment_reversal','expense','day_count','owner_move','sale_void','sale_return','refund_settlement','cost_revision','expense_correction')),
 recorded_at INTEGER NOT NULL,
 business_date TEXT NOT NULL,
 request_digest TEXT NOT NULL,
 reason_code TEXT,
 notes TEXT CHECK(notes IS NULL OR length(trim(notes))>0),
 reverses_id TEXT UNIQUE REFERENCES operations(id),
 CHECK(kind != 'stock_adjustment' OR reason_code IN ('expired','damaged','missing','count_correction')),
 CHECK(kind != 'debt_correction' OR reason_code IN ('notebook_overstatement','notebook_understatement','entry_error')),
 CHECK(kind != 'repayment_reversal' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_amount','wrong_customer','wrong_method','duplicate_entry'))),
 CHECK(kind != 'sale_void' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_items','wrong_quantity','wrong_payment','customer_cancelled'))),
 CHECK(kind != 'cost_revision' OR reason_code IN ('late_supplier_receipt','missing_opening_cost','cost_entry_error')),
 CHECK(kind != 'expense_correction' OR (reverses_id IS NOT NULL AND reason_code IN ('wrong_amount','wrong_category','wrong_method','duplicate_entry')))
)''');
            await customStatement(
              'INSERT INTO operations_v11 SELECT id, store_id, seq, kind, recorded_at, business_date, request_digest, reason_code, notes, reverses_id FROM operations',
            );
            await customStatement('DROP TABLE operations');
            await customStatement(
              'ALTER TABLE operations_v11 RENAME TO operations',
            );
            await customStatement(
              'CREATE INDEX by_date ON operations(business_date,seq)',
            );
            await customStatement('''
CREATE TABLE payments_v11 (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 method TEXT NOT NULL CHECK(method IN ('cash','gcash','maya')),
 received INTEGER NOT NULL CHECK(received>=0),
 applied INTEGER NOT NULL CHECK(applied>0),
 change_given INTEGER NOT NULL CHECK(change_given>=0),
 reference TEXT CHECK(reference IS NULL OR length(trim(reference))>0),
 verified_by_owner INTEGER NOT NULL DEFAULT 0 CHECK(verified_by_owner IN (0,1)),
 CHECK((method='cash' AND reference IS NULL AND received=applied+change_given) OR (method IN ('gcash','maya') AND verified_by_owner=1 AND change_given=0 AND received>=applied))
)''');
            await customStatement(
              'INSERT INTO payments_v11 SELECT id, method, received, applied, change_given, reference, verified_by_owner FROM payments',
            );
            await customStatement('DROP TABLE payments');
            await customStatement(
              'ALTER TABLE payments_v11 RENAME TO payments',
            );
            await customStatement('''
CREATE TABLE refunds (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 customer_id TEXT NOT NULL REFERENCES customers(id),
 method TEXT NOT NULL CHECK(method IN ('gcash','maya')),
 amount_due INTEGER NOT NULL CHECK(amount_due>0)
)''');
            await customStatement('''
CREATE TABLE settlements (
 id TEXT PRIMARY KEY NOT NULL REFERENCES operations(id),
 refund_id TEXT NOT NULL UNIQUE REFERENCES refunds(id),
 method TEXT NOT NULL CHECK(method IN ('gcash','maya')),
 amount INTEGER NOT NULL CHECK(amount>0),
 reference TEXT CHECK(reference IS NULL OR length(trim(reference))>0)
)''');
            await customStatement('''
CREATE TABLE cost_revisions (
 id TEXT PRIMARY KEY NOT NULL,
 operation_id TEXT NOT NULL REFERENCES operations(id),
 part_id TEXT NOT NULL REFERENCES cost_parts(id),
 prior_status TEXT NOT NULL,
 prior_cost INTEGER,
 revised_cost INTEGER NOT NULL CHECK(revised_cost>=0),
 prior_profit INTEGER,
 revised_profit INTEGER NOT NULL,
 UNIQUE(operation_id,part_id)
)''');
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
      await customStatement(
        'CREATE INDEX IF NOT EXISTS cost_revisions_part ON cost_revisions(part_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS return_lines_sale_line ON return_lines(sale_line_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS return_lines_return ON return_lines(return_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS returns_sale ON returns(sale_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS stock_moves_op ON stock_moves(operation_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS debt_entries_op ON debt_entries(operation_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS price_changes_op ON price_changes(operation_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS operations_kind_seq ON operations(kind, seq)',
      );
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
      "INSERT INTO operations (id, store_id, seq, kind, recorded_at, business_date, request_digest) VALUES (?,?,1,'opening',?,?,'fixture-v1')",
      [opening, storeId, now.millisecondsSinceEpoch, manilaDay(now)],
    );
    if (!seedDemoData) return;
    for (final item in catalog) {
      final product = ids.v4();
      final iconKey = item.name.toLowerCase();
      await customStatement(
        'INSERT INTO products (id, name, tracked, category, favorite, image_key, low_stock_threshold, archived_at) VALUES (?,?,1,NULL,0,?,NULL,NULL)',
        [product, item.name, iconKey],
      );
      await customStatement("INSERT INTO units VALUES (?,?,'piece',1,?,NULL)", [
        unitId(item.name),
        product,
        item.price,
      ]);
      await customStatement(
        'INSERT INTO stock_moves (id, operation_id, product_id, sale_line_id, purchase_line_id, pieces_delta, value_delta, shortage_override, adjustment_kind) VALUES (?,?,?,NULL,NULL,100,NULL,0,NULL)',
        [ids.v4(), opening, product],
      );
    }
  }
}

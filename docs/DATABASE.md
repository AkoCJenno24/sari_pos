# Local database design and entity relationships

[Architecture](ARCHITECTURE.md) · [Rules](BUSINESS_RULES.md) · [Scenarios](../TASKS.md)

Proposed logical schema for one store per SQLite file. **POS-001 has no database.** Create only version 1 at POS-002 after approval. Grow the model through migrations as each workflow arrives. The diagram shows the target relationships, including later extensions.

## Entity relationship diagram

```mermaid
erDiagram
    stores ||--o{ operations : records
    operations ||--o| sales : posts
    products ||--|{ units : offers
    customers o|--o{ sales : owes_on
    sales ||--|{ sale_lines : contains
    units o|--o{ sale_lines : snapshots
    sale_lines ||--|{ cost_parts : splits
    operations ||--o| payments : receives
    operations ||--o{ stock_moves : changes
    products ||--o{ stock_moves : tracks
    sale_lines o|--o{ stock_moves : explains
    operations ||--o| purchases : receives
    purchases ||--|{ purchase_lines : contains
    units ||--o{ purchase_lines : supplies
    purchase_lines o|--o{ stock_moves : adds
    operations ||--o{ debt_entries : posts
    customers ||--o{ debt_entries : accumulates
    operations ||--o| returns : records
    sales ||--o{ returns : limits
    returns ||--|{ return_lines : includes
    sale_lines ||--o{ return_lines : limits
    operations ||--o| refunds : creates
    refunds ||--o| settlements : clears
    operations ||--o| settlements : records
    operations ||--o| expenses : pays
    operations ||--o| owner_moves : records
    operations ||--o{ cost_revisions : authorizes
    cost_parts ||--o{ cost_revisions : revises
    operations ||--o| outbox : queues
```

Read each relationship from left to right. A sale has one or more lines. A unit is optional on a line only for Quick Sale. Payments and movements share the parent operation ID with the sale or other originating record. The diagram omits settings, auxiliary history fields and indexes.

## Conventions

- Each table has a text UUID primary key called `id` unless marked with a shared key. Generate IDs offline. References below use the target's primary key. Enforce foreign keys on every connection and restrict deletion of referenced rows.
- Required by default. A question mark means nullable. Use SQLite INTEGER for centavos, whole quantities, UTC milliseconds, local sequence and booleans constrained to 0 or 1. Use TEXT for IDs, labels, validated codes and ISO calendar dates. Reject overflow, including intermediate products. Never store decimal money as floating point.
- Propose Asia/Manila as the store calendar. Save the business date when posting, alongside the UTC timestamp. Query date intervals from inclusive start to exclusive next day. Use sequence for local ordering when timestamps tie or the clock changes.
- All business rows belong to the single store in the file. Bind cloud records to the verified store independently. An operation groups one business action. Its detail rows hold the facts, so no separate event replay engine is needed.

## Version 1 · POS-002

The [Drift schema](../lib/infrastructure/database/schema.drift) and [migration](../lib/infrastructure/database/database.dart) implement version 1. Native builds use a single application support file named `sari-demo.sqlite`. Initial creation seeds one fictional store and an opening operation with 100 Coffee and 100 Soap pieces. Each fixed sample has a deterministic unit UUID. The checkout assigns a random UUID to each new confirmation. The local business date uses Manila time. All fixture costs are unknown. Stock shortages stop the prototype sale pending review. The full override and correction workflows belong to the inventory milestones.

The [local sale service](../lib/infrastructure/database/local_sales.dart) checks the operation ID and SHA-256 request digest before looking up current prices and stock. A retry with the same contents returns the original payment. A different request using the same ID fails. After an uncertain response the screen keeps the same draft and ID until retry. After process restart the home screen shows the last saved receipt amounts and operation number. The browser preview has no SQLite file.

| Table | Columns beyond default ID and integrity rules |
| --- | --- |
| stores | singleton flag unique and fixed to 1, time_zone. Create a fictional store locally. |
| operations | store_id → stores, seq unique increasing, kind, recorded_at, business_date, request_digest. Use the sale ID as the operation ID. Start with opening stock and cash sale kinds. |
| products | name nonblank, tracked flag. A tracked product needs an opening movement even for zero. |
| units | product_id → products, label, pieces_per_unit > 0, price ≥ 0. Unique product and label. Require one base piece unit with factor 1. Start with pieces. |
| sales | Shared ID → operations, total ≥ 0. Require at least one line and one cash payment for the cash scenario. |
| sale_lines | sale_id → sales, position, unit_id → units, name_snapshot, unit_label, factor > 0, quantity > 0, unit_price ≥ 0. Unique sale and position. Line revenue = quantity × unit_price. |
| cost_parts | line_id → sale_lines, part_no, pieces > 0, revenue ≥ 0, cost_total?, status. Unique line and part number. Known requires a nonnegative cost, unknown or shortage requires null. Begin with one part per line when possible. |
| payments | Shared ID → operations, method, received, applied, change_given, all amounts nonnegative. Cash only initially. Require received = applied + change_given and applied = sale total. |
| stock_moves | operation_id → operations, product_id → products, sale_line_id? → sale_lines, kind, pieces_delta, value_delta?. Signed values, null for unknown value. A sale movement references its own line and matching product. One sale issue per tracked line. |

Apply row checks in SQLite. Validate parent kinds, same-operation references, required child counts and aggregate equations in the transaction service. Use composite foreign keys for same-parent links where possible. Index operations by (business_date, seq), stock_moves by (product_id, operation_id), and child foreign keys used for joins. Use unique partial indexes for sale issues and base units. Avoid duplicating indexes already covered by unique keys.

### Commit protocol and retries

1. Freeze a validated request with a new sale UUID and canonical digest of its inputs. Include line order, prices, quantities, tender and applicable confirmations. Reuse this ID and digest for the same attempt. Generate a new ID for a genuinely new sale even if the basket matches.
2. Start one serialized Drift write transaction. Look up the ID first. A matching digest returns the existing receipt. Different content under the same ID is an error. A uniqueness race must roll back and re-read before reporting success.
3. Read current units, stock and later debt in this transaction. Revalidate quantities, prices and warnings. If review is needed, exit without writes. Never hold the transaction open during a prompt.
4. Insert the operation, header, lines, cost parts, payment, tracked issues and, when introduced, debt and premium upload rows. Check line revenue sums to header total, parts sum to each line's pieces and revenue, and tracked issue = −quantity × factor. Untracked items have no movements.
5. Commit once. Only then display success. On write failure roll back everything. If acknowledgement is lost, look up the same ID. After process death show the most recent committed receipt for review before re-entering an uncertain sale. Never automatically replay a cart with a new ID.

For the cashier example, expect one sale of 4,500 centavos, two lines totaling three pieces, 10,000 received, 4,500 applied and 5,500 change. With both products tracked, stock changes by −2 and −1. Opening movements remain separate.

## Later local migrations

Each reference to an operation below is a foreign key to operations. A shared operation key permits one detail row per operation. Keep completed financial rows immutable. Derive void, reversal and settlement status from linked entries.

| Area | Tables and changes |
| --- | --- |
| Catalog | Add category?, favorite, image_key?, low_stock_threshold?, archived_at? to products. Add barcode? to units with unique nonblank lookup. Add price_changes(operation_id, unit_id → units, old_price, new_price). Keep historical factors and prices on lines. Quick Sale permits a null unit and optional name and cost. |
| Purchasing | purchases(shared operation key, supplier?, method, total), purchase_lines(purchase_id → purchases, unit_id → units, quantity, factor, unit_label, cost_total). Add purchase_line_id? → purchase_lines to stock_moves. Preserve latest supplier cost from the last receipt, compared per base unit. |
| Customers | customers(nickname, mobile?, address?, notes?, credit_limit?, archived_at?). Add customer_id? → customers to sales. debt_entries(operation_id, customer_id → customers, kind, amount_delta, limit_override). Index by customer and operation. Positive adds debt. Require a customer for credit. |
| Receipts | Extend payments to cash, GCash and Maya, with reference? and verified_by_owner. Allow at most one payment per sale or collection. For full utang omit payment. Sale total = applied + new debt. Collection debt delta = −applied. No invoice allocations. |
| Refunds | refunds(shared originating operation key, customer_id? → customers, amount_due > 0). settlements(shared settlement operation key, refund_id → refunds unique, method, amount, reference?). Require exact settlement once. A wallet collection has zero cash change and received = applied + excess owed. |
| Spending and counts | expenses(shared operation key, category, method, amount > 0, notes?), owner_moves(shared operation key, kind, amount?, stock_move_id? → stock_moves), day_counts(business_date unique, opening_cash?, closing_cash?, operation_id). Distinguish missing opening cash from zero. Link consumption to stock at cost. |
| Corrections | Extend operations with reverses_id? → operations unique, replaces_id? → operations, reason_code?, notes?. Require an allowed code for void, repayment reversal, expense correction, balance correction, stock adjustment and historical cost correction. Reject reversing a reversal or duplicating its effect. |
| Merchandise returns | returns(shared operation key, sale_id → sales), return_lines(return_id → returns, sale_line_id → sale_lines, quantity, reason, resalable, amount). Link stock_moves to return_line_id? → return_lines. Validate original sale membership and cumulative quantity. Retain original unit conversion. |
| Cost audit | cost_revisions(operation_id, part_id → cost_parts, prior_status, prior_cost?, revised_cost, prior_profit?, revised_profit). Unique operation and part. Preserve the original part. Use the latest revision by sequence for that part in its original sales period. |
| Activity and recovery | Add shortage_override to sale issues. Record adjustment classification, purchase costs, before/after prices, cash counts and restore source versions against operations. Build history from operations and details. Add [recovery metadata](OFFLINE_AND_SECURITY.md) only with cloud milestones. |

Do not cascade financial deletes. Check all historical references and unresolved balances or stock in one transaction before deletion or archive. Only unused entries can be deleted. Archive used entries after resolution. Restore by clearing the archive timestamp. Keep active selection separate from history.

## Reconciliation rules

- **Stock** equals summed piece movements. For fully known positive stock keep remaining value V and pieces Q from movements. Add the purchase total and pieces together. Proposed allocation for k covered pieces is the integer quotient of V × k divided by Q. Subtract that allocation and k before the next issue. The last issue takes the entire remainder. For 10,000 centavos across 12 single issues this yields eight at 833 and four at 834. Never multiply a rounded displayed average back into inventory.
- **Partial shortage** splits the line into covered and excess parts. For two ₱10 items on hand and five sold at ₱15, allocate ₱20 cost to ₱30 revenue and flag ₱45 revenue unknown. Stock becomes −3. For a pack spanning both parts propose proportional revenue by pieces with the remainder on the last part. Confirm that convention before use. Keep mixed unknown balances and deficit restocking policy open.
- **Money** comes from signed operation effects. Count applied cash, gross wallet receipts, actual settlements, expenses, purchases and owner cash movements once each. Reverse the original effects once via the linked reversal. Never count both a derived reversal and a second compensating cash entry. Physical stock and debt use explicit signed compensating rows. A replacement is independent.
- **Returns** reduce merchandise revenue once. For a credit sale reduce current combined debt by the lesser of debt and return value. Record the rest as owed until refunded. Only sellable goods return to available stock. Keep damaged-return costing, cross-day attribution, voids after collection and reversals after refund settlement pending owner decisions.
- **Profit** sums known-part revenue less corresponding costs, showing unknown revenue separately. Deduct operating expenses and classified inventory losses once. A historical correction changes selected profit inputs only. Preserve the original movement values. Do not let a later restock overwrite the past.

## Migration safety

Create version 1 from an empty file. There is no demo data to import. Keep a schema snapshot and fictional fixture per released version. Upgrade a copy under exclusive application access, apply ordered migrations transactionally, validate foreign keys, integrity, counts and financial totals, then activate the verified file with a recoverable switch. Allow for free space and include all committed data when staging. On interruption reopen the last valid version or request an app update. Never reset the store on error. Test fresh creation, every supported upgrade path and older cloud restores against the same target schema.

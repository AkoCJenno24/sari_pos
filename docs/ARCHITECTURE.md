# Sari POS technical architecture

Proposed 15 December 2026 · [Approved product baseline](PRD.md) · [Owner decisions](DECISIONS.md) · [Open questions](OWNER_REVIEW.md)

**Build one Flutter app. Give the phone responsibility for completing each sale.** A cashier can give change even when the internet is down. Once persistence arrives, a successful confirmation means every part of the sale is saved on the phone. The backup indicator answers a separate question about what could be recovered if the phone disappeared.

| Design guide | What it covers |
| --- | --- |
| [Database and entity relationships](DATABASE.md) | First migration, future tables, constraints, costing and recovery after a crash |
| [Offline operation, cloud and security](OFFLINE_AND_SECURITY.md) | Registration, local unlock, backup protocol, restore, plans and future sync |
| [Test strategy](TESTING.md) | Test layers, failure injection, device evidence and release checks |

These are engineering recommendations. The [roadmap](ROADMAP.md) controls sequencing. No code, cloud setup, owner acceptance or external testing follows from this document.

## Stack and scope by stage

| Stage | Introduce | Why now |
| --- | --- | --- |
| POS-001 | Flutter, Dart, Material widgets, Navigator, one screen-flow controller with immutable state, flutter_test | Fake catalog in memory. A few screens need no database, account, plugins or remote assets. Closing the process clears the demo. |
| POS-002 after approval | Drift over SQLite, generated typed queries, versioned migrations, local UUIDs | One file per store and one transaction per operation. Prove durability before cloud work. |
| Core and internal MVP | Flutter localization with English and Filipino ARB files, offline camera barcode reader, local PDF and CSV writers, native share sheet, platform unlock | Add each adapter with its milestone. Check scanner availability on a fresh offline install. Keep name search available. |
| As flows grow | Prefer Riverpod for sharing dependencies and watching store queries, GoRouter for nested navigation and access redirects | Adopt when multiple screens need them. Replace the corresponding simple wiring once. Keep domain code independent. |
| Phases 5–7 | Proposed Supabase Auth, Postgres for ownership and recovery metadata, private Storage for backup files, small server functions for publication and retention | One managed backend. Defer provider costs and operations until the offline day reconciles. |
| Phases 8–9 | Review multi-device reconciliation first, then a read-only web reporting client | The first cloud format serves recovery. A dashboard needs queryable synchronized data and separate authorization tests. |

Use one deployable app with modules by business area. Keep dependencies in one package until a second consumer needs shared code. Pin the app lockfile, review maintenance, license, platform support and offline behavior before adding plugins. Avoid a second database, dedicated API fleet or paid design dependency.

## Flutter layout

Proposed paths only. Create directories when the first file needs them.

```text
lib/
  main.dart                         startup
  app/                              dependency wiring, navigation, theme
  l10n/                             English and Filipino strings
  core/                             centavos, calendar, IDs, shared errors
  features/
    checkout/
      presentation/                 product grid, review, completion
      application/                  cart controller, confirm sale
      domain/                       lines, tender, validation, receipt
      data/                         fake catalog first, local queries later
    dashboard/                      overview and shortcuts
    catalog/                        products, units, search, scanning
    inventory/                      receipts, costs, adjustments
    utang/                          customers, balances, repayments
    cashbook/                       expenses, owner movements, counts
    history/                        activity, corrections and returns
    reports/                        queries, period filters, exports
    access/                         lock, account and plan state
    recovery/                       backup queue and restore
  infrastructure/
    database/                       Drift tables, migrations, transaction scope
    platform/                       camera, secure storage, sharing
    cloud/                          authenticated remote adapters
test/
  core/                             pure Dart checks
  features/                         domain, controller and widget tests
  database/                         constraints, transactions and upgrades
integration_test/                   device and recovery scenarios
```

Start with main, checkout, money, the chosen entry screen and matching tests. Keep the cart above both checkout routes. App startup supplies the clock, ID generator and storage implementation. Widgets issue commands and display state. Application services coordinate work. Pure Dart rules take values and return results or typed errors. Data adapters implement the interfaces those services need. Only the outer layers import Drift, Flutter plugins or the cloud SDK.

## A sale from tap to receipt

1. Open the dashboard in the full product. A minimal dashboard remains a proposal for the demo. New Sale starts empty. Add whole items on a grid, then open a separate Review & Pay route. Editing the cart recomputes totals and invalidates stale warnings.
2. Parse money directly from decimal text into centavos. Reject blank, negative, malformed and over-precision input. Check integer ranges before arithmetic. Offer manual cash and Exact Amount. Show any shortage and disable ordinary confirmation until covered.
3. Move from editing to submitting synchronously on a valid tap. Freeze the basket and disable repeated taps and navigation that would resubmit it. POS-001 produces one in-memory result only. It has no stock effects, tax, discounts, printing, login or saved history.
4. From POS-002, call one local sale service with a stable operation ID. Recheck current records inside the transaction. If stock, prices or debt changed, return for review without committing stale choices. Collect decisions outside the transaction. See [commit protocol](DATABASE.md).
5. On success keep total, received and change visible until New Sale clears the draft or Back to Dashboard exits. On a known rollback preserve inputs and explain how to retry. If the result is uncertain, resolve the existing ID before allowing another submission.

Design for a small phone first. Keep the total and change above the keyboard, use large controls, format ₱ amounts with two decimals and translate errors at the screen boundary. Changing language must preserve the draft and amounts.

## Business logic ownership

Follow the [business rules](BUSINESS_RULES.md). One application service owns each write transaction across modules. A sale must never depend on a later screen or background job to deduct stock.

| Owner | Rule and output |
| --- | --- |
| Checkout | Sum quantity × unit price. Allow one immediate cash, GCash or Maya payment plus explicitly chosen utang. Full utang has no immediate receipt. A wallet requires independent owner confirmation. The app never moves funds. |
| Inventory | Convert to whole base units. For shortages offer Update Stock, Sell Anyway or Cancel. Save the explicit override. Distinguish moving average from the last supplier price. Only an explicit price edit changes future prices. |
| Utang | Add the unpaid portion to one customer balance. Warn only above the limit and allow override. Collections reduce aggregate debt. Notebook opening balances and reasoned adjustments affect only debt. Route merchandise through checkout. Exclude cash loans. |
| Cashbook | Sum actual signed cash flows. With opening cash add that sum to the count. With no count show signed movement and a missing-start notice. Closing is optional. Capital, withdrawals and family consumption stay outside operating profit. |
| History | Append linked corrections. Require predefined reasons for the six correction types in the rules. Keep notes optional. Reverse once, record replacements separately and cap cumulative returns at original quantities. |
| Reporting | Use the same local queries for the dashboard, eight reports and offline PDF/CSV. Group each source by operation before joining to prevent counting a payment once per line. Apply one plan-aware date range to views and exports. |
| Access | Check plan at premium feature entry. Never interrupt an in-flight sale or restrict daily operations, old debt collection or individual transaction lookup. |

**Example.** Sell goods worth ₱150 with known cost ₱90. Receive ₱50 cash and put ₱100 on utang. Today's sales rise ₱150, known gross profit rises ₱60, cash rises ₱50 and debt rises ₱100. Collecting ₱100 tomorrow increases tomorrow's cash and clears the debt. Profit stays unchanged.

## Performance, scale and cost

- Keep a single local writer. Run database work away from the UI thread and keep write transactions short. Use indexed lookups, paged history, thumbnails and bounded report queries. Generate large exports in chunks from a consistent read.
- Start with totals derived from activity. Measure on the pilot phone before adding cached summaries. Any summary must rebuild from the same records and reconcile after corrections.
- Track time to first usable screen, search, local confirmation, export and restore as history grows. Measure storage per store, backup bytes per day, retained versions, download traffic and backend requests before setting prices. Never impose subscription count caps to control load.
- One active phone avoids conflicting offline edits today. Stable identifiers and immutable financial history leave room for later synchronization. The main trade-off is exposure to loss between backups.

## Decisions to bring back to the owner

First choose the POS-001 entry flow and review a small-phone layout before authorizing code. At later milestones resolve the [owner review items](OWNER_REVIEW.md), including cross-day corrections, deficit valuation, damaged returns, opening count timing and recovery policy. Also confirm week boundaries and the treatment of mixed known and unknown stock costs before implementing those calculations. Keep unresolved financial cases out of automatic posting.

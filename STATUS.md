# Project status

Current phase | POS-008 (Wallet entries: GCash & Maya) implemented — Increment 1 (POS-003–POS-008: Sell offline) complete for internal review.
Next | Commit POS-008, optionally rebuild & install the updated APK on your itel S688LN to test POS-003–POS-008 together offline, or proceed to Increment 2: POS-009 (Tingi & purchasing) and POS-010 (Stock adjustments).
POS-001 owner acceptance | Approved 15 December 2026.
POS-002 owner acceptance | Pending.
POS-003 – POS-008 owner acceptance | Pending.

## 2026-12-15 | POS-008 Wallet entries (GCash & Maya)

- Extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with single-select `PaymentMethod` (`cash`, `gcash`, `maya`), optional `reference`, and explicit `walletVerified` confirmation (invalidated automatically when cart or method changes; one immediate method per sale).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 4 with transactional `v1/v2/v3 -> v4` migration: `payments` now supports `cash`, `gcash`, and `maya` with nullable non-blank `reference`, `verified_by_owner = 1`, and `change_given = 0` for digital receipts, and `dailySalesSummary` tracks `cash_applied`, `gcash_total`, and `maya_total` separately.
- Updated [local_sales.dart](lib/infrastructure/database/local_sales.dart), [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart), [payment.dart](lib/features/checkout/presentation/payment.dart), [receipt.dart](lib/features/checkout/presentation/receipt.dart), and [dashboard.dart](lib/features/dashboard/dashboard.dart): GCash/Maya prompt the owner to verify transfer before confirming, support optional reference numbers, display separate digital totals with no wallet balances and zero drawer cash movement, and preserve the compact 320 × 568 cash layout without scrolling.
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 41 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart) (including the ₱150 GCash without ref + ₱60 Maya with ref scenario from `TASKS.md`).
- Partial wallet + utang split remains wired to arrive with customer accounts in POS-011/POS-012. Physical device test feedback from `itel_S688LN` remains pending.

## 2026-12-15 | POS-007 Checkout & Android toolchain setup

- Set up Eclipse Temurin JDK 17 (`C:\Users\admin\jdk-17`), Android SDK (`platform-tools`, `platforms;android-36`, `build-tools;36.0.0`, `ndk;28.2.13676358`), built `build\app\outputs\flutter-apk\app-release.apk` (53.5 MB), and installed/launched on physical `itel_S688LN` (`1557525595001075`).
- Enhanced [payment.dart](lib/features/checkout/presentation/payment.dart) with single-line item-count header and per-line subtotals (`unit price · line subtotal`) for both registered items and Quick Sale lines, keeping 320 × 568 Filipino layout clean.
- Added removable Quick Sale item chips above the cart footer in [selection.dart](lib/features/checkout/presentation/selection.dart) and an itemized line summary on [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Added dedicated POS-007 acceptance coverage in [widget_test.dart](test/widget_test.dart) verifying disabled empty state, mixed registered + Quick Sale quantity edits, removing down to the last item, absence of denomination buttons, exact & excess cash, receipt line summary, and both completion exits (`New Sale` and `Back to Dashboard`).
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 38 tests with zero warnings.
- Still pending: owner's physical phone test feedback from `itel_S688LN` (airplane mode, force-close restart, one-handed usability).

## 2026-12-15 | POS-006 Quick Sale

- Added pure Dart Quick Sale domain model and validation in [quick_sale.dart](lib/features/checkout/domain/quick_sale.dart) requiring a selling price above ₱0.00 while keeping name and unit cost optional (never inventing `0` for missing cost).
- Extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with `quickItems`, `adjustQuick`, `addQuick`, and `removeQuick`.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 3 with transactional `v1/v2 -> v3` migration so `sale_lines` permits nullable `(unit_id, product_id)` for Quick Sale while preserving foreign keys for registered items.
- Updated [local_sales.dart](lib/infrastructure/database/local_sales.dart) to persist Quick Sale lines with `NULL` unit/product IDs, `'known'` vs `'unknown'` (`NULL`) cost parts, no stock movement, and digest replay protection.
- Added [quick_sale_dialog.dart](lib/features/checkout/presentation/quick_sale_dialog.dart) and wired Quick Sale into [selection.dart](lib/features/checkout/presentation/selection.dart) and [payment.dart](lib/features/checkout/presentation/payment.dart).
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 36 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (including the ₱250 known-cost + ₱200 unknown-cost Quick Sale scenario from `TASKS.md`), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials, native camera barcode plugin, airplane mode, and accessibility checks.

## 2026-12-15 | POS-005 find products & repo organization

- Organized the repository: moved 13 planning/spec Markdown documents into `docs/` with 130 verified local links (0 broken), removed `build/`, and initialized Git on `main`.
- Added pure Dart catalog filtering and barcode matching in [product_search.dart](lib/features/catalog/domain/product_search.dart) (`extractCategories`, `filterProducts`, `findByBarcode`).
- Added an offline `BarcodeScanner` interface and default `OfflineBarcodeScanner` dialog in [barcode_scanner.dart](lib/features/catalog/application/barcode_scanner.dart), wired through [main.dart](lib/main.dart) and [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Updated [selection.dart](lib/features/checkout/presentation/selection.dart) with name/barcode search, Favorites / All / Category filter chips (opening on Favorites when any favorite exists), offline barcode scan (+1 piece on match), and graceful camera-denied fallback that leaves name search and the grid usable.
- Formatted all 29 Dart files, ran `flutter analyze` with no issues, and passed all 33 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart).
- Still unverified: native Android/iOS camera barcode scanning plugin integration, physical device restart, Back gestures, airplane mode, and accessibility trials.

## 2026-12-15 | POS-002 hardening, POS-003 bilingual dashboard & POS-004 product setup

- Removed unused local IDE metadata (`.idea/` and `sari_pos.iml`).
- Applied POS-002 hardening: fixed negative centavo formatting and added `signedPesos` in [money.dart](lib/core/money.dart), guarded sequence generation with `COALESCE(MAX(seq), 0) + 1` in [local_sales.dart](lib/infrastructure/database/local_sales.dart), and read persisted `SavedReceipt` figures in [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 2 with transactional `v1 -> v2` migration: added `category`, `favorite`, `image_key`, `low_stock_threshold` to `products`, unique non-blank `barcode` to `units`, and separate `dailySalesSummary` / `dailyCostSummary` queries.
- Implemented POS-003 in [dashboard.dart](lib/features/dashboard/dashboard.dart) and [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart): bilingual English/Filipino daily sales, transaction count, known profit with missing-cost notice, expenses, signed cash movement (`No opening cash` notice), utang, low-stock alert banner, and shortcuts (`New Sale`, `Products`, `Utang`, `Expenses`) while keeping `Last saved sale #N` visible at the top.
- Implemented POS-004 in [product.dart](lib/features/catalog/domain/product.dart), [store_workspace.dart](lib/features/catalog/application/store_workspace.dart), [products_page.dart](lib/features/catalog/presentation/products_page.dart), and [selection.dart](lib/features/checkout/presentation/selection.dart): save products with name and selling price only (no cost required), optional category/barcode/icon/favorite, required opening stock when tracking is enabled, low-stock threshold alerts (`available < low_stock_threshold`, never for untracked items), duplicate name/barcode rejection, and live checkout catalog loading.
- Formatted all 27 Dart files, ran `flutter analyze` with no issues, and passed all 30 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (including v1 → v2 migration and POS-004 SQLite persistence), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device restart, Back gestures, airplane mode, and accessibility trials. Utang and Expenses shortcuts remain placeholders pending POS-011/POS-013.

## 2026-12-15 | POS-002 confirmation and Back navigation

- Reproduced the race with system Back and the toolbar Back button immediately after Confirm cash, before pumping a frame. Both tests left the saving screen before the fix.
- The payment route now checks the checkout lock when a pop is requested. This covers system Back, toolbar Back and direct navigator pops, including the gap before the next frame. A pending or uncertain save stays protected. A rejected sale restores editing and Back.
- The checkout state drives receipt display. The payment form can unmount during saving. If the payment route is removed externally, the selection screen displays the pending operation and then the saved receipt.
- Formatted the five touched Dart files. Flutter analysis found no issues and all 25 tests passed, including five new widget regressions in [widget_test.dart](test/widget_test.dart). Physical Android and iOS Back gestures remain unverified.

## 2026-12-15 | POS-002 local sale integrity

- Added the [version 1 Drift schema](lib/infrastructure/database/schema.drift), generated bindings and transactional initialization. Android and iOS use an app-local SQLite file. The browser preview retains the POS-001 in-memory behavior.
- A unique operation ID covers the receipt, cash payment, item and price snapshots, unknown costs and stock issues. Checkout waits for commit. Retrying an uncertain result reuses the same ID. Home shows the most recent saved sale for restart review.
- Technical fixture choices include 100 pieces of each fictional product, no known supplier costs and a Manila business date. Shortages block this demo until quantities are reduced. Full shortage overrides and restocking remain inventory work. No cloud or real data.
- Flutter 3.50.3 on Windows 10. Formatted 21 Dart files, ran Flutter analysis with no issues and passed all 20 tests, including 12 temporary file-backed SQLite tests. Release web build succeeded with local renderer assets.
- Verified ₱45 total, ₱100 received, ₱55 change and 98 Coffee and 99 Soap remaining after replay. Tested six injected write failures, reopen, concurrent retries, changed prices and stock, lost acknowledgement, initial migration interruption and future schema rejection. The UI test verified no success before confirmation and safe retry.
- Still unverified on a phone are native installation, forced termination during commit, physical disk exhaustion, airplane mode and one-handed accessibility. Closing and reopening a database in tests does not reproduce a device power loss. No physical Android or iOS trial was run.

## 2026-12-15 | POS-001 accepted

The owner explicitly approved POS-001. POS-002 can proceed. No physical device results were supplied with approval.

## 2026-12-15 | POS-001 offline cash prototype

- Initialized Flutter Android, iOS and web targets in place. Used the proposed minimal Tindahan home screen, English and Filipino switching, a two-product grid, a separate cash review route and a receipt. Added a discard prompt for nonempty carts. No login, real payments, stock changes, cloud services or storage.
- Implemented integer centavo parsing, whole-piece edits, keypad validation, Exact Amount and single confirmation in memory. The cart clears on a fresh launch. Durable duplicate protection awaits POS-002.
- Installed the checksum-verified stable Flutter 3.50.3 SDK with Dart 3.14.3 under the user profile and added Flutter and the existing Codex Git command directory to the user PATH. Windows 10 Pro, Chrome and Edge detected. No Android SDK, Java or adb on PATH, no mobile target detected. Visual Studio is missing for optional Windows desktop builds. iOS requires macOS and Xcode.
- Formatted 14 Dart files. Flutter analysis found no issues and all 7 tests passed. The 320 × 568 widget trial covered ₱45 → ₱32 → ₱45, ₱5 short, exact payment, ₱55 and ₱0.50 change, rapid confirmation and both exits. Tests also covered invalid input, language switching, larger text, discard and a fresh widget tree. Fixed an off-screen Delete key during validation.
- Built the release web preview with local rendering assets and visually verified the home screen in the in-app browser. See [run instructions](README.md). Browser and widget checks do not establish airplane-mode operation on a physical phone.
- Outstanding checks include installation, cold restart, safe areas, one-handed reach, screen readers and actual trial times. At enlarged text sizes the payment screen can scroll. Record device, OS, language and friction with the [cashier script](TASKS.md). No owner feedback or acceptance recorded.

## 2026-12-15 | Tindahan design approved

- The owner approved [Tindahan](docs/UX_DIRECTIONS.md) after reviewing three dashboard and checkout directions. Recorded the selection in [Owner review](docs/OWNER_REVIEW.md).
- Browser mockup checks covered 320 and 368 pixel widths, a ₱5 shortage and ₱0.50 and ₱55 change. Physical phone and accessibility trials remain pending.
- Design documentation only. Implementation awaits separate authorization. No Flutter checks were run.

## 2026-12-15 | Architecture proposal

- Added [architecture and Flutter layout](docs/ARCHITECTURE.md), [schema and ER diagram](docs/DATABASE.md), [offline operation, recovery and security](docs/OFFLINE_AND_SECURITY.md) and [testing strategy](docs/TESTING.md). Linked them from [README](README.md).
- Reviewed the approved baseline and all project documents. Technical recommendations remain proposals. The demo entry screen, inventory and correction edge cases, recovery policies and commercial decisions remain open at their respective milestones.
- Verified 95 local links across 16 Markdown files and test-plan references to all 35 backlog IDs. Checked 29 diagram relationships and 21 entity names against the design text. Mermaid rendering was not tested.
- Documentation only. No application, database or cloud changes. Flutter analysis, automated tests and device checks were not run.

## 2026-12-15 | Planning baseline approved

- The owner selected Option A. Recorded approval in [DECISIONS.md](docs/DECISIONS.md), [PRD.md](docs/PRD.md) and [OWNER_REVIEW.md](docs/OWNER_REVIEW.md).
- Open issues remain assigned to their milestones. Coding has not been authorized. No implementation milestone has been accepted.
- Documentation only. No Flutter checks run.

## 2026-12-15 | Product discovery, round 15

- Recorded 71 A, 72 B, 73 B, 74 B and 75 B in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, risks and roadmap. Added POS-033 through POS-035 and proposed checks for digital refunds, historical costs and correction reasons.
- Prepared [OWNER_REVIEW.md](docs/OWNER_REVIEW.md) with remaining decisions by milestone. Planning approval and demo acceptance are separate and pending.
- Verified that the backlog and acceptance criteria each contain POS-001 through POS-035 exactly once. All 59 local Markdown links checked resolved. Verified sample arithmetic for refund owed, net cash movement and selected historical costs.
- Documentation only. No application code changed. Flutter analysis, app tests and manual device checks have not run.

## 2026-12-15 | Product discovery, round 14

- Recorded 66 D, 67 C, 68 B, 69 B and 70 D in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, rules, roadmap and report and recovery checks. Added POS-032 for product and customer archives in phase 3.
- Backup history after a trial without subscription and account closure remain open. Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 13

- Recorded 61 B, 62 B, 63 B, 64 C and 65 B in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, rules, backlog and acceptance examples for POS-009, POS-010 and POS-016.
- Checked example arithmetic for purchases, weighted cost, pack rounding, partial shortages and losses. Historical cost correction details and unexplained stock discrepancies remain open.
- Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 12

- Recorded 56 A, 57 C, 58 A, 59 C and 60 A in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, backlog, tasks and checks for POS-011, POS-012 and POS-022.
- Cash lending timing, digital overpayments and mandatory reversal reasons remain open. Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 11

- Recorded 51 A, 52 D, 53 C, 54 B and 55 D in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, roadmap, risks and checks for POS-028 and POS-029.
- The Android pilot is internal. The 60-day trial starts at setup completion. Offline expiry allows seven days of grace. The free reporting window and pricing remain open.
- Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, revised round 10

- Recorded 46 C, 47 C, 48 D, 49 E and 50 A in [DECISIONS.md](docs/DECISIONS.md). Internal validation is authorized. Pilot participation remains open.
- Updated [ROADMAP.md](docs/ROADMAP.md). Drafted [PRD.md](docs/PRD.md), [BUSINESS_RULES.md](docs/BUSINESS_RULES.md), [BACKLOG.md](docs/BACKLOG.md), [ACCEPTANCE_CRITERIA.md](docs/ACCEPTANCE_CRITERIA.md) and [RISKS.md](docs/RISKS.md).
- Documentation only. No implementation, external testing or Flutter checks. Pricing and trial terms remain undecided.

## 2026-12-15 | Product discovery, round 9

- Recorded answers 41–45 in [DECISIONS.md](docs/DECISIONS.md). Updated [ROADMAP.md](docs/ROADMAP.md) and added proposed offline correction and access checks to [TASKS.md](TASKS.md).
- PIN details and the treatment of returns after utang repayments remain open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 8B

- Answers 36.1 A, 37.1 B and 38.1 B resolve the earlier recovery conflict in [DECISIONS.md](docs/DECISIONS.md). Manual backup means owner-initiated cloud backup.
- Added [ROADMAP.md](docs/ROADMAP.md) and proposed recovery checks in [TASKS.md](TASKS.md). The local MVP is internal. Cloud recovery and premium automatic uploads precede public release.
- Backup limits, retention and premium expiry behavior remain open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 8

- Recorded answers 36–40 in [DECISIONS.md](docs/DECISIONS.md). Free manual restore and cloud-only recovery conflict. No recovery policy was selected on the owner's behalf.
- Checked the proposed POS-001 scope in TASKS.md. The offline demo remains separate from production registration and cloud services.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 7

- Recorded answers 31–35 in [DECISIONS.md](docs/DECISIONS.md). Added reporting examples to [TASKS.md](TASKS.md) for later milestones.
- Checked sample arithmetic for credit sales, missing costs and drawer cash. Documentation only. No code changed or Flutter checks run.
- Cash display without an opening count, historical inventory reports and export timing remain open.

## 2026-12-15 | Product discovery, round 6

- Recorded answers 26–30 in [DECISIONS.md](docs/DECISIONS.md) and added offline payment and expense examples to [TASKS.md](TASKS.md).
- The MVP tracks drawer cash and summarizes digital transactions. Cash-in and cash-out services are deferred.
- Reporting when opening cash or product costs are missing remains open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 5

- Recorded answers 21–25 in [DECISIONS.md](docs/DECISIONS.md). Repayments reduce one running customer balance. No due dates or overdue indicators.
- Added offline utang examples to [TASKS.md](TASKS.md). Checked the balance and credit-limit arithmetic. No code changed or Flutter checks run.
- Opening balances, standalone debt entries, overpayments and corrections remain open. POS-001 remains cash only.

## 2026-12-15 | Product discovery, round 4

- Recorded answers 16–20 in [DECISIONS.md](docs/DECISIONS.md). Tingi uses whole pieces and packs with shared stock.
- Updated [TASKS.md](TASKS.md) with inventory acceptance examples. Checked the examples by hand. No code changed or Flutter checks run.
- Costing for unknown costs, rounding and negative stock remains open. POS-001 remains a cash demo without stock changes.

## 2026-12-15 | Product discovery, round 3

- Recorded answers 11–15 in [DECISIONS.md](docs/DECISIONS.md) and updated the proposed cashier script in [TASKS.md](TASKS.md).
- Barcode scanning is required at launch. The minimal demo dashboard and timing of product selection features remain proposals.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 2

- Recorded answers 6–10 in [DECISIONS.md](docs/DECISIONS.md). The product opens on the dashboard. Opening cash and daily reconciliation are optional.
- The owner selected separate personal withdrawals, capital contributions and personal consumption at cost.
- Reviewed the decisions against TASKS.md. The checkout demo scope remains proposed. Pricing and MVP scope remain open.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 1

- Recorded the owner's five answers in [DECISIONS.md](docs/DECISIONS.md). Daily sales and expense tracking ranked first, followed by utang and profit visibility.
- Updated STATUS.md. No changes to the proposed milestones in TASKS.md.
- Daily routines, MVP boundaries, pricing and feature tiers remain open.
- Documentation only. Flutter analysis and tests were skipped because no code changed.

## Session log template

- Task and date
- Decisions and files changed
- Checks run and actual results
- Checks skipped and why
- Owner feedback
- Next action

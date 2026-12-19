# Sari POS — Comprehensive Bug & Issue Report

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Audit Mode:** Read-only source inspection + static analysis + automated test/build execution  
**Total Issues Logged:** 35 (3 P0 Critical · 12 P1 High · 12 P2 Medium · 5 P3 Low · 3 P4 Improvement)

---

## Severity Definitions

- **P0 — CRITICAL:** Application cannot operate or release, serious security exposure, irreversible data loss, or critical financial impact.
- **P1 — HIGH:** Major functionality broken, serious reliability/integrity problems, or significant security/privacy concerns.
- **P2 — MEDIUM:** Partial functionality failure, recoverable errors, or significant UX/operational problems.
- **P3 — LOW:** Minor visual defects, small inconsistencies, or limited impact.
- **P4 — IMPROVEMENT:** Optional optimization, architecture, maintainability, or usability improvements.

---

## P0 — CRITICAL Issues

### AUD-001 — Returns Are Never Subtracted from COGS, Gross Profit, Unknown-Cost Sales, or Product Sales/Analytics
- **Severity:** P0 — CRITICAL
- **Category:** Business Logic / Financial Integrity
- **Verification Method:** Static Code Review (`lib/infrastructure/database/local_sales.dart`, `lib/infrastructure/database/schema.drift`)
- **Affected Feature:** Reports (`POS-016`–`POS-020`), Dashboard Profit KPI, Offline Analytics (`AnalyticsPage`)
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:1877-1907`, `:1984-1996`, `:2094-2138`, `:2225-2259`, `:2288-2353`, `:3800-3816`
- **Device & Android Version:** All Android/iOS devices (platform-independent SQLite query logic)
- **Preconditions:** A tracked product with known cost (e.g., ₱70.00) is sold for ₱100.00.
- **Steps to Reproduce:**
  1. Complete a cash sale of 1 unit at ₱100.00 (unit cost ₱70.00).
  2. Open **History** → tap the sale → **Return Items** → return 1 unit (₱100.00 refund).
  3. Open **Dashboard**, **Reports** (Profit & Loss, Product Sales), and **Analytics**.
- **Expected Behavior:** Net sales = ₱0.00, known COGS = ₱0.00, known gross profit = ₱0.00, Product Sales quantity = 0 / revenue = ₱0.00.
- **Actual Behavior:** `salesTotal` and `cashSales` subtract `returns.total`, but `knownCogs`, `knownGrossProfit`, `unknownCostSales`, `productSales`, `productPerformance`, `categoryBreakdown`, and `hourlyBuckets` never subtract returned lines/costs. Reports show **₱0.00 net sales** with **+₱30.00 gross profit**, and Product Sales still reports 1 unit / ₱100.00.
- **Supporting Evidence:** In `local_sales.dart:1877-1907`, `dailyCostSummary` / `buildReport` aggregates `cost_parts` filtered only by `void_op.id IS NULL`, ignoring `return_lines`. Same omission in `_analyticsPeriodTotals` (`:2094-2138`), daily trend (`:2225-2259`), and product breakdown (`:2288-2353`).
- **Root Cause:** Return-line cost reversal (`return_lines` joined to `sale_lines`/`cost_parts`) was omitted when `returns` and `return_lines` were added in schema v10 (`POS-022`).
- **Recommended Solution:** Compute net returned quantities, returned revenue, and returned known/unknown costs per `sale_line_id` (or store `cost_reversed` on `return_lines` in a schema v12 migration) and deduct them consistently across `dailySummary`, `buildReport`, and `buildAnalytics`.
- **Risk of Proposed Change:** Medium — touches financial reporting SQL across Dashboard, Reports, and Analytics; requires careful handling of partial returns and resalable vs. damaged return cost accounting.
- **Estimated Effort:** 1–2 days
- **Regression Test Recommendation:** Add SQLite tests in `test/database/local_sales_test.dart` asserting full and partial returns (both known-cost and unknown-cost items, resalable and damaged) reconcile `sales == cogs + grossProfit + unknownCostSales` across `dailySummary`, `buildReport`, and `buildAnalytics`.

### AUD-002 — Release Signing Keystore Missing; Release Build Silently Falls Back to Debug Signing
- **Severity:** P0 — CRITICAL
- **Category:** DevOps / Release Configuration / Google Play Compliance
- **Verification Method:** Static Configuration Inspection + Environment Check (`Test-Path android/key.properties` → `False`)
- **Affected Feature:** Android Release Pipeline (`bundleRelease`, `assembleRelease`)
- **File Path & Lines:** `android/app/build.gradle.kts:10-15`, `:35-54`
- **Device & Android Version:** N/A (Build-time)
- **Preconditions:** Clean repo checkout without `android/key.properties`.
- **Steps to Reproduce:**
  1. Check for `android/key.properties` (`False`).
  2. Run `flutter build appbundle --release`.
- **Expected Behavior:** Production release builds require a real release upload keystore and fail fast if `android/key.properties` is absent (or gate debug fallback behind an explicit property).
- **Actual Behavior:** `build.gradle.kts:50-54` silently signs the release AAB/APK with the debug keystore, which Google Play Console rejects.
- **Supporting Evidence:** `Test-Path android/key.properties` returned `False`; `build.gradle.kts:50-54` sets `signingConfig = signingConfigs.getByName("debug")` when `!hasReleaseKeystore`.
- **Root Cause:** Local verification convenience fallback left active on the `release` build type.
- **Recommended Solution:** Generate `android/upload-keystore.jks` and `android/key.properties` securely outside git, enroll in Play App Signing, and fail `bundleRelease` if `key.properties` is missing unless `-PallowDebugReleaseSigning=true` is explicitly passed.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1–2 hours
- **Regression Test Recommendation:** CI check ensuring `bundleRelease` fails when release signing credentials are missing.

### AUD-003 — Unhosted Privacy Policy / Terms / Web Account Deletion URLs, Placeholder Support Email & Inaccurate Camera Disclosure
- **Severity:** P0 — CRITICAL
- **Category:** Google Play Policy / Privacy & Legal Compliance
- **Verification Method:** Static Document & Code Review
- **Affected Feature:** Settings About Legal Dialogs, Login Legal Notice, Google Play Store Listing & Data Safety
- **File Path & Lines:** `docs/PRIVACY_POLICY.md:13`, `:30`, `:40`; `docs/TERMS_OF_SERVICE.md:34`; `lib/features/settings/presentation/settings_page.dart:526-527`; `lib/features/auth/presentation/auth_gate.dart:626-636`
- **Device & Android Version:** All Android devices / Google Play Console
- **Preconditions:** Preparing for Google Play public release.
- **Steps to Reproduce:**
  1. Open `docs/PRIVACY_POLICY.md` line 40 and `docs/TERMS_OF_SERVICE.md` line 34.
  2. Open `settings_page.dart:526-527` and compare with `product_photo_picker_native.dart:32-68`.
- **Expected Behavior:** Live HTTPS URLs for Privacy Policy, Terms of Service, and Web Account Deletion; real monitored support email; accurate disclosure that Camera/Gallery is used both for barcode scanning and local product photos; accurate navigation path (`Settings → User Profile → Delete Account`).
- **Actual Behavior:** Contains literal placeholder text `support@saripos.ph *(replace with your real support email before publishing)*`; no hosted HTTPS URLs exist; Privacy Policy and in-app dialog falsely state the camera is strictly for barcode scanning and never saves images; navigation path says `Settings → Delete Account` instead of `Settings → User Profile → Delete Account`; `auth_gate.dart` renders plain non-clickable text.
- **Supporting Evidence:** Direct reads of `docs/PRIVACY_POLICY.md`, `docs/TERMS_OF_SERVICE.md`, `settings_page.dart:526-527`, `product_photo_picker_native.dart:32-68`.
- **Root Cause:** Legal docs were drafted before the product-photo feature (`2026-12-17`) and before hosting was provisioned.
- **Recommended Solution:** Update legal copy (real email, accurate camera/photo disclosure, accurate deletion path), publish Privacy Policy, Terms, and a web account-deletion page over HTTPS, and link them in Play Console and `auth_gate.dart` / `settings_page.dart`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** Widget test asserting in-app legal text contains no placeholder markers (`replace with`) and accurately discloses product photos.

---

## P1 — HIGH Issues

### AUD-004 — `android:allowBackup` Defaults to `true`, Exposing Unencrypted SQLite Database and Auth/PIN Data
- **Severity:** P1 — HIGH
- **Category:** Security (OWASP MASVS-STORAGE)
- **Verification Method:** Static Manifest & Merged Manifest Inspection
- **Affected Feature:** Local Data Storage, Owner Lock, Auth Session
- **File Path & Lines:** `android/app/src/main/AndroidManifest.xml:6-9`
- **Device & Android Version:** Android 7–16 (API 24–36)
- **Preconditions:** App installed on Android device with Google Auto Backup or ADB debugging enabled.
- **Steps to Reproduce:** Inspect `<application>` tag in `AndroidManifest.xml:6-9`.
- **Expected Behavior:** `android:allowBackup="false"` (and `android:fullBackupContent="false"` / `android:dataExtractionRules` on API 31+) to prevent unauthorized extraction of `sari_pos.sqlite`, Owner Lock PIN hashes, and Supabase session tokens.
- **Actual Behavior:** `android:allowBackup` is omitted, defaulting to `true`.
- **Supporting Evidence:** `AndroidManifest.xml:6-9` only sets `android:label`, `android:name`, and `android:icon`.
- **Root Cause:** Default Flutter template manifest did not disable Android Auto Backup.
- **Recommended Solution:** Set `android:allowBackup="false"` and add `android:dataExtractionRules` excluding app databases and preferences.
- **Risk of Proposed Change:** Low (cloud backup is already handled explicitly via Supabase).
- **Estimated Effort:** 1 hour
- **Regression Test Recommendation:** Static manifest check in CI verifying `android:allowBackup="false"`.

### AUD-005 — Owner Lock PIN Uses Single Unslowed SHA-256 with Zero Brute-Force Rate Limiting
- **Severity:** P1 — HIGH
- **Category:** Security (OWASP MASVS-AUTH / MASVS-CRYPTO)
- **Verification Method:** Static Code Review
- **Affected Feature:** Owner App Lock (`POS-021`)
- **File Path & Lines:** `lib/features/security/domain/owner_lock.dart:11-12`; `lib/features/security/presentation/owner_lock_page.dart:48-60`
- **Device & Android Version:** All Android devices
- **Preconditions:** Owner Lock enabled with a 4–6 digit numeric PIN.
- **Steps to Reproduce:**
  1. Inspect `hashPin()` in `owner_lock.dart:11-12`.
  2. Enter wrong PINs repeatedly in `OwnerLockOverlay._tryPin()` (`owner_lock_page.dart:48-60`).
- **Expected Behavior:** PIN derived with a slow KDF (e.g., PBKDF2-HMAC-SHA256 with ≥100,000 iterations or Argon2id) and stored securely; progressive cooldown/lockout after repeated failed attempts (e.g., 5 failures → 30s lockout, persisted across restarts).
- **Actual Behavior:** Single SHA-256 hash over a ~1.11M keyspace (crackable in milliseconds if SQLite is extracted) and unlimited rapid UI guesses with no delay or lockout.
- **Supporting Evidence:** `owner_lock.dart:11-12`: `sha256.convert(utf8.encode('$salt:${pin.trim()}'))`; `owner_lock_page.dart:48-60` has no failure counter or backoff.
- **Root Cause:** Minimal offline PIN implementation in Increment 6 (`POS-021`).
- **Recommended Solution:** Migrate to PBKDF2-HMAC-SHA256 (with versioned hash prefix for backward-compatible migration on next unlock) and persist failed attempt count + lockout timestamp in `app_settings`.
- **Risk of Proposed Change:** Low–Medium (must preserve existing PIN unlock via transparent re-hash on login).
- **Estimated Effort:** 0.5–1 day
- **Regression Test Recommendation:** Unit tests for PBKDF2 verification + legacy migration, and widget tests asserting lockout after 5 failed PIN entries.

### AUD-006 — Sign-Out and Account Deletion Fail to Wipe Local Store Tables and Miss `rec_ack_seq` / `rec_generation`
- **Severity:** P1 — HIGH
- **Category:** Security / Privacy / Data Integrity
- **Verification Method:** Static Code Review
- **Affected Feature:** Log Out (`UserProfilePage`), Delete Account (`UserProfilePage`, `LocalSales`)
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:3326-3366`, `:3619`, `:3729-3730`
- **Device & Android Version:** All Android devices
- **Preconditions:** Owner A logs in, records sales/customers/products, then logs out or deletes account; Owner B logs in on the same device (with no existing cloud backup).
- **Steps to Reproduce:**
  1. Trace `signOutAccount()` and `deleteAccount()` → `_clearLocalAccountSettings()` (`local_sales.dart:3336-3366`).
  2. Observe which tables and keys are deleted.
- **Expected Behavior:** Signing out or deleting an account clears all local store business tables (all 22 tables), deletes local `product_photos/`, and removes all recovery/account keys (`rec_ack_seq`, `rec_generation`, etc.) so no prior store data leaks to the next user.
- **Actual Behavior:** `_clearLocalAccountSettings()` only deletes `app_settings` keys (and deletes 5 non-existent dead keys `rec_last_backup_seq`, `rec_last_daily_key`, `rec_last_attempt_at`, `rec_last_failure_at`, `rec_last_failure_reason` while missing `rec_ack_seq` and `rec_generation`). All 22 local business tables (`products`, `customers`, `sales`, `operations`, etc.) remain intact on disk.
- **Supporting Evidence:** `local_sales.dart:3336-3366` vs. `local_sales.dart:3619, 3729-3730`.
- **Root Cause:** Account cleanup only targeted `app_settings` and used stale key names.
- **Recommended Solution:** Inside a single transaction on `signOutAccount` / `deleteAccount`, clear all 22 business tables in reverse FK order, delete all `rec_*` / `acct_*` / `owner_lock_*` `app_settings` keys, and purge `<appDocs>/product_photos/`.
- **Risk of Proposed Change:** Medium — must warn users with pending unbacked-up changes before sign-out (warning dialog already exists in `user_profile_page.dart:229`).
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** SQLite test in `local_sales_test.dart` verifying 0 rows remain in `products`, `sales`, `customers`, `operations`, and `rec_ack_seq`/`rec_generation` after `signOutAccount()` and `deleteAccount()`.

### AUD-007 — Resalable Return of an Untracked Product Corrupts `stock_moves`
- **Severity:** P1 — HIGH
- **Category:** Data Integrity / Inventory
- **Verification Method:** Static Code Review
- **Affected Feature:** Sale Returns (`POS-022`)
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:2725-2743`
- **Device & Android Version:** All Android devices
- **Preconditions:** An untracked product (`products.tracked == 0`) is sold and then returned with `resalable: true`.
- **Steps to Reproduce:**
  1. Create an untracked product and sell 2 units.
  2. Open **History** → select sale → **Return Items** → keep "Resalable" checked → confirm.
- **Expected Behavior:** Untracked products never generate `stock_moves` rows.
- **Actual Behavior:** `returnSale()` checks `if (req.resalable && productId != null)` without verifying `products.tracked == 1`, inserting a positive `stock_moves` ledger entry for an untracked product.
- **Supporting Evidence:** `local_sales.dart:2725-2743`.
- **Root Cause:** Missing `tracked == 1` check on the product row before inserting `stock_moves`.
- **Recommended Solution:** Query `products.tracked` for `productId` and only insert `stock_moves` when `tracked == 1 && req.resalable`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1 hour
- **Regression Test Recommendation:** SQLite test in `local_sales_test.dart` returning a resalable untracked product and asserting `stock_moves` count remains 0.

### AUD-008 — `autoSyncIfEligible` Uploads Full Database Snapshot Twice on Every Idle Dashboard Refresh/Resume
- **Severity:** P1 — HIGH
- **Category:** Performance / Network / Bandwidth Cost
- **Verification Method:** Static Code Review
- **Affected Feature:** Automatic Cloud Backup (`POS-027`), Dashboard
- **File Path & Lines:** `lib/features/dashboard/dashboard.dart:274`; `lib/infrastructure/database/local_sales.dart:3659`; `lib/infrastructure/supabase/supabase_cloud_gateway.dart:318-385`
- **Device & Android Version:** All Android devices on Trial/Premium plans
- **Preconditions:** Signed-in Trial or Premium user, online, 0 pending local changes, >30 seconds since last sync.
- **Steps to Reproduce:**
  1. Resume the app or navigate back to Dashboard after 30 seconds without making any sale or edit.
  2. Trace `Dashboard._triggerAutoSyncIfOnline()` → `ws.autoSyncIfEligible(..., recordDailyPoint: true)`.
- **Expected Behavior:** Auto-sync skips upload when `hasPendingChanges == false` (unless today's daily recovery point has not yet been created); when uploading, never upload duplicate identical payloads twice if avoidable.
- **Actual Behavior:** Because `recordDailyPoint: true` is passed unconditionally, `if (!rec.hasPendingChanges && !recordDailyPoint) return null;` never short-circuits. `uploadPremiumBackup()` then uploads the entire serialized SQLite JSON **twice** (`storagePath` + `dailyPath`) on every idle refresh/resume >30s apart, draining mobile data, battery, and Supabase Storage bandwidth.
- **Supporting Evidence:** `dashboard.dart:274`, `local_sales.dart:3659`, `supabase_cloud_gateway.dart:318-385`.
- **Root Cause:** `recordDailyPoint` was hardcoded `true` instead of checking whether today's PHT daily point was already uploaded.
- **Recommended Solution:** Track the last uploaded PHT `dayKey` in `app_settings`; pass `recordDailyPoint: lastDailyKey != todayPhtKey` and skip upload completely when `!hasPendingChanges && lastDailyKey == todayPhtKey`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–4 hours
- **Regression Test Recommendation:** Unit/SQLite test verifying a second `autoSyncIfEligible` call with 0 pending changes on the same PHT day performs 0 cloud uploads.

### AUD-009 — Four Implemented POS-032 / POS-033 / POS-035 Features Have Zero UI Entry Points
- **Severity:** P1 — HIGH
- **Category:** Feature Completeness / Functionality
- **Verification Method:** Static Code Review (cross-referencing `StoreWorkspace` methods against all `presentation/` files)
- **Affected Feature:** Expense Corrections (`POS-035`), Digital Overpayment Refund Settlement (`POS-033`), Customer Delete/Archive/Restore (`POS-032`), Archived Product Restore (`POS-032`)
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:279` (`restoreProduct`), `:845-890` (`deleteCustomer`/`archiveCustomer`/`restoreCustomer`), `:1261-1335` (`listDigitalRefunds`/`settleDigitalRefund`), `:1340-1378` (`correctExpense`)
- **Device & Android Version:** All Android devices
- **Preconditions:** User attempts to restore an archived product, archive/delete a customer, settle a GCash/Maya overpayment refund, or correct a mistaken expense via UI.
- **Steps to Reproduce:** Search all presentation files for callers of those 7 `StoreWorkspace` methods → 0 matches.
- **Expected Behavior:** Users can view/restore archived products, delete/archive/restore customers, view/settle digital overpayment refunds, and correct expenses with a mandatory reason.
- **Actual Behavior:** Backend logic exists and passes SQLite unit tests, but no screen, menu, or button exposes these actions. Once a product is archived via `ProductUnitsPage`, it disappears permanently from the UI with no way to restore it.
- **Supporting Evidence:** Grep across `lib/` confirms 0 presentation callers for all 7 methods.
- **Root Cause:** Phase 3 backend extensions were wired into `LocalSales` and tested at the DB layer, but UI wiring was only completed for `CostCorrectionPage` and product delete/archive.
- **Recommended Solution:** Add: (1) Archived filter + Restore action in `ProductsPage`, (2) Delete/Archive/Restore actions in `CustomerDetailPage`/`CustomersPage`, (3) Pending digital refund badge + Settle button in `CustomerDetailPage`, and (4) Correct Expense action on `ExpensesPage` items.
- **Risk of Proposed Change:** Low–Medium
- **Estimated Effort:** 2–3 days
- **Regression Test Recommendation:** Widget tests exercising each of the 4 UI workflows end-to-end.

### AUD-010 — Missing `cost_revisions(part_id)` Index, Repeated Full Ledger Scans & 4–5× In-Memory Backup Amplification
- **Severity:** P1 — HIGH
- **Category:** Performance / Database Scalability
- **Verification Method:** Static Code & Schema Review
- **Affected Feature:** Dashboard, Catalog, Reports, Analytics, History, Cloud Backup
- **File Path & Lines:** `lib/infrastructure/database/schema.drift:219-229`; `lib/infrastructure/database/local_sales.dart:91-148`, `:1881-1897`, `:2098-2106`, `:2766-2920`, `:3582-3616`, `:3809`; `lib/infrastructure/supabase/supabase_cloud_gateway.dart:590-595`
- **Device & Android Version:** Low-end / mid-range Android devices with months of store history
- **Preconditions:** Store accumulates thousands of sales, stock moves, and cost revisions.
- **Steps to Reproduce:** Inspect query plans and memory allocations in `schema.drift` and `local_sales.dart`.
- **Expected Behavior:** Indexed lookups on `cost_revisions(part_id)`, paginated `listFinancialHistory`, single-pass dashboard valuation, and streaming/bounded backup serialization without redundant decode/re-hash on the main isolate.
- **Actual Behavior:**
  1. `cost_revisions` lacks an index on `part_id`, causing O(N×M) full scans in correlated subqueries across Reports, Analytics, and `dailyCostSummary`.
  2. `Dashboard._refresh()` calls `listProducts()` twice (via `_loadAccount()` and `dailySummary()`), scanning all `stock_moves` and `purchase_lines` twice on every refresh.
  3. `listFinancialHistory()` executes an unbounded 14-table `LEFT JOIN` over all operations with Dart-side deduplication.
  4. `_exportSnapshot()` + `_verifySnapshot()` serialize, hash, re-encode, decode, and re-hash the entire 22-table DB on the main UI isolate (4–5× peak RAM, risking jank/OOM and hitting the 10 MB Storage cap).
- **Supporting Evidence:** Code citations above.
- **Root Cause:** MVP queries prioritized rapid iteration over indexed/paginated access and isolate offloading.
- **Recommended Solution:** Add schema v12 index `CREATE INDEX cost_revisions_part ON cost_revisions(part_id)` (plus secondary indexes from `AUD-020`), paginate `listFinancialHistory(limit, offset)`, cache/deduplicate dashboard product fetch, and offload snapshot JSON encoding/hashing to `Isolate.run` without redundant re-parsing.
- **Risk of Proposed Change:** Low–Medium
- **Estimated Effort:** 1–2 days
- **Regression Test Recommendation:** Benchmark test with 1,000 products and 10,000 sales measuring Dashboard, Reports, History, and Backup latency (<500ms target).

### AUD-011 — Unvalidated JSON Column Names Interpolated into SQL `INSERT` in `restoreFromPayload()`
- **Severity:** P1 — HIGH
- **Category:** Security (OWASP MASVS-STORAGE / SQL Injection)
- **Verification Method:** Static Code Review
- **Affected Feature:** Cloud Backup Restore (`POS-026`)
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:3714-3720`; `lib/features/cloud/domain/backup_and_account.dart:81-95`
- **Device & Android Version:** All Android devices
- **Preconditions:** A tampered or maliciously crafted snapshot payload is passed to `restoreFromPayload()`.
- **Steps to Reproduce:** Inspect `local_sales.dart:3714-3720`: `final cols = row.keys.toList(); ... 'INSERT INTO $table (${cols.join(',')}) VALUES ($placeholders)'`.
- **Expected Behavior:** Every column name is validated against a strict allowlist (e.g., `PRAGMA table_info($table)` or hardcoded per-table column sets) and quoted before SQL execution.
- **Actual Behavior:** Arbitrary keys from JSON objects are concatenated directly into the SQL `INSERT` statement. Because `manifestHash` is an unkeyed SHA-256, an attacker who can modify a snapshot payload can recompute `manifestHash` and inject SQL.
- **Supporting Evidence:** `local_sales.dart:3714-3720`.
- **Root Cause:** Trusted-snapshot assumption during dynamic table restore.
- **Recommended Solution:** Validate every `col` against `PRAGMA table_info` (or a static `Map<String, Set<String>>` schema allowlist) and reject unknown/malformed column identifiers before executing `customInsert`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2 hours
- **Regression Test Recommendation:** Unit/SQLite test passing a crafted snapshot with a malicious column key (e.g., `id) VALUES (1); DROP TABLE stores; --`) and asserting `BackupConflict.invalidSnapshot` is thrown.

### AUD-012 — Missing Android 15 Edge-to-Edge `SystemUiOverlayStyle` and Dark-Mode WCAG AA Contrast Failures
- **Severity:** P1 — HIGH
- **Category:** UI/UX / Accessibility / Android 15 Compatibility
- **Verification Method:** Static Code Review + Contrast Calculation
- **Affected Feature:** All `DemoPage` screens, `InventoryPage`, `Dashboard` Drawer
- **File Path & Lines:** `lib/app/design.dart:655-761`; `lib/features/catalog/presentation/inventory_page.dart:349-353`; `lib/features/dashboard/dashboard.dart:520,530`; `lib/features/catalog/application/native_barcode_scanner.dart:62`
- **Device & Android Version:** Android 15 (API 35) & Android 16 (API 36) edge-to-edge devices
- **Preconditions:** User switches in-app Dark/Light theme opposite to system theme, or uses Dark Mode on `InventoryPage` / Dashboard drawer.
- **Steps to Reproduce:**
  1. On Android 15, set OS to Dark Mode and in-app Sari POS theme to Light Mode (or vice versa). Observe status bar icons.
  2. Switch to Dark Mode and open `InventoryPage` (select a filter chip) or Dashboard drawer (with low-stock attention badge).
- **Expected Behavior:** `AnnotatedRegion<SystemUiOverlayStyle>` sets light/dark status-bar & nav-bar icons matching the active app theme; all badge/chip foreground text meets WCAG AA ≥4.5:1 contrast.
- **Actual Behavior:** Zero `SystemUiOverlayStyle` configuration exists in `lib/`, leaving status bar icons mismatched on Android 15 edge-to-edge. In Dark Mode, hardcoded `Colors.white` on `c.primary` (`#10b981`) gives **2.54:1** contrast and on `c.danger` (`#f87171`) gives **2.75:1** contrast.
- **Supporting Evidence:** Code lines cited above; `design.dart` defines `onPrimary: #022c22` but `inventory_page.dart` and `dashboard.dart` bypass it with `Colors.white`.
- **Root Cause:** Custom `DemoPage` header bypassed `Scaffold.appBar`'s automatic overlay styling, and hardcoded `Colors.white` was missed during dark-mode polish.
- **Recommended Solution:** Wrap `DemoPage` (and `LoginPage`/`OnboardingPage`) in `AnnotatedRegion<SystemUiOverlayStyle>` derived from `Theme.of(context).brightness`; replace `Colors.white` with `c.onPrimary` / dark-safe badge foregrounds (`#022c22` or darker danger fill `#b91c1c`).
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 hours
- **Regression Test Recommendation:** Widget test asserting `AnnotatedRegion<SystemUiOverlayStyle>` brightness matches Light/Dark mode and contrast checks on Dark Mode chips/badges.

### AUD-013 — Unguarded Async `initState` Loads, Zero Process-Death Restoration & Missing `PopScope` on Forms
- **Severity:** P1 — HIGH
- **Category:** Android Lifecycle & Stability / UX Data Loss
- **Verification Method:** Static Code Review
- **Affected Feature:** `AuthGate`, `Dashboard`, `SettingsPage`, `CloudBackupPage`, `SubscriptionPlanPage`, `UserProfilePage`, `OwnerLockPage`, and all non-checkout forms (`ReceiveStockPage`, `AddProductPage`, `EditProductPage`, `AddCustomerPage`, `StockAdjustmentPage`, `CashDrawerPage`, `ExpensesPage`)
- **File Path & Lines:** `lib/main.dart:95`; `lib/features/auth/presentation/auth_gate.dart:51-66`; `lib/features/dashboard/dashboard.dart:78-80`; `lib/features/settings/presentation/settings_page.dart:48-64`; `lib/features/cloud/presentation/cloud_backup_page.dart:37-51`; `lib/features/cloud/presentation/subscription_plan_page.dart:44-56`; `lib/features/settings/presentation/user_profile_page.dart:35`; `lib/features/security/presentation/owner_lock_page.dart:33-40,179-191`; `lib/features/catalog/presentation/receive_stock_page.dart`
- **Device & Android Version:** All Android devices (especially low-RAM Android devices with aggressive background process kill)
- **Preconditions:** Transient DB/plugin error during screen load, OS process death while switching apps (e.g., to GCash/Camera), or accidental back gesture on a partially filled form.
- **Steps to Reproduce:**
  1. Enter multiple supplier purchase lines on `ReceiveStockPage` and press Android Back → draft silently disappears.
  2. Trigger an exception in any unguarded `initState` `_load()` → `_loading` stays `true` indefinitely with no error state or Retry button.
- **Expected Behavior:** Every `initState` async load catches errors and shows an inline error state with Retry; dirty forms prompt before discarding via `PopScope`; `MaterialApp(restorationScopeId: 'sari_pos')` + draft restoration protect active checkout/receipts across process death.
- **Actual Behavior:** 7 screens have unguarded `initState` async loads; 0 screens implement `RestorationMixin`/`restorationScopeId`; only checkout uses `PopScope`.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Defensive lifecycle hardening was applied to checkout (`PopScope`) but not extended to other screens.
- **Recommended Solution:** Wrap all `initState` `_load()` methods in `try/catch` with error+retry UI, add `PopScope` discard guards on dirty forms (starting with `ReceiveStockPage`, `AddProductPage`, `EditProductPage`), and enable `restorationScopeId` + persisted checkout draft.
- **Risk of Proposed Change:** Low–Medium
- **Estimated Effort:** 1–2 days
- **Regression Test Recommendation:** Widget tests for back-button discard confirmation on `ReceiveStockPage` and error+retry rendering when `StoreWorkspace` throws on load.

### AUD-014 — Missing Android Adaptive Icon and Android 12+ SplashScreen Configuration
- **Severity:** P1 — HIGH
- **Category:** Google Play Store Readiness / Android Platform Compatibility
- **Verification Method:** Static Resource Inspection (`android/app/src/main/res/`)
- **Affected Feature:** App Launcher Icon & Cold Start Splash Screen
- **File Path & Lines:** `android/app/src/main/res/mipmap-*/ic_launcher.png`; `android/app/src/main/res/drawable/launch_background.xml:4`; `android/app/src/main/res/drawable-v21/launch_background.xml:4`; `android/app/src/main/res/values/styles.xml:4-8`
- **Device & Android Version:** Android 8+ (API 26+) Adaptive Icons; Android 12+ (API 31+) SplashScreen API
- **Preconditions:** Installing app on Android 12–16 devices.
- **Steps to Reproduce:** Inspect `android/app/src/main/res/`. Notice absence of `mipmap-anydpi-v26/ic_launcher.xml` and `values-v31/styles.xml`.
- **Expected Behavior:** Adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml` with foreground/background/monochrome layers) and Android 12+ SplashScreen theme (`values-v31/styles.xml` + `values-night-v31/styles.xml`) with branded background and centered icon.
- **Actual Behavior:** Only legacy raster PNGs exist; Android 12+ auto-crops the PNG into a circle on a plain white/dark blank launch screen.
- **Supporting Evidence:** File listing of `android/app/src/main/res/` and read of `styles.xml`.
- **Root Cause:** Branded PNG icons were generated without adaptive XML layers or `flutter_native_splash` / Android 12+ splash styles.
- **Recommended Solution:** Generate adaptive icon XML + foreground/background/monochrome drawables and add `values-v31/styles.xml` / `values-night-v31/styles.xml` splash themes.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 hours
- **Regression Test Recommendation:** Visual verification on Android 12–16 launchers (circle, squircle, themed icons) and cold-start recording.

### AUD-015 — Critical Automated Test Coverage Gaps (`history_page.dart` 0%, `supabase_cloud_gateway.dart` 0%, Missing v2–v10 Migrations & Accessibility Tests)
- **Severity:** P1 — HIGH
- **Category:** Automated Testing / Quality Assurance
- **Verification Method:** Runtime Execution (`flutter test --coverage`) + LCOV Parsing + Test Suite Audit
- **Affected Feature:** History & Sale Corrections UI, Live Supabase Gateway, Schema Migrations, Accessibility, Native Plugins
- **File Path & Lines:** `lib/features/history/presentation/history_page.dart` (0/336 lines, 0.0%); `lib/infrastructure/supabase/supabase_cloud_gateway.dart` (0/299 lines, 0.0%); `test/database/local_sales_test.dart:307`
- **Device & Android Version:** All platforms
- **Preconditions:** Running `flutter test --coverage`.
- **Steps to Reproduce:** Run `flutter test --coverage` and parse `coverage/lcov.info`.
- **Expected Behavior:** Critical financial UI (`HistoryPage`, `SaleCorrectionPage`, `CostCorrectionPage`), cloud adapter HTTP error paths, all incremental DB migrations (`v1..v10 → v11`), and accessibility semantics/tap targets are covered by automated tests.
- **Actual Behavior:** Overall LCOV coverage is 51.47% (77.79% excluding `database.g.dart`), with **0%** on `history_page.dart` (336 lines), **0%** on `supabase_cloud_gateway.dart` (299 lines), **0** `integration_test/` suites, **0** accessibility tests (`androidTapTargetGuideline` / `textContrastGuideline`), and migration tests only covering `v1 → v11`.
- **Supporting Evidence:** Exact LCOV output in `TEST_COVERAGE_REPORT.md` and `TEST_EXECUTION_LOG.md`.
- **Root Cause:** Test effort focused heavily on `local_sales_test.dart` (91.4% of `local_sales.dart`) and core checkout/catalog widget flows in `widget_test.dart`.
- **Recommended Solution:** Add widget tests for `HistoryPage` / `SaleCorrectionPage` / `CostCorrectionPage`, mock-HTTP tests for `SupabaseCloudGateway` (400/401/403/404/409/413/429/500/timeout), migration tests from `v2`–`v10`, and `ensureSemantics()` / tap-target tests.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 days
- **Regression Test Recommendation:** Enforce minimum coverage thresholds in CI for domain, DB, and presentation layers.

---

## P2 — MEDIUM Issues

### AUD-016 — Owner Lock Never Re-Locks on Background/Resume and Allows PIN Change/Disable Without Current PIN
- **Severity:** P2 — MEDIUM
- **Category:** Security (OWASP MASVS-AUTH)
- **Verification Method:** Static Code Review
- **Affected Feature:** Owner App Lock (`POS-021`)
- **File Path & Lines:** `lib/features/dashboard/dashboard.dart:88-93`; `lib/features/security/presentation/owner_lock_page.dart:199-236`
- **Device & Android Version:** All Android devices
- **Preconditions:** Owner Lock enabled and unlocked once after cold start.
- **Steps to Reproduce:** Background the app and return, or open Settings → Owner Lock → Disable/Change PIN.
- **Expected Behavior:** Re-locks when returning from background (optionally after a short grace period) and requires current PIN or biometric verification before disabling or changing the PIN.
- **Actual Behavior:** Remains permanently unlocked after backgrounding until process kill or manual "Lock Now"; anyone with the unlocked phone can disable/replace the PIN without knowing the old PIN.
- **Supporting Evidence:** `dashboard.dart:88-93` never updates `_locked`; `owner_lock_page.dart:199-236` saves/disables immediately.
- **Root Cause:** Lifecycle re-lock and re-authentication checks were omitted.
- **Recommended Solution:** Re-lock on `AppLifecycleState.resumed` (after configurable timeout, e.g., 30s or immediate) and require current PIN/biometric before changing/disabling lock.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** Widget test simulating lifecycle pause/resume and verifying PIN challenge on disable/change.

### AUD-017 — `delete-account` Edge Function Has Unchecked Errors, Permissive CORS `*`, and Orphaned Storage Objects
- **Severity:** P2 — MEDIUM
- **Category:** Backend / Security / Data Retention
- **Verification Method:** Static Code Review
- **Affected Feature:** Account Deletion (`delete-account` Edge Function)
- **File Path & Lines:** `supabase/functions/delete-account/index.ts:5`, `:53-81`
- **Device & Android Version:** Supabase Edge Function (server-side)
- **Preconditions:** Authenticated user triggers Delete Account.
- **Steps to Reproduce:** Inspect `supabase/functions/delete-account/index.ts:5, 53-81`.
- **Expected Behavior:** Restrictive CORS (or omitted for mobile-only), checked errors on every DB/Storage step, full enumeration of `sari-pos-backups/${userId}/` via `storage.list()` to remove orphaned uploads, and safe ordering so `auth.admin.deleteUser` failures don't leave broken state.
- **Actual Behavior:** `Access-Control-Allow-Origin: *`; errors from `store_backups` query, `storage.remove`, and `stores.delete` are silently ignored; interrupted-upload objects not in `store_backups` remain forever in Storage.
- **Supporting Evidence:** `supabase/functions/delete-account/index.ts:5, 53-81`.
- **Root Cause:** Minimal Edge Function implementation without error propagation or bucket prefix listing.
- **Recommended Solution:** Enumerate all objects under `${userId}/` recursively via `storage.list()`, check and log/return errors on every step, and restrict CORS origins.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** Deno test against mocked Supabase admin client covering partial failure and orphaned files.

### AUD-018 — `SupabaseCloudGateway` Lacks HTTP Timeouts/Retries and Misclassifies 413/429/5xx/`FunctionException`
- **Severity:** P2 — MEDIUM
- **Category:** API & Network Resilience
- **Verification Method:** Static Code Review
- **Affected Feature:** Online Auth, Cloud Backup/Restore, Plan Sync, Account Deletion
- **File Path & Lines:** `lib/infrastructure/supabase/supabase_cloud_gateway.dart:21-52`, `:145-155`, `:223-231`
- **Device & Android Version:** All Android devices (especially on slow/flaky PH mobile data)
- **Preconditions:** Slow/hanging network, >10 MB snapshot (`413`), rate limit (`429`), or expired session on `deleteAccountOnline`.
- **Steps to Reproduce:** Inspect `_rethrowCloudError` (`:21-52`) and `deleteAccountOnline` (`:223-231`).
- **Expected Behavior:** Explicit `.timeout(...)` on all network calls (e.g., 15–30s), accurate error mapping for `FunctionException`, `413 Payload Too Large`, `429 Too Many Requests`, and `5xx`, plus proactive session refresh when `session.isExpired`.
- **Actual Behavior:** No timeouts (UI can hang indefinitely); `FunctionException` and `413` collapse into `offlineUnavailable`; `429`/5xx Auth errors show `"Invalid email or password"`.
- **Supporting Evidence:** `supabase_cloud_gateway.dart:21-52, 223-231`.
- **Root Cause:** Coarse catch-all exception mapping without timeout wrappers.
- **Recommended Solution:** Add `.timeout(const Duration(seconds: 20))` (30s for uploads), handle `FunctionException` and status codes 413/429/5xx explicitly, and refresh expired sessions before `deleteAccountOnline`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5–1 day
- **Regression Test Recommendation:** Mocked gateway unit tests covering 400, 401, 403, 404, 409, 413, 429, 500, 503, and timeout.

### AUD-019 — Concurrent `autoSyncIfEligible` and Manual `backupNow` Race Without Mutex
- **Severity:** P2 — MEDIUM
- **Category:** Concurrency / Data Integrity
- **Verification Method:** Static Code Review
- **Affected Feature:** Cloud Backup & Auto-Sync
- **File Path & Lines:** `lib/features/dashboard/dashboard.dart:262`; `lib/infrastructure/database/local_sales.dart:3625-3690`
- **Device & Android Version:** All Android devices
- **Preconditions:** Dashboard auto-sync starts in background while user taps **Back Up Now** in `CloudBackupPage`.
- **Steps to Reproduce:** Inspect `LocalSales.backupNow()` and `LocalSales.autoSyncIfEligible()` — neither acquires a shared lock.
- **Expected Behavior:** A single in-process async mutex serializes all cloud backup/restore/sync operations so `rec_ack_seq` can never regress and duplicate uploads cannot race.
- **Actual Behavior:** `_autoSyncInFlight` only guards Dashboard calls; manual backup can run concurrently and race on `store_backups` and `_ackBackup`.
- **Supporting Evidence:** `dashboard.dart:262` vs. `local_sales.dart:3625-3690`.
- **Root Cause:** In-flight guard placed in UI (`Dashboard`) instead of `LocalSales`.
- **Recommended Solution:** Add a single `Future? _syncLock` mutex inside `LocalSales` shared by `backupNow`, `autoSyncIfEligible`, `restoreFromCloud`, and `syncPlanWithCloud`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2 hours
- **Regression Test Recommendation:** Concurrent `Future.wait([ws.backupNow(...), ws.autoSyncIfEligible(...)])` test verifying serialized execution and monotonic `rec_ack_seq`.

### AUD-020 — SQLite WAL Mode & `busy_timeout` Not Configured; Secondary Indexes Missing
- **Severity:** P2 — MEDIUM
- **Category:** Database Integrity & Performance
- **Verification Method:** Static Code & Schema Review
- **Affected Feature:** Local SQLite Engine (`AppDatabase`)
- **File Path & Lines:** `lib/infrastructure/database/database.dart:634-638`; `lib/infrastructure/database/open_native.dart:16`; `lib/infrastructure/database/schema.drift:193-201`
- **Device & Android Version:** All Android devices
- **Preconditions:** Concurrent reads (Dashboard/Reports) and writes (Checkout/Auto-Sync) on `NativeDatabase.createInBackground`.
- **Steps to Reproduce:** Inspect `beforeOpen` in `database.dart:634-638` and indexes in `schema.drift`.
- **Expected Behavior:** `PRAGMA journal_mode = WAL;` and `PRAGMA busy_timeout = 5000;` enabled on native open; indexes on `return_lines(sale_line_id)`, `return_lines(return_id)`, `returns(sale_id)`, `stock_moves(operation_id)`, `debt_entries(operation_id)`, `price_changes(operation_id)`, `operations(kind, seq)`.
- **Actual Behavior:** Default rollback journal mode and default 0ms busy timeout; missing secondary indexes on hot join/filter columns.
- **Supporting Evidence:** `database.dart:634-638` only executes `PRAGMA foreign_keys = ON`.
- **Root Cause:** Only FK pragma was configured during initial Drift setup.
- **Recommended Solution:** Enable WAL and `busy_timeout = 5000` in `open_native.dart` `setup` callback and add missing indexes in schema v12.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 hours
- **Regression Test Recommendation:** SQLite test asserting `PRAGMA journal_mode` returns `wal` on file-backed DB and `EXPLAIN QUERY PLAN` uses indexes.

### AUD-021 — Unencrypted Local SQLite with Customer PII; Orphaned `product_photos/` & Broken Cross-Device Paths
- **Severity:** P2 — MEDIUM
- **Category:** Security / Storage Hygiene / Cross-Device Restore
- **Verification Method:** Static Code Review
- **Affected Feature:** Product Photos, Local Database, Cloud Restore
- **File Path & Lines:** `lib/infrastructure/database/open_native.dart:17`; `lib/features/catalog/application/product_photo_picker_native.dart:21-68`; `lib/infrastructure/database/local_sales.dart:234-260`
- **Device & Android Version:** All Android devices
- **Preconditions:** Adding/replacing/deleting product photos, or restoring backup on a replacement phone.
- **Steps to Reproduce:** Add a product photo, replace it 5 times, delete the product, and inspect `<appDocs>/product_photos/`.
- **Expected Behavior:** Replaced/deleted product photos are removed from disk; `products.image_key` stores a relative filename (or cloud reference) rather than a device-specific absolute path; document local DB encryption posture (SQLCipher consideration).
- **Actual Behavior:** Zero file cleanup exists (storage grows unboundedly); absolute `file:<appDocs>/product_photos/<uuid>.png` paths break on replacement devices (gracefully falling back to icon, but never syncing photos); SQLite is stored unencrypted on disk.
- **Supporting Evidence:** `product_photo_picker_native.dart:21-68`; zero `File(...).delete` calls across `lib/`.
- **Root Cause:** Photo feature was added rapidly without lifecycle cleanup or relative-path normalization.
- **Recommended Solution:** Store relative keys (`product_photos/<uuid>.png`), delete old photo files on replace/delete/logout/restore, and evaluate SQLCipher (`sqlcipher_flutter_libs`) for future hardening.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** Unit/FS test verifying old photo file is deleted on photo replacement and product deletion.

### AUD-022 — Custom Categories/Colors Lost on Cloud Restore & Cloud Daily `dayKey` Uses UTC Instead of PHT
- **Severity:** P2 — MEDIUM
- **Category:** Data Integrity / Timezone
- **Verification Method:** Static Code Review
- **Affected Feature:** Cloud Backup/Restore (`POS-026`, `POS-027`), Product Categories
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart:2922-2945`, `:3637`, `:3666`; `lib/features/cloud/domain/plan_entitlements.dart:233-238`; `lib/infrastructure/supabase/supabase_cloud_gateway.dart:364`
- **Device & Android Version:** All Android devices in PHT (UTC+8)
- **Preconditions:** Owner creates custom categories/colors, backs up, and restores on a new phone; or backs up between 00:00 and 07:59 PHT.
- **Steps to Reproduce:** Inspect `_snapshotTables` (`local_sales.dart:2922-2945`) and `utcDayKey()` (`plan_entitlements.dart:233-238`).
- **Expected Behavior:** User-defined category list and colors are preserved in cloud backups; daily recovery points align with Philippine business day (`manilaDay()`, UTC+8).
- **Actual Behavior:** `app_settings` is excluded from `_snapshotTables`, so custom categories & badge colors are wiped on restore; backups between 12:00 AM–7:59 AM PHT are stamped with yesterday's UTC date.
- **Supporting Evidence:** Citations above.
- **Root Cause:** Categories were persisted in `app_settings` to avoid a schema bump, and `utcDayKey` was used for cloud timestamps.
- **Recommended Solution:** Export/import a safe allowlist of portable store preferences (`product_categories_json`, `product_category_colors_json`) in snapshot metadata, and switch daily point `dayKey` to PHT (`manilaDay`).
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** SQLite backup/restore test verifying custom categories & colors survive restore, and unit test verifying 01:00 PHT maps to current PHT date.

### AUD-023 — Business Logic Edge-Case Mismatches (Overpayment Reversal, Utang Void, Low-Stock Definitions, Opening Cost, Cash Refunds)
- **Severity:** P2 — MEDIUM
- **Category:** Business Logic Consistency
- **Verification Method:** Static Code Review against `docs/BUSINESS_RULES.md`
- **Affected Feature:** Utang, Voids, Inventory, Reports, Analytics
- **File Path & Lines:** `local_sales.dart:1189-1258` (repayment reversal), `:2582-2599` (utang void), `:68-80,384` (opening `unitCost`), `:2019-2021,2120-2127` (cash refunds); `product.dart:101-109`; `reports.dart:204-206`; `analytics.dart:92-95`
- **Device & Android Version:** All Android devices
- **Preconditions:** Specific edge-case financial workflows.
- **Steps to Reproduce:**
  1. Reverse a GCash/Maya overpayment repayment → `refunds` row stays open and settleable (double-deduction risk).
  2. Void an utang sale after customer already repaid → balance goes negative.
  3. Compare Low Stock counts across Dashboard, Products, Inventory, Reports, and Analytics → 4 different formulas (`available < threshold`, `available <= 0`, `available < 0`, `available <= threshold`).
  4. Add tracked product with `unitCost: ₱10`, reload catalog → `latestPieceCost` drops to `null` (no cost-increase warning on first purchase at ₱15).
  5. Record cash refund exceeding cash sales → `StoreReport` shows negative `cashSales` (folding refunds into `cashSales` instead of a separate `cashRefunds` line as in `BUSINESS_RULES.md:43`), while `Analytics` clamps to `0`.
- **Expected Behavior:** Single canonical low-stock predicate, consistent refund reporting, opening cost honored in cost-increase warnings, and explicit owner-confirmed rules for reversing overpayments / voiding repaid utang sales.
- **Actual Behavior:** Divergent calculations and edge-case anomalies across modules.
- **Supporting Evidence:** Code citations above; `BUSINESS_RULES.md:43, 60`.
- **Root Cause:** Incremental feature additions without unifying shared predicates or closing open decisions from `BUSINESS_RULES.md:60`.
- **Recommended Solution:** Unify `isLowStock` predicate, fall back to opening `stock_moves` unit cost in `_loadLatestPurchaseCosts()`, expose `cashRefunds` separately in `StoreReport`, and confirm with owner whether to block reversing repaid utang / settled overpayments.
- **Risk of Proposed Change:** Low–Medium
- **Estimated Effort:** 1 day
- **Regression Test Recommendation:** Targeted unit + SQLite tests for each of the 5 edge cases.

### AUD-024 — Unscrollable Input Dialogs and Fixed-Height Navigation Bars Risk Overflow at Large Font Scales
- **Severity:** P2 — MEDIUM
- **Category:** UI/UX / Accessibility / Small Screen Compatibility
- **Verification Method:** Static Code Review
- **Affected Feature:** `UserProfilePage`, `CategoriesPage`, `ProductUnitsPage`, `_GlobalBottomBar`, `DemoPage` Header
- **File Path & Lines:** `lib/features/settings/presentation/user_profile_page.dart:268-291`; `lib/features/catalog/presentation/categories_page.dart:255`; `lib/features/catalog/presentation/products_page.dart:742-771`; `lib/app/design.dart:680-681`, `:794`
- **Device & Android Version:** Small phones (320–360dp width) with keyboard open or 1.6x–2.0x system font scale
- **Preconditions:** System font size set to Large/Largest or small screen with soft keyboard open.
- **Steps to Reproduce:** Open Delete Account / Rename Category / Edit Price dialog with soft keyboard open on a 320×568 phone, or set Android font scale to 1.8x–2.0x on Dashboard.
- **Expected Behavior:** All input dialogs scroll cleanly above the keyboard without `RenderFlex` overflow; bottom bar and header accommodate scaled text or clamp cleanly without clipping.
- **Actual Behavior:** 3 `AlertDialog`s use raw `Column` without `SingleChildScrollView`; `_GlobalBottomBar` hardcodes `height: 64` and `DemoPage` header hardcodes `height: 48`.
- **Supporting Evidence:** Code lines cited above.
- **Root Cause:** Fixed heights and non-scrollable dialog bodies.
- **Recommended Solution:** Wrap dialog `content` in `SingleChildScrollView`, make `DemoPage` header `ConstrainedBox(minHeight: 48)`, and clamp/adapt `_GlobalBottomBar` text scale (`TextScaler.noScaling` or flexible height).
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 3–4 hours
- **Regression Test Recommendation:** Widget tests at `320×568` with `TextScaler.linear(2.0)` and open keyboard insets (`viewInsets.bottom = 300`).

### AUD-025 — Accessibility Gaps: Missing `Semantics`, Sub-48dp Touch Targets, Light-Mode Button Contrast, and Raw Enum Strings
- **Severity:** P2 — MEDIUM
- **Category:** Accessibility & Localization
- **Verification Method:** Static Code Review
- **Affected Feature:** Analytics Charts, Category Swatches, Inventory Chips, Dialog Buttons, History Void/Return/Cost Dialogs
- **File Path & Lines:** `lib/features/analytics/presentation/analytics_charts.dart:322-328`; `lib/features/catalog/presentation/categories_page.dart:129-145`; `lib/features/catalog/presentation/inventory_page.dart:366-370`; `lib/app/design.dart:108,321`; `lib/features/checkout/presentation/payment.dart:780`; `lib/features/history/presentation/history_page.dart:212,310-322,344,638`
- **Device & Android Version:** All Android devices (TalkBack / Switch Access / Filipino locale)
- **Preconditions:** TalkBack enabled or Filipino language selected.
- **Steps to Reproduce:**
  1. Switch language to Filipino and open **History** → **Void Sale** / **Return Items** / **Cost Correction** → observe reason chips.
  2. Inspect touch target sizes in `categories_page.dart:129` (28×28dp), `inventory_page.dart:366` (36dp), `design.dart:321` (42dp), `payment.dart:780` (44dp).
  3. Check contrast of `#ffffff` on `#059669` (`3.77:1`).
- **Expected Behavior:** Touch targets ≥48×48dp, `Semantics` labels on custom interactive controls, `tooltip` on all `IconButton`s, localized Filipino reason labels, and ≥4.5:1 WCAG AA button contrast.
- **Actual Behavior:** Raw enum codes (`r.code.replaceAll('_', ' ')`) shown untranslated; 2 `IconButton`s in `history_page.dart:310-322` lack `tooltip`; multiple touch targets are 28–44dp; interactive charts and color swatches have no `Semantics`; light-mode `FilledButton` contrast is 3.77:1.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Rapid UI iteration without automated accessibility guidelines in `flutter test`.
- **Recommended Solution:** Localize void/return/cost reason enums via `t(...)`, add `tooltip`s and `Semantics`, expand hit targets to ≥48dp, and darken light-mode primary button fill to `#047857` (5.48:1).
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1 day
- **Regression Test Recommendation:** Add `androidTapTargetGuideline` and `labeledTapTargetGuideline` checks in `test/ui_audit_test.dart`.

### AUD-026 — Missing Double-Submit Guards on Secondary Dialogs & Unpaused Background Connectivity Timer
- **Severity:** P2 — MEDIUM
- **Category:** Stability / Reliability / Battery
- **Verification Method:** Static Code Review
- **Affected Feature:** Shortage Stock Update Dialog, Owner Lock Settings, Store Name Edit, Dashboard Connectivity Polling
- **File Path & Lines:** `lib/features/checkout/presentation/payment.dart:157-184`; `lib/features/security/presentation/owner_lock_page.dart:62-78,199-248`; `lib/features/settings/presentation/settings_page.dart:88-151`; `lib/features/dashboard/dashboard.dart:81-93`
- **Device & Android Version:** All Android devices
- **Preconditions:** Rapid double-tap on `confirm-update-stock` in checkout shortage dialog, or leaving app backgrounded.
- **Steps to Reproduce:** Rapidly tap `confirm-update-stock` twice before the dialog pops; or background the app while `Dashboard` is mounted.
- **Expected Behavior:** In-flight `_saving` guards prevent duplicate stock adjustments and overlapping lock/settings writes; `_connectivityTimer` pauses on `AppLifecycleState.paused`/`hidden` and resumes on `resumed`.
- **Actual Behavior:** Rapid double-tap on `confirm-update-stock` can submit duplicate stock adjustments; `_connectivityTimer` continues DNS lookups every 10s while backgrounded.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** `_saving` state omitted in stateful dialog closures; lifecycle pause handler not wired to cancel timer.
- **Recommended Solution:** Add `_saving` locks inside the 3 dialogs/actions and pause/restart `_connectivityTimer` in `didChangeAppLifecycleState`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 hours
- **Regression Test Recommendation:** Widget test double-tapping `confirm-update-stock` and asserting single stock adjustment.

### AUD-027 — `SimulatedCloudGateway` Default Fallback in Production Widgets & Disabled Release Lint
- **Severity:** P2 — MEDIUM
- **Category:** Architecture / Build Hygiene
- **Verification Method:** Static Code Review
- **Affected Feature:** `AuthGate`, `Dashboard`, Android Release Build
- **File Path & Lines:** `lib/features/auth/presentation/auth_gate.dart:40`; `lib/features/dashboard/dashboard.dart:55`; `android/app/build.gradle.kts:64-67`
- **Device & Android Version:** All Android builds
- **Preconditions:** Inspecting production fallback paths and Gradle lint settings.
- **Steps to Reproduce:** Read `auth_gate.dart:40`, `dashboard.dart:55`, and `build.gradle.kts:64-67`.
- **Expected Behavior:** Production widgets default to `UnavailableCloudGateway` (fail-closed) rather than in-memory `SimulatedCloudGateway`; Android release builds run lint and fail on lint errors.
- **Actual Behavior:** Un-injected `AuthGate`/`Dashboard` silently fall back to `SimulatedCloudGateway()`; `build.gradle.kts` disables `checkReleaseBuilds` and `abortOnError`.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Test convenience defaults left in production widgets and lint bypassed during early builds.
- **Recommended Solution:** Default to `UnavailableCloudGateway()` in `AuthGate`/`Dashboard` (pass `SimulatedCloudGateway()` explicitly in tests) and enable `checkReleaseBuilds = true` / `abortOnError = true`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1–2 hours
- **Regression Test Recommendation:** Run `flutter test` and `./gradlew :app:lintRelease`.

---

## P3 — LOW Issues

### AUD-028 — Non-Virtualized Lists in `Selection` / `ExpensesPage` & Synchronous File I/O + Uncached Image Decode
- **Severity:** P3 — LOW
- **Category:** Performance / UI Smoothness
- **Verification Method:** Static Code Review
- **Affected Feature:** Checkout Catalog (`Selection`), `ExpensesPage`, `ProductAvatar`
- **File Path & Lines:** `lib/features/checkout/presentation/selection.dart:194`; `lib/features/money/presentation/expenses_page.dart:98`; `lib/features/catalog/presentation/product_photo_image_native.dart:5-15`
- **Device & Android Version:** Low-end Android devices with large catalogs/expense lists
- **Preconditions:** Store has >100 products with photos or >200 expenses.
- **Steps to Reproduce:** Scroll `Selection` or `ExpensesPage` with many items.
- **Expected Behavior:** `CustomScrollView` + `SliverList.builder` / `ListView.builder` virtualization; `Image.file(..., cacheWidth: 160)` without synchronous `existsSync()` inside `build()`.
- **Actual Behavior:** Eager `ListView(children: [...])` builds all children upfront; `buildLocalProductPhoto` calls synchronous `file.existsSync()` during `build()` and decodes full-res images for small avatars.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Small-catalog prototype pattern carried forward.
- **Recommended Solution:** Convert to sliver/builder lists, pass `cacheWidth`/`cacheHeight` to `Image.file`, and use `errorBuilder` instead of synchronous `existsSync()`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 3–4 hours
- **Regression Test Recommendation:** Widget test scrolling 200-item catalog and verifying no frame errors.

### AUD-029 — Release `debugPrint` Error Logging, Hardcoded `kAppVersion`, Unformatted Thousands in `pesos()`, and Minor Localization Gaps
- **Severity:** P3 — LOW
- **Category:** Security Hygiene / Localization / Formatting
- **Verification Method:** Static Code Review
- **Affected Feature:** Global Error Handler, Settings About, Currency Display, Filipino UI
- **File Path & Lines:** `lib/main.dart:26,29`; `lib/app/design.dart:6`; `lib/core/money.dart:13-25`; `lib/features/money/presentation/cash_drawer_page.dart:446`; `lib/features/catalog/presentation/categories_page.dart:516`; `lib/features/catalog/presentation/stock_adjustment_page.dart:52`; `lib/features/catalog/presentation/product_photo_crop_page.dart:315`
- **Device & Android Version:** All Android devices
- **Preconditions:** Uncaught error in release build; viewing totals ≥₱1,000; switching to Filipino.
- **Steps to Reproduce:** Inspect lines cited above.
- **Expected Behavior:** Gate `debugPrint` behind `kDebugMode` (route release errors to crash reporting); format `pesos()` with thousands separators (`₱1,250.00`); localize remaining English strings (`pcs`, `Add`, `Expired`, `Reset`); configure `flutter_localizations` for DatePicker.
- **Actual Behavior:** `debugPrint` runs in release builds; `pesos(125000)` renders `₱1250.00`; several labels stay English in Filipino mode.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Lightweight zero-dependency formatting and early error handler.
- **Recommended Solution:** Guard `debugPrint` with `kDebugMode`, add comma formatting to `pesos()` (updating affected tests), and translate remaining labels.
- **Risk of Proposed Change:** Low (updating `pesos()` requires updating exact string assertions in tests).
- **Estimated Effort:** 0.5 day
- **Regression Test Recommendation:** Unit tests in `money_test.dart` for `pesos(125000)` → `'₱1,250.00'`.

### AUD-030 — Unhandled Torch Exception, Missing `SafeArea` in Camera Scanner & Post-`await` `mounted` Gap
- **Severity:** P3 — LOW
- **Category:** Stability / Hardware Edge Cases
- **Verification Method:** Static Code Review
- **Affected Feature:** Barcode Scanner (`_CameraBarcodePage`), `SettingsPage`
- **File Path & Lines:** `lib/features/catalog/application/native_barcode_scanner.dart:59-72`; `lib/features/settings/presentation/settings_page.dart:142-150`
- **Device & Android Version:** Android devices without camera flash or in landscape on API 35
- **Preconditions:** Tapping torch button on a flashless device, or popping `SettingsPage` during store-name reload.
- **Steps to Reproduce:** Inspect `native_barcode_scanner.dart:69-72` and `settings_page.dart:142-150`.
- **Expected Behavior:** `toggleTorch()` wrapped in `try/catch`; camera overlay wrapped in `SafeArea`; `if (!mounted) return;` checked before `showSnackBar`.
- **Actual Behavior:** Uncaught `MobileScannerException` possible on flashless devices; no `SafeArea` on camera fallback UI; `mounted` not re-checked after `await _load()`.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Minor defensive coding omissions.
- **Recommended Solution:** Wrap `toggleTorch()` in `try/catch`, add `SafeArea` to `_CameraBarcodePage`, and add `if (!mounted) return;` in `settings_page.dart:144`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1 hour
- **Regression Test Recommendation:** Unit/widget test mocking throwing `toggleTorch()`.

### AUD-031 — Minor DB/RLS Hardening (`store_backups` Ownership Check, Migration Guard `to == 11`, Overflow Checks)
- **Severity:** P3 — LOW
- **Category:** Database & Backend Hardening
- **Verification Method:** Static Code & SQL Review
- **Affected Feature:** Supabase RLS, Drift Migrations, Product/Cost Input Math
- **File Path & Lines:** `supabase/migrations/20261215000001_sari_pos_cloud_schema.sql:86-88`; `lib/infrastructure/database/database.dart:33`; `lib/infrastructure/database/local_sales.dart:340,1458`
- **Device & Android Version:** Backend / All Android devices
- **Preconditions:** Schema upgrade past v11, extreme integer inputs, or malicious `store_backups` insert with another user's `store_id`.
- **Steps to Reproduce:** Inspect lines cited above.
- **Expected Behavior:** `store_backups_insert_own` verifies `EXISTS (SELECT 1 FROM public.stores s WHERE s.id = store_id AND s.owner_id = (select auth.uid()))`; `onUpgrade` uses `from < to` and runs `PRAGMA foreign_key_check`; `openingStock * unitCost` and `pieces * unitCostPerPiece` check against `maxCentavos`.
- **Actual Behavior:** `store_backups_insert_own` only checks `owner_id = auth.uid()`; `onUpgrade` hardcodes `to == 11`; multiplications lack `maxCentavos` overflow checks.
- **Supporting Evidence:** Code citations above.
- **Root Cause:** Minor edge-case omissions.
- **Recommended Solution:** Add migration updating `store_backups_insert_own`, generalize `onUpgrade` + add `PRAGMA foreign_key_check`, and add `BigInt`/bounds checks before multiplying.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2 hours
- **Regression Test Recommendation:** Unit tests for extreme `openingStock * unitCost` bounds and migration FK checks.

### AUD-032 — Android Lint Warnings, AGP 9.x/Gradle 10 Deprecations, iOS `Info.plist` Keys & DNS Connectivity Probe
- **Severity:** P3 — LOW
- **Category:** Build / Cross-Platform Hygiene / Networking
- **Verification Method:** Runtime Execution (`./gradlew.bat :app:lintDebug`) + Static Code Review
- **Affected Feature:** Android Build, iOS Readiness, Online Indicator
- **File Path & Lines:** `android/app/src/main/res/drawable-v21/launch_background.xml`; `android/settings.gradle.kts:23`; `ios/Runner/Info.plist`; `lib/core/connectivity_native.dart:3-14`
- **Device & Android Version:** Android build / Captive-portal Wi-Fi / Future iOS build
- **Preconditions:** Running `:app:lintDebug` or connecting to captive-portal Wi-Fi.
- **Steps to Reproduce:** Run `.\gradlew.bat :app:lintDebug --no-daemon`.
- **Expected Behavior:** Zero Android Lint warnings, Gradle 10-ready plugin setup, iOS privacy usage descriptions present, and OS connectivity listener (`connectivity_plus`) instead of 10s DNS polling.
- **Actual Behavior:** 3 Android Lint warnings (`ObsoleteSdkInt` on `drawable-v21` since `minSdk=24`, 2 `PropertyEscape` notices in `local.properties`); AGP 9.x/Gradle 10 deprecation warnings (`android.builtInKotlin=false`, `android.newDsl=false`, `org.jetbrains.kotlin.android`); iOS `Info.plist` missing Camera/Photo/FaceID keys; DNS lookup can false-positive on captive portals.
- **Supporting Evidence:** Full `:app:lintDebug` SARIF output in `TEST_EXECUTION_LOG.md`.
- **Root Cause:** Standard Flutter 3.47 template artifacts and lightweight connectivity probe.
- **Recommended Solution:** Merge `drawable-v21` into `drawable`, add iOS usage strings before iOS builds, track Flutter's AGP 9 built-in Kotlin migration, and consider `connectivity_plus` + lightweight HTTPS health check.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 2–3 hours
- **Regression Test Recommendation:** Run `./gradlew.bat :app:lintDebug` with 0 warnings.

---

## P4 — IMPROVEMENT Issues

### AUD-033 — Decompose 4,174-Line `LocalSales` God Class and >1,000-Line UI Files
- **Severity:** P4 — IMPROVEMENT
- **Category:** Architecture / Maintainability
- **Verification Method:** Static Code Review
- **Affected Feature:** Entire Codebase
- **File Path & Lines:** `lib/infrastructure/database/local_sales.dart` (4,174 lines); `lib/features/catalog/application/store_workspace.dart` (64 methods); `products_page.dart` (1,761); `dashboard.dart` (1,253); `customers_page.dart` (1,185); `design.dart` (1,112); `analytics_page.dart` (1,097); `payment.dart` (1,059); `auth_gate.dart` (1,030)
- **Device & Android Version:** N/A (Codebase architecture)
- **Preconditions:** Ongoing feature development.
- **Steps to Reproduce:** Line count audit of `lib/`.
- **Expected Behavior:** Feature-scoped repository interfaces (`CatalogRepository`, `SalesRepository`, `CustomerRepository`, `ReportRepository`, `CloudSyncRepository`) and one-screen-per-file presentation modules.
- **Actual Behavior:** Single monolithic `LocalSales` and `StoreWorkspace` imported across every feature, creating high coupling and merge friction.
- **Supporting Evidence:** File line counts and import graph.
- **Root Cause:** Rapid single-branch MVP delivery.
- **Recommended Solution:** Extract feature-scoped repositories delegating to `AppDatabase` and split multi-page presentation files incrementally without changing behavior.
- **Risk of Proposed Change:** Low (pure refactor with 154+ test safety net)
- **Estimated Effort:** 3–5 days
- **Regression Test Recommendation:** Full `flutter analyze` + `flutter test` after each extracted module.

### AUD-034 — Remove Unnecessary `material_ui` Wrapper Dependency and Move `sqlite3` to `dev_dependencies`
- **Severity:** P4 — IMPROVEMENT
- **Category:** Dependency Hygiene
- **Verification Method:** Static Code Review (`pubspec.yaml`, import scan)
- **Affected Feature:** Build & Dependency Graph
- **File Path & Lines:** `pubspec.yaml:37,42`
- **Device & Android Version:** All platforms
- **Preconditions:** Reviewing `pubspec.yaml` dependencies.
- **Steps to Reproduce:** Search imports of `package:material_ui/` (33 `lib/` files, 2 `test/` files) and `package:sqlite3/` (0 `lib/` files, 1 `test/` file).
- **Expected Behavior:** Use Flutter's built-in `package:flutter/material.dart` directly and keep test-only `sqlite3` in `dev_dependencies`.
- **Actual Behavior:** Third-party `material_ui: ^1.1.0` adds unnecessary transitive surface area; `sqlite3` is in `dependencies` despite only being imported in tests.
- **Supporting Evidence:** `pubspec.yaml:37,42` and codebase import search.
- **Root Cause:** Accidental IDE auto-import of `material_ui`.
- **Recommended Solution:** Replace `package:material_ui/material_ui.dart` imports with `package:flutter/material.dart`, remove `material_ui`, and move `sqlite3` to `dev_dependencies`.
- **Risk of Proposed Change:** Low
- **Estimated Effort:** 1 hour
- **Regression Test Recommendation:** `flutter pub get && flutter analyze && flutter test`.

### AUD-035 — Responsive Tablet/Foldable Layouts & Google Play Billing Readiness Before Day-60 Trial Expiry
- **Severity:** P4 — IMPROVEMENT
- **Category:** Compatibility / Monetization Roadmap
- **Verification Method:** Static Code Review
- **Affected Feature:** `DemoPage`, `SubscriptionPlanPage`
- **File Path & Lines:** `lib/app/design.dart:664-665,797-798`; `lib/features/cloud/presentation/subscription_plan_page.dart:171`
- **Device & Android Version:** Android tablets, foldables, and Day-60+ commercial launch
- **Preconditions:** Running on tablet/foldable or transitioning users from 60-day Free Trial to Paid Premium.
- **Steps to Reproduce:** Inspect `ConstrainedBox(maxWidth: 480)` in `design.dart` and the billing placeholder dialog in `subscription_plan_page.dart:171`.
- **Expected Behavior:** Adaptive wide-screen layout (`NavigationRail` / split checkout) on tablets and real Google Play Billing (`in_app_purchase`) + server-side purchase verification writing `paid_expires_at` before early adopters hit Day 60.
- **Actual Behavior:** Centered 480px column on tablets; `SubscriptionPlanPage` shows a "coming soon" readiness dialog (documented and intentional for initial launch, but required before Day 60).
- **Supporting Evidence:** `design.dart:664-665`, `subscription_plan_page.dart:171`, `STATUS.md:112`.
- **Root Cause:** Intentional phone-first Free + 60-day trial launch sequencing.
- **Recommended Solution:** Integrate `in_app_purchase` + Supabase receipt-verification Edge Function before Day 45 of public launch; add adaptive breakpoints for tablets in a subsequent milestone.
- **Risk of Proposed Change:** Medium (Play Billing requires server-side validation)
- **Estimated Effort:** 3–5 days (Billing) / 2–3 days (Tablet layout)
- **Regression Test Recommendation:** Play Billing sandbox purchase/renewal/cancellation integration tests.

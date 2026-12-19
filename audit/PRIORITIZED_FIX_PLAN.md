# Sari POS — Prioritized Remediation Roadmap (Phase 20)

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Goal:** Move Sari POS from **RED — NOT READY FOR RELEASE** to **GREEN — READY FOR RELEASE** on Google Play.

---

## 1. Immediate Release Blockers (P0)

### Fix 1.1 — Deduct Returns from COGS, Gross Profit, Unknown-Cost Sales & Product Sales/Analytics
- **Issue ID:** `AUD-001` | **Priority:** P0 — CRITICAL
- **Files Affected:** `lib/infrastructure/database/local_sales.dart`, `lib/infrastructure/database/schema.drift`, `lib/infrastructure/database/database.dart`, `lib/features/reports/domain/reports.dart`, `lib/features/analytics/domain/analytics.dart`
- **Recommended Approach:** Add `cost_reversed` (or compute proportional returned known/unknown cost per `sale_line_id` joined from `return_lines` & `cost_parts`) in a schema v12 migration; deduct returned quantities, revenue, known COGS, and unknown-cost sales uniformly across `dailySummary`, `buildReport`, and `buildAnalytics`.
- **Dependencies:** Owner confirmation on damaged-return cost accounting (whether damaged return cost stays in COGS or moves to inventory loss).
- **Estimated Effort:** 1–2 days
- **Potential Side Effects:** Alters Profit & Loss, Product Sales, and Analytics totals on existing stores with historical returns (expected correction).
- **Required Verification:** New SQLite tests for full & partial returns (known-cost, unknown-cost, resalable, damaged) + `flutter test`.
- **Acceptance Criteria:** Selling 1 item for ₱100 (cost ₱70) and returning it reports ₱0.00 sales, ₱0.00 known COGS, ₱0.00 gross profit, and 0 net units in Product Sales & Analytics.

### Fix 1.2 — Provision Release Upload Keystore & Fail Fast When Missing
- **Issue ID:** `AUD-002` | **Priority:** P0 — CRITICAL
- **Files Affected:** `android/app/build.gradle.kts`, `android/key.properties` (local/secret, gitignored), `android/upload-keystore.jks` (secret, gitignored)
- **Recommended Approach:** Generate a 2048/4096-bit RSA upload keystore outside git, populate `android/key.properties`, back up the keystore securely, enroll in Google Play App Signing, and update `build.gradle.kts` to fail `bundleRelease` if `key.properties` is missing unless `-PallowDebugReleaseSigning=true` is explicitly supplied.
- **Dependencies:** Owner keystore generation & Play Console setup.
- **Estimated Effort:** 1–2 hours
- **Potential Side Effects:** Local developers without `key.properties` must pass `-PallowDebugReleaseSigning=true` for unsigned release checks.
- **Required Verification:** `flutter build appbundle --release` signed with release certificate (`jarsigner -verify`).
- **Acceptance Criteria:** `app-release.aab` is signed with the release upload key (never debug key) and accepted by Play Console Internal Testing.

### Fix 1.3 — Finalize & Host Privacy Policy, Terms of Service & Web Account Deletion Page
- **Issue ID:** `AUD-003` | **Priority:** P0 — CRITICAL
- **Files Affected:** `docs/PRIVACY_POLICY.md`, `docs/TERMS_OF_SERVICE.md`, `lib/features/settings/presentation/settings_page.dart`, `lib/features/auth/presentation/auth_gate.dart`
- **Recommended Approach:** Replace placeholder email with real monitored support email, update camera disclosure to include local product photos, fix deletion path to `Settings → User Profile → Delete Account`, publish Privacy Policy, Terms, and a Web Account Deletion page over HTTPS, and make legal text clickable in `auth_gate.dart`.
- **Dependencies:** Domain/static hosting (e.g., GitHub Pages / Cloudflare Pages) & support mailbox.
- **Estimated Effort:** 0.5 day
- **Potential Side Effects:** None.
- **Required Verification:** Open all 3 HTTPS URLs in browser (HTTP 200), verify no placeholder text in app or docs, pass widget tests.
- **Acceptance Criteria:** All 3 URLs live over HTTPS, zero placeholder text, accurate camera/photo disclosure, and linked in Play Console Data Safety & Store Listing.

---

## 2. Security & Privacy Fixes (P1–P2)

### Fix 2.1 — Disable Android Auto Backup (`allowBackup="false"`)
- **Issue ID:** `AUD-004` | **Priority:** P1 — HIGH
- **Files Affected:** `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/data_extraction_rules.xml`
- **Recommended Approach:** Add `android:allowBackup="false"` and `android:dataExtractionRules` excluding SQLite DB and shared preferences.
- **Dependencies:** None. | **Estimated Effort:** 1 hour | **Side Effects:** None (cloud backup uses Supabase).
- **Required Verification:** Merged manifest check + `adb backup` refusal test on Android device.
- **Acceptance Criteria:** `allowBackup="false"` confirmed in merged release manifest.

### Fix 2.2 — Harden Owner Lock PIN (PBKDF2 + Brute-Force Lockout + Background Re-Lock + Current PIN Auth)
- **Issue ID:** `AUD-005`, `AUD-016` | **Priority:** P1 — HIGH / P2 — MEDIUM
- **Files Affected:** `lib/features/security/domain/owner_lock.dart`, `lib/features/security/presentation/owner_lock_page.dart`, `lib/features/dashboard/dashboard.dart`
- **Recommended Approach:** Upgrade `hashPin` to PBKDF2-HMAC-SHA256 (≥100k iterations, versioned prefix for seamless legacy upgrade on unlock), persist failed attempt counter & exponential/30s lockout in `app_settings`, re-lock on `AppLifecycleState.resumed`, and require current PIN/biometric before disabling or changing PIN.
- **Dependencies:** None. | **Estimated Effort:** 1 day | **Side Effects:** Brief (~50–100ms) KDF computation on PIN check (run in `Isolate.run` if needed).
- **Required Verification:** Unit tests for PBKDF2 + legacy migration + widget tests for 5-failure lockout, resume re-lock, and disable auth.
- **Acceptance Criteria:** Offline brute-force resistance improved by ≥100,000×; 5 failed PIN attempts trigger persistent cooldown; app re-locks after backgrounding.

### Fix 2.3 — Wipe All Local Store Tables & Photos on Sign-Out and Account Deletion
- **Issue ID:** `AUD-006`, `AUD-021` | **Priority:** P1 — HIGH / P2 — MEDIUM
- **Files Affected:** `lib/infrastructure/database/local_sales.dart`, `lib/features/catalog/application/product_photo_picker_native.dart`
- **Recommended Approach:** In `signOutAccount()` and `deleteAccount()`, clear all 22 business tables in reverse FK order inside a transaction, delete all `rec_*` / `acct_*` / `owner_lock_*` keys (fixing the 5 dead key names and removing `rec_ack_seq` & `rec_generation`), and delete `<appDocs>/product_photos/`. Also delete replaced/removed product photos and store relative photo keys.
- **Dependencies:** None. | **Estimated Effort:** 0.5–1 day | **Side Effects:** Signing out removes local unbacked-up data (pending-backup warning dialog already prompts user).
- **Required Verification:** SQLite test asserting 0 rows across all 22 tables and 0 `rec_*` keys after sign-out/delete; FS test verifying photo cleanup.
- **Acceptance Criteria:** Signing in as Account B after Account A signs out shows a completely clean store with zero leaked records or photos.

### Fix 2.4 — Allowlist Column Names in `restoreFromPayload()`
- **Issue ID:** `AUD-011` | **Priority:** P1 — HIGH
- **Files Affected:** `lib/infrastructure/database/local_sales.dart`
- **Recommended Approach:** Query `PRAGMA table_info($table)` (or validate against a static per-table column allowlist) and reject any unknown or non-identifier column names before executing `INSERT`.
- **Dependencies:** None. | **Estimated Effort:** 2 hours | **Side Effects:** None for valid snapshots.
- **Required Verification:** SQLite negative test passing malicious column keys asserting `BackupConflict.invalidSnapshot`.
- **Acceptance Criteria:** Arbitrary JSON keys can never be interpolated into SQL.

### Fix 2.5 — Harden `delete-account` Edge Function & `store_backups` RLS
- **Issue ID:** `AUD-017`, `AUD-031` | **Priority:** P2 — MEDIUM / P3 — LOW
- **Files Affected:** `supabase/functions/delete-account/index.ts`, new Supabase SQL migration
- **Recommended Approach:** Enumerate all objects under `${userId}/` via `storage.list()`, check & surface errors on every DB/Storage step, remove wildcard CORS `*`, and add `store_id` ownership check to `store_backups_insert_own`.
- **Dependencies:** Supabase CLI / MCP deployment to project. | **Estimated Effort:** 0.5 day | **Side Effects:** None for mobile clients.
- **Required Verification:** Test account deletion on disposable test account verifying 0 leftover Storage files, 0 DB rows, and Auth user deleted.
- **Acceptance Criteria:** Clean, atomic-style deletion with 0 orphaned files and checked errors.

---

## 3. Crashes & Data Integrity Fixes (P1–P2)

### Fix 3.1 — Guard `returnSale()` Against Untracked Products
- **Issue ID:** `AUD-007` | **Priority:** P1 — HIGH
- **Files Affected:** `lib/infrastructure/database/local_sales.dart`
- **Recommended Approach:** Check `products.tracked == 1` before inserting `stock_moves` on resalable returns.
- **Dependencies:** None. | **Estimated Effort:** 1 hour | **Side Effects:** None.
- **Required Verification:** SQLite test returning a resalable untracked item and asserting 0 `stock_moves`.
- **Acceptance Criteria:** Untracked products never accumulate `stock_moves`.

### Fix 3.2 — Guard `initState` Async Loads, Add `PopScope` on Forms & Enable State Restoration
- **Issue ID:** `AUD-013`, `AUD-026`, `AUD-030` | **Priority:** P1 — HIGH / P2 — MEDIUM / P3 — LOW
- **Files Affected:** `lib/main.dart`, `auth_gate.dart`, `dashboard.dart`, `settings_page.dart`, `cloud_backup_page.dart`, `subscription_plan_page.dart`, `user_profile_page.dart`, `owner_lock_page.dart`, `receive_stock_page.dart`, `products_page.dart`, `edit_product_page.dart`, `payment.dart`, `native_barcode_scanner.dart`
- **Recommended Approach:** Wrap all 7 `initState` async loads in `try/catch` with error+retry UI; add `PopScope` discard confirmation on dirty forms (especially `ReceiveStockPage`, `AddProductPage`, `EditProductPage`); add `_saving` guards on `confirm-update-stock`, `OwnerLockSettingsPage`, and `_editStoreName`; wrap `toggleTorch()` in `try/catch`; add `restorationScopeId: 'sari_pos'` to `MaterialApp`.
- **Dependencies:** None. | **Estimated Effort:** 1.5–2 days | **Side Effects:** Back button on dirty forms prompts once before discarding.
- **Required Verification:** Widget tests for load-failure retry, dirty-form back prompt, and double-tap on `confirm-update-stock`.
- **Acceptance Criteria:** Zero infinite spinners on load error; zero silent draft loss on accidental back; zero duplicate stock updates on rapid taps.

### Fix 3.3 — Sync Mutex, HTTP Timeouts/Error Mapping, Portable Categories & PHT Daily Keys
- **Issue ID:** `AUD-018`, `AUD-019`, `AUD-022` | **Priority:** P2 — MEDIUM
- **Files Affected:** `lib/infrastructure/supabase/supabase_cloud_gateway.dart`, `lib/infrastructure/database/local_sales.dart`, `lib/features/cloud/domain/plan_entitlements.dart`
- **Recommended Approach:** Add `.timeout(...)` (20–30s) and explicit `FunctionException`/413/429/5xx mapping in `SupabaseCloudGateway`; add a single `_syncLock` mutex in `LocalSales`; include custom categories/colors in snapshot export/restore; use PHT (`manilaDay`) for daily backup `dayKey`.
- **Dependencies:** None. | **Estimated Effort:** 1 day | **Side Effects:** None.
- **Required Verification:** Mocked gateway tests + concurrent backup/auto-sync test + category backup/restore test.
- **Acceptance Criteria:** Network stalls time out cleanly; concurrent syncs serialize; custom categories survive device restore.

---

## 4. Broken / Missing Functionality (P1–P2)

### Fix 4.1 — Wire Missing POS-032 / POS-033 / POS-035 UI Flows
- **Issue ID:** `AUD-009` | **Priority:** P1 — HIGH
- **Files Affected:** `products_page.dart`, `customers_page.dart`, `expenses_page.dart`
- **Recommended Approach:** Add Archived filter + Restore button on `ProductsPage`; add Delete/Archive/Restore actions and Pending Digital Refund Settlement UI on `CustomerDetailPage`; add Correct Expense dialog (mandatory reason) on `ExpensesPage`.
- **Dependencies:** None (backend already implemented & tested). | **Estimated Effort:** 2–3 days | **Side Effects:** Minor UI additions.
- **Required Verification:** Widget tests exercising each of the 4 workflows end-to-end.
- **Acceptance Criteria:** Every implemented `StoreWorkspace` user action is reachable and testable from the UI.

### Fix 4.2 — Resolve Business Logic Edge Cases (Low Stock, Opening Cost, Cash Refunds, Repaid Utang Void)
- **Issue ID:** `AUD-023` | **Priority:** P2 — MEDIUM
- **Files Affected:** `product.dart`, `reports.dart`, `analytics.dart`, `local_sales.dart`
- **Recommended Approach:** Unify `isLowStock` predicate across Dashboard/Products/Inventory/Reports/Analytics; fall back to opening `stock_moves` unit cost in `_loadLatestPurchaseCosts()`; display `cashRefunds` separately in `StoreReport`; confirm owner policy for reversing digital overpayments and voiding repaid utang sales.
- **Dependencies:** Owner confirmation on open decisions in `docs/BUSINESS_RULES.md:60`. | **Estimated Effort:** 1 day | **Side Effects:** Aligns counts across screens.
- **Required Verification:** Unit + SQLite tests covering all 5 edge cases.
- **Acceptance Criteria:** Identical low-stock counts everywhere; opening cost triggers price-increase warning on first purchase.

---

## 5. Performance Improvements (P1–P3)

### Fix 5.1 — Stop Redundant Idle Auto-Sync Double Uploads
- **Issue ID:** `AUD-008` | **Priority:** P1 — HIGH
- **Files Affected:** `dashboard.dart`, `local_sales.dart`, `supabase_cloud_gateway.dart`
- **Recommended Approach:** Persist last uploaded PHT daily key in `app_settings`; pass `recordDailyPoint: lastDailyKey != todayPhtKey` and skip upload completely when `!hasPendingChanges && lastDailyKey == todayPhtKey`.
- **Dependencies:** `AUD-022` (PHT dayKey). | **Estimated Effort:** 2–4 hours | **Side Effects:** Dramatically reduces bandwidth & battery usage.
- **Required Verification:** Unit/SQLite test confirming 0 uploads on idle refresh.
- **Acceptance Criteria:** Idle Dashboard refreshes trigger 0 cloud uploads.

### Fix 5.2 — Schema v12 Indexes, WAL Mode, Pagination & Isolate Snapshot Serialization
- **Issue ID:** `AUD-010`, `AUD-020`, `AUD-026`, `AUD-028` | **Priority:** P1 — HIGH / P2 — MEDIUM / P3 — LOW
- **Files Affected:** `schema.drift`, `database.dart`, `open_native.dart`, `local_sales.dart`, `supabase_cloud_gateway.dart`, `dashboard.dart`, `selection.dart`, `expenses_page.dart`, `product_photo_image_native.dart`
- **Recommended Approach:** Enable `PRAGMA journal_mode = WAL` + `busy_timeout = 5000`; add `cost_revisions(part_id)` and secondary indexes in v12; paginate `listFinancialHistory`; deduplicate Dashboard `listProducts()` calls; offload snapshot JSON/SHA-256 to `Isolate.run` without redundant re-parsing; pause `_connectivityTimer` when backgrounded; virtualize `Selection`/`ExpensesPage` lists and add `cacheWidth` to `Image.file`.
- **Dependencies:** Schema v12 migration coordinated with `AUD-001`. | **Estimated Effort:** 2 days | **Side Effects:** Schema version bumps from v11 to v12.
- **Required Verification:** Large-dataset benchmark test (1,000 products, 10,000 sales) + `EXPLAIN QUERY PLAN` check + `v11 → v12` migration test.
- **Acceptance Criteria:** Dashboard/Reports/History respond in <500ms on 10,000 sales; backup does not jank UI thread.

---

## 6. UI/UX & Accessibility Corrections (P1–P3)

### Fix 6.1 — Android 15 `SystemUiOverlayStyle`, Dark/Light Contrast, Adaptive Icon & Android 12+ SplashScreen
- **Issue ID:** `AUD-012`, `AUD-014`, `AUD-024`, `AUD-025`, `AUD-029` | **Priority:** P1 — HIGH / P2 — MEDIUM / P3 — LOW
- **Files Affected:** `design.dart`, `inventory_page.dart`, `dashboard.dart`, `native_barcode_scanner.dart`, `user_profile_page.dart`, `categories_page.dart`, `products_page.dart`, `history_page.dart`, `analytics_charts.dart`, `money.dart`, `android/app/src/main/res/*`
- **Recommended Approach:** Add `AnnotatedRegion<SystemUiOverlayStyle>` to `DemoPage`/`LoginPage`; fix dark-mode `Colors.white` contrast (`c.onPrimary` / `#b91c1c`) and light-mode primary button fill (`#047857`); add `mipmap-anydpi-v26/ic_launcher.xml` adaptive icon + `values-v31/styles.xml` splash screen; wrap input dialogs in `SingleChildScrollView`; localize `history_page.dart` reason enums & add missing tooltips/`Semantics`/≥48dp hit targets; format `pesos()` with commas (`₱1,250.00`).
- **Dependencies:** None. | **Estimated Effort:** 1.5–2 days | **Side Effects:** Updating `pesos()` requires updating exact peso string assertions in tests.
- **Required Verification:** Widget tests at `320×568` with `2.0x` font scale + `androidTapTargetGuideline` + visual check on Android 15 physical device.
- **Acceptance Criteria:** Readable status bar icons in both themes on Android 15; ≥4.5:1 WCAG AA contrast; adaptive icon & branded splash on Android 12+; 0 overflow at 2.0x font scale.

---

## 7. Compatibility Improvements (P3–P4)

- **Issue IDs:** `AUD-032`, `AUD-035`
- **Approach:** Merge `res/drawable-v21` into `res/drawable` (0 Android Lint warnings), add iOS `Info.plist` privacy usage descriptions (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSFaceIDUsageDescription`) before iOS builds, track AGP 9 built-in Kotlin migration, and consider `connectivity_plus`.
- **Estimated Effort:** 0.5 day

---

## 8. Automated Test Improvements (P1)

### Fix 8.1 — Close Critical Coverage Blind Spots
- **Issue ID:** `AUD-015` | **Priority:** P1 — HIGH
- **Files Affected:** New test files under `test/features/`, `test/database/`, `test/infrastructure/`, `integration_test/`
- **Recommended Approach:** Add widget tests for `HistoryPage` / `SaleCorrectionPage` / `CostCorrectionPage` (currently 0%), mock-HTTP unit tests for `SupabaseCloudGateway` (currently 0%), incremental migration tests from `v2`–`v10 → v11/v12`, accessibility `ensureSemantics()` + `androidTapTargetGuideline` tests, and a smoke `integration_test/` suite for physical Android devices.
- **Dependencies:** None. | **Estimated Effort:** 2–3 days | **Side Effects:** None.
- **Required Verification:** `flutter test --coverage` showing ≥80% coverage on `history_page.dart` and `supabase_cloud_gateway.dart`.
- **Acceptance Criteria:** Zero critical business/network files at 0% coverage; all migration paths tested.

---

## 9. Code Cleanup & Maintainability (P2–P4)

- **Issue IDs:** `AUD-027`, `AUD-029`, `AUD-033`, `AUD-034`
- **Approach:** Default `AuthGate`/`Dashboard` to `UnavailableCloudGateway` (not `SimulatedCloudGateway`), enable `lint { checkReleaseBuilds = true; abortOnError = true }`, gate `debugPrint` with `kDebugMode`, replace `material_ui` with `package:flutter/material.dart`, move `sqlite3` to `dev_dependencies`, and incrementally split `LocalSales` (4,174 lines) into feature repositories.
- **Estimated Effort:** 0.5 day (quick hygiene) + 3–5 days (incremental repo decomposition post-launch).

---

## 10. Future Enhancements (Post-Launch / Pre-Day 60)

- **Issue ID:** `AUD-035`
- **Approach:** Integrate Google Play Billing (`in_app_purchase`) + server-side purchase verification Edge Function writing `paid_expires_at` well before Day 60 of public launch; add privacy-safe crash reporting; add adaptive tablet/foldable layouts; evaluate SQLCipher local DB encryption.
- **Estimated Effort:** 1–2 weeks

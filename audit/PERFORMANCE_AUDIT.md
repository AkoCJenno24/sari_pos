# Sari POS — Performance & Optimization Audit

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Measurement vs. Static Analysis Notice:** Bundle/APK sizes and build timings below are **measured values**. Runtime CPU/RAM/frame-time/battery telemetry on physical hardware was **not profiled** in this read-only audit pass and is clearly labeled as **Estimated / Static Observation** (see `UNVERIFIED_ITEMS.md`).

---

## 1. Measured Build & Package Size Metrics

| Artifact | Measured Size | Notes |
|---|---:|---|
| `build/app/outputs/bundle/release/app-release.aab` (2026-12-18) | **72.35 MB** | Built with R8 minification, resource shrinking, and 99.0% MaterialIcons tree-shaking (`1,645,184 B → 16,216 B`). Increased +2.06 MB from Dec 16 (70.29 MB) due to bundled offline `Inter` + `PlusJakartaSans` `.ttf` fonts. |
| `build/app/outputs/flutter-apk/app-release.apk` (2026-12-16) | **78.36 MB** | Universal multi-ABI release APK (`arm64-v8a`, `armeabi-v7a`, `x86_64`). |
| `build/app/outputs/flutter-apk/app-debug.apk` (2026-12-18) | **151.21 MB** | Unminified debug APK. |
| Debug symbols & ProGuard map inside AAB (`BUNDLE-METADATA/`) | **~31.5 MB** compressed | Stripped automatically by Google Play before delivery to user devices. |
| Estimated per-device `arm64-v8a` Play Store download | **~15–18 MB** | `libflutter.so` (5.23 MB) + `libapp.so` (3.07 MB) + `libbarhopper_v3.so` (2.01 MB) + `libsqlite3.so` (0.83 MB) + `classes.dex` (1.99 MB) + ML Kit models (~0.6 MB) + fonts (~2 MB). |
| Release AAB build time (`flutter build appbundle --release`) | **132.3s** | Incremental warm Gradle build on Windows 11. |
| Unit/Widget/DB test suite (`flutter test --coverage`, 154 tests) | **45s** | 154/154 passed. |

---

## 2. High-Impact Performance Bottlenecks (Static Observations)

### P1 — Continuous Unnecessary Full-DB Double Uploads on Idle Auto-Sync (`AUD-008`)
- **Location:** `lib/features/dashboard/dashboard.dart:274`, `lib/infrastructure/database/local_sales.dart:3659`, `lib/infrastructure/supabase/supabase_cloud_gateway.dart:318-385`.
- **Observation:** `Dashboard._triggerAutoSyncIfOnline()` passes `recordDailyPoint: true` unconditionally on every refresh/resume (>30s). `autoSyncIfEligible()` therefore never short-circuits when `hasPendingChanges == false`, and `uploadPremiumBackup()` uploads the **entire JSON snapshot twice** (`storagePath` + `dailyPath`).
- **Impact:** Severe mobile data waste, battery drain, main-isolate serialization jank, and unnecessary Supabase Storage bandwidth on Trial/Premium accounts.
- **Recommended Target:** 0 uploads when `hasPendingChanges == false` and today's PHT daily point already exists; single upload + server-side/storage copy or single-path reference when creating a daily point.

### P1 — Missing Index on `cost_revisions(part_id)` (`AUD-010`)
- **Location:** `lib/infrastructure/database/schema.drift:219-229`; `local_sales.dart:1881-1897, 2098-2106, 2230-2231, 2298-2314, 1393`.
- **Observation:** `cost_revisions` only has `UNIQUE(operation_id, part_id)`. Correlated subqueries `WHERE cr.part_id = c.id` run per `cost_parts` row across Dashboard, Reports, and Analytics, causing O(N×M) full table scans.
- **Recommended Target:** Add `CREATE INDEX cost_revisions_part ON cost_revisions(part_id)` in schema v12.

### P1 — Repeated Full-Table Ledger Scans on Every Dashboard Refresh (`AUD-010`)
- **Location:** `lib/infrastructure/database/local_sales.dart:91-148, 3809`; `lib/features/dashboard/dashboard.dart:204`.
- **Observation:** `listProducts()` scans all `stock_moves` (`_loadValuations`) and all `purchase_lines` (`_loadLatestPurchaseCosts`) with no limit. `Dashboard._refresh()` invokes `listProducts()` **twice** (directly in `_loadAccount()` and indirectly in `dailySummary()`), scanning both ledgers twice every time the user returns to Home.
- **Recommended Target:** Deduplicate product fetch per refresh and maintain materialized/incremental or single-query SQL aggregation (`GROUP BY product_id`).

### P1 — Unbounded `listFinancialHistory()` 14-Table `LEFT JOIN` (`AUD-010`)
- **Location:** `lib/infrastructure/database/local_sales.dart:2766-2920`.
- **Observation:** Fetches every operation in store history via a 14-table `LEFT JOIN` with no `LIMIT`/`OFFSET`, then deduplicates cartesian rows in Dart memory.
- **Impact:** Linearly degrades with store lifetime; after 6–12 months of daily sari-sari sales (10,000+ operations), opening History will cause multi-second freezes or OOM on low-RAM Android phones (2–3 GB RAM).
- **Recommended Target:** Keyset pagination (`WHERE o.seq < ? ORDER BY o.seq DESC LIMIT 50`) and targeted detail queries on tap.

### P1 — 4–5× Main-Isolate Memory Amplification on Cloud Backup (`AUD-010`)
- **Location:** `lib/infrastructure/database/local_sales.dart:3582-3616`; `lib/infrastructure/supabase/supabase_cloud_gateway.dart:590-595`.
- **Observation:** `_exportSnapshot()` loads all 22 tables into Dart `Map`/`List` objects, `jsonEncode`s twice (canonical hash + payload string), and `SupabaseCloudGateway` immediately `jsonDecode`s and re-hashes the entire payload again on the UI isolate before UTF-8 encoding.
- **Impact:** 4–5× RAM spike, UI frame drops during sync, and risk of hitting the 10 MB Supabase Storage bucket cap (`20261215000001_sari_pos_cloud_schema.sql:106`).
- **Recommended Target:** Offload canonical serialization/hashing to `Isolate.run`, eliminate redundant decode/re-hash in gateway, and consider gzip compression before upload (schema/format v2).

---

## 3. Medium & Low Performance Observations

| Severity | Issue | Location | Recommended Target |
|---|---|---|---|
| **P2** (`AUD-020`) | Missing SQLite `PRAGMA journal_mode = WAL` and `PRAGMA busy_timeout = 5000`; missing secondary indexes on `return_lines`, `returns`, `stock_moves(operation_id)`, `debt_entries(operation_id)`, `price_changes(operation_id)`, `operations(kind, seq)` | `database.dart:634-638`, `open_native.dart:16`, `schema.drift` | Enable WAL + 5s busy timeout; add indexes in schema v12 |
| **P2** (`AUD-026`) | 10-second `Timer.periodic` DNS connectivity poll continues running when app is backgrounded | `dashboard.dart:81-93` | Pause timer on `AppLifecycleState.paused`/`hidden`, resume on `resumed` |
| **P2** (`AUD-010`) | Unbounded secondary queries (`listStockAdjustments`, `listDigitalRefunds`, `listExpenses`, `listOwnerMoves`, `listUnknownCostParts`) and Dart-side filtering; N+1 loop in `applyCostRevision` (`local_sales.dart:1443-1475`); full catalog/customer table loads for single-row lookups | `local_sales.dart` | Push `WHERE` filters and `LIMIT` into SQL; add `getProductById` / `getCustomerById` queries |
| **P3** (`AUD-028`) | Eager non-virtualized `ListView(children: [...])` in `Selection` (`selection.dart:194`) and `ExpensesPage` (`expenses_page.dart:98`) | `selection.dart:194`, `expenses_page.dart:98` | Use `SliverList.builder` / `ListView.builder` |
| **P3** (`AUD-028`) | Synchronous `file.existsSync()` inside `build()` and uncached full-res `Image.file` decoding for small thumbnails | `product_photo_image_native.dart:5-15` | Remove `existsSync()` (use `errorBuilder`) and pass `cacheWidth: 160` |

---

## 4. Recommended Performance Targets (For Physical Device Profiling)

| Metric | Target (Mid/Low-End Android, e.g., itel S688LN) | Current Status |
|---|---|---|
| Cold start to first interactive frame | < 1,500 ms | **NOT MEASURED** (needs `flutter run --profile` / DevTools) |
| Dashboard refresh (1,000 products, 10,000 sales) | < 250 ms | **NOT MEASURED** (static risk: High) |
| Checkout tap-to-receipt save | < 150 ms | **NOT MEASURED** (single write-locked transaction; expected fast) |
| Frame rendering during catalog scroll | ≥ 60 fps (< 16.6 ms/frame, < 1% janky frames) | **NOT MEASURED** |
| Peak RAM during cloud backup (5,000 sales) | < 150 MB | **NOT MEASURED** (static risk: High due to 4–5× JSON amplification) |

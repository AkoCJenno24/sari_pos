# Sari POS — Automated Test Coverage Report

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Command Executed:** `flutter test --coverage --reporter compact`  
**Result:** **154 / 154 tests PASSED (100% pass rate)** in 45s across 17 test files (`TEST_EXIT=0`).

---

## 1. Measured LCOV Line Coverage (`coverage/lcov.info`)

> **Important Distinction:** Do not confuse **Test Pass Rate (100%)** with **Verification Coverage**. Line coverage is measured directly from `coverage/lcov.info` generated during this audit.

| Scope | Lines Hit | Lines Found | Line Coverage |
|---|---:|---:|---:|
| **Total Codebase (including generated `database.g.dart`)** | 11,017 | 21,403 | **51.47%** |
| **Hand-Written Code Only (excluding `database.g.dart`)** | 10,020 | 12,881 | **77.79%** |
| Generated Drift Code (`database.g.dart`) | 997 | 8,522 | **11.70%** |

---

## 2. Lowest-Coverage Files (Critical Blind Spots)

| File | Hit | Found | Missed | Coverage | Risk Assessment |
|---|---:|---:|---:|---:|---|
| `lib/features/history/presentation/history_page.dart` | 0 | 336 | 336 | **0.0%** | **CRITICAL GAP** — Entire Void Sale, Return Items, and Cost Correction UI has zero automated tests (`AUD-015`). |
| `lib/infrastructure/supabase/supabase_cloud_gateway.dart` | 0 | 299 | 299 | **0.0%** | **CRITICAL GAP** — Live Supabase Auth/PostgREST/Storage/Edge Function adapter & error mapping untested (`AUD-015`, `AUD-018`). |
| `lib/features/catalog/application/product_photo_picker_native.dart` | 0 | 25 | 25 | **0.0%** | Native camera/gallery file picker untested. |
| `lib/features/security/application/native_biometric_authenticator.dart` | 0 | 12 | 12 | **0.0%** | Native `local_auth` wrapper untested. |
| `lib/features/catalog/application/product_photo_picker.dart` | 0 | 6 | 6 | **0.0%** | Picker facade untested. |
| `lib/infrastructure/database/open_native.dart` | 0 | 6 | 6 | **0.0%** | Native SQLite file opener untested. |
| `lib/infrastructure/supabase/supabase_config.dart` | 0 | 1 | 1 | **0.0%** | Config helper untested. |
| `lib/features/catalog/application/native_barcode_scanner.dart` | 2 | 57 | 55 | **3.5%** | Native ML Kit camera scanner page & torch toggle untested. |
| `lib/features/reports/application/report_exporter.dart` | 1 | 26 | 25 | **3.8%** | Native `share_plus` file export wrapper untested. |
| `lib/core/theme_prefs_native.dart` | 4 | 25 | 21 | **16.0%** | Theme persistence file I/O mostly untested. |
| `lib/core/connectivity_native.dart` | 2 | 5 | 3 | **40.0%** | DNS connectivity probe partially covered. |
| `lib/features/cloud/presentation/cloud_backup_page.dart` | 163 | 319 | 156 | **51.1%** | Cloud restore/error paths partially covered. |
| `lib/features/history/domain/phase3_extensions.dart` | 19 | 36 | 17 | **52.8%** | Phase 3 domain edge cases partially covered. |
| `lib/features/analytics/presentation/analytics_charts.dart` | 127 | 213 | 86 | **59.6%** | Chart tap & empty/edge states partially covered. |
| `lib/features/catalog/presentation/edit_product_page.dart` | 157 | 263 | 106 | **59.7%** | Photo/validation/error paths partially covered. |
| `lib/features/catalog/presentation/receive_stock_page.dart` | 169 | 280 | 111 | **60.4%** | Price warning & multi-line edit paths partially covered. |

**Strong Coverage Areas:**
- `lib/infrastructure/database/local_sales.dart`: **1,881 / 2,059 (91.4%)** — strong SQLite transaction & domain coverage (though missed `AUD-001` return-vs-profit and `AUD-007` untracked-return bugs).
- Pure Dart domain calculators (`money.dart`, `sale.dart`, `inventory_cost.dart`, `plan_entitlements.dart`, `password_policy.dart`, `photo_crop.dart`, `product_category.dart`) are well tested.

---

## 3. Existing Test Suite Inventory (17 Files, 154 Test Cases)

| Test File | Lines | Scope |
|---|---:|---|
| `test/core/money_test.dart` | 55 | Centavo parsing, formatting, max bounds |
| `test/database/local_sales_test.dart` | 3,953 | Drift/SQLite sales, stock, utang, expenses, cash drawer, 8 reports, analytics, backup/restore, `v1→v11` migration, rollback |
| `test/features/analytics_test.dart` | 115 | Analytics trend, payment mix, category & margin math |
| `test/features/cash_and_expenses_test.dart` | 59 | Expense & cash drawer domain validation |
| `test/features/checkout_test.dart` | 134 | Cart, tender, change, split utang, idempotent lock |
| `test/features/customer_test.dart` | 132 | Utang balance & credit limit validation |
| `test/features/inventory_cost_test.dart` | 112 | Moving average cost & cost-increase warning logic |
| `test/features/password_policy_test.dart` | 44 | Email & registration password policy/strength |
| `test/features/photo_crop_test.dart` | 122 | 1:1 crop matrix clamping & zoom math |
| `test/features/plan_and_cloud_test.dart` | 239 | Trial, 7-day offline grace, 30-day transition & cloud domain |
| `test/features/product_category_test.dart` | 44 | Category normalization & palette |
| `test/features/product_test.dart` | 202 | Product/unit/barcode validation |
| `test/features/reports_test.dart` | 130 | Report date presets, free-plan cutoff, CSV/PDF generation |
| `test/features/security_and_corrections_test.dart` | 44 | PIN hashing & debt-first return settlement |
| `test/features/stock_adjustment_test.dart` | 95 | Loss & count adjustment validation |
| `test/ui_audit_test.dart` | 216 | Bottom nav, dark mode tokens, void+return, `UnavailableCloudGateway` |
| `test/widget_test.dart` | 3,800 | End-to-end widget flows on small phone viewports (`320×568`–`360×740`) + 1 Filipino 1.6x font-scale checkout test |

---

## 4. Test Categories Missing Entirely

| Category | Status | Gap & Priority |
|---|---|---|
| **Integration Tests (`integration_test/`)** | **MISSING (0 tests)** | No on-device E2E Flutter integration tests. |
| **Android Instrumentation / JUnit (`android/app/src/androidTest/`)** | **MISSING (0 tests)** | No native Android lifecycle, biometric, or permission tests. |
| **Accessibility / Semantics Tests** | **MISSING (0 tests)** | Zero `ensureSemantics()`, `androidTapTargetGuideline`, `labeledTapTargetGuideline`, or `textContrastGuideline` checks. |
| **API Contract / HTTP Error Tests** | **MISSING (0 tests)** | `SupabaseCloudGateway` has 0 tests for HTTP 400/401/403/404/409/413/429/500/503, timeouts, malformed JSON, or `FunctionException`. |
| **Incremental Schema Migrations (`v2`–`v10 → v11`)** | **PARTIAL** | Only `v1 → v11` is tested (`local_sales_test.dart:307`); `v2` through `v10` upgrades are untested. |
| **Performance / Large-Dataset Benchmarks** | **MISSING (0 tests)** | No stress tests with 1,000+ products / 10,000+ sales. |
| **Landscape / Tablet / 2.0x Font Scale Tests** | **MISSING (0 tests)** | Only 1.6x checkout is tested; no landscape or 2.0x tests on Dashboard, BottomAppBar, or Dialogs. |

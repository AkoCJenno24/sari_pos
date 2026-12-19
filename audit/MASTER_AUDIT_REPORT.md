# Sari POS — Master Android Application Audit & Production Readiness Report

**Application:** Sari POS (`ph.saripos.app`, version `1.0.0+1`)  
**Technology Stack:** Flutter `3.47.6` / Dart `3.13.5` · Drift `2.36.0` + SQLite (schema v11) · Supabase (`supabase_flutter 2.18.5`, Auth + PostgREST + Storage + Deno Edge Functions) · Android (`minSdk=24`, `compileSdk=36`, `targetSdk=36`, AGP `9.3.1`, Gradle `9.5.0`)  
**Audit Date:** 2026-12-18  
**Audit Mode:** Read-only on application source (`lib/`, `android/`, `supabase/`, `test/` untouched); full static inspection + `flutter analyze` + `flutter test --coverage` + Gradle `:app:lintDebug` + `flutter build appbundle --release` + AAB ELF64 16 KB alignment check + official Google Play policy verification.

---

## 1. Executive Summary & Final Release Recommendation

### Final Release Recommendation: **RED — NOT READY FOR RELEASE**

Sari POS has a strong offline-first foundation: clean integer-centavo money arithmetic, idempotent write-locked checkout transactions, solid Supabase RLS + server-side entitlement triggers, `targetSdk=36`, verified 16 KB ELF alignment on all 8 `arm64-v8a` native libraries, 0 `flutter analyze` issues, and 154/154 passing automated tests.

However, **it is NOT ready for public Google Play release** due to **3 P0 Critical release blockers** and **12 P1 High-severity defects**:

1. **Critical Financial Reporting Bug (`AUD-001`, P0):** Returned items are subtracted from `salesTotal` and `cashSales`, but **never subtracted from `knownCogs`, `knownGrossProfit`, `unknownCostSales`, `productSales`, or Analytics**. Selling an item for ₱100 (cost ₱70) and returning it reports **₱0.00 sales** and **+₱30.00 gross profit**.
2. **Missing Release Signing Keystore (`AUD-002`, P0):** `android/key.properties` does not exist and `build.gradle.kts` silently falls back to debug signing for release builds.
3. **Google Play Legal & Account Deletion Policy Blockers (`AUD-003`, P0):** `docs/PRIVACY_POLICY.md` and `docs/TERMS_OF_SERVICE.md` still contain placeholder contact instructions (`*(replace with your real support email before publishing)*`), are not hosted at live HTTPS URLs (including the mandatory Web Account Deletion URL), and falsely state the camera is never used to save photos (contradicting the product photo feature).
4. **High-Severity Security, Data Integrity & Performance Defects (P1):**
   - `android:allowBackup` defaults to `true` (`AUD-004`).
   - Owner Lock PIN uses single unslowed SHA-256 with zero brute-force lockout (`AUD-005`).
   - Sign-Out & Account Deletion leave all 22 local SQLite store tables and `product_photos/` on disk, and miss `rec_ack_seq`/`rec_generation` (`AUD-006`).
   - Resalable return of an untracked product corrupts `stock_moves` (`AUD-007`).
   - Idle Dashboard auto-sync passes `recordDailyPoint: true` unconditionally, uploading the full DB snapshot **twice** every >30s even with 0 pending changes (`AUD-008`).
   - 4 implemented POS-032/033/035 features (`correctExpense`, digital refund settlement, customer delete/archive/restore, `restoreProduct`) have zero UI entry points (`AUD-009`).
   - Missing `cost_revisions(part_id)` index, repeated full-table ledger scans, unbounded 14-table `listFinancialHistory()`, and 4–5× main-isolate backup memory amplification (`AUD-010`).
   - Unvalidated JSON column names interpolated into SQL `INSERT` in `restoreFromPayload()` (`AUD-011`).
   - Missing Android 15 edge-to-edge `SystemUiOverlayStyle` and dark-mode WCAG AA contrast failures (`2.54:1` / `2.75:1`) (`AUD-012`).
   - Unguarded async `initState` loads across 7 screens, zero process-death state restoration, and missing `PopScope` on dirty forms (`AUD-013`).
   - Missing Android Adaptive Icon and Android 12+ SplashScreen styling (`AUD-014`).
   - 0% automated test coverage on `history_page.dart` (336 lines) and `supabase_cloud_gateway.dart` (299 lines), plus untested `v2`–`v10` DB migrations (`AUD-015`).

---

## 2. Final Quality Dashboard (Phase 19)

### A. Feature & Test Execution Metrics

| Metric | Count / Value | Notes |
|---|---:|---|
| **Total Features Discovered** | **34** | 30 applicable implemented + 1 blocked/deferred (`F-33` Billing) + 3 N/A (`F-30`–`F-32`) |
| **Features Fully Verified (`PASS`)** | **3** | `F-03` Onboarding, `F-07` Quick Sale, `F-09` Receipt |
| **Features Partially Verified (`PARTIAL`)** | **15** | Core paths pass; defects or unverified native runtime remain |
| **Failed Features (`FAIL`)** | **11** | Confirmed P0/P1 defects or missing UI wiring |
| **Blocked Features (`BLOCKED`)** | **1** | `F-33` Google Play Billing (intentionally deferred pre-Day 60) |
| **Untested Features (`NOT TESTED`)** | **1** | `F-13` Native Camera Barcode Scanner |
| **Not Applicable (`NOT APPLICABLE`)** | **3** | Push notifications/BG services, Deep links/Widgets, Multi-user roles |
| **Automated Test Cases Executed** | **154** | Across 17 test files (`flutter test --coverage`) |
| **Automated Test Cases Passed** | **154 (100.0%)** | **Test Pass Rate = 100.0%** |
| **Automated Test Cases Failed** | **0 (0.0%)** | |
| **Measured LCOV Line Coverage (Total)** | **51.47%** | 11,017 / 21,403 lines (includes generated `database.g.dart`) |
| **Measured LCOV Line Coverage (Hand-Written)** | **77.79%** | 10,020 / 12,881 lines (excluding `database.g.dart`) |
| **Feature Full-Verification Coverage** | **9.7%** (3 / 31) | Only 3 of 31 applicable/blocked features fully verified with 0 defects |
| **Total P0 — CRITICAL Issues** | **3** | `AUD-001`, `AUD-002`, `AUD-003` |
| **Total P1 — HIGH Issues** | **12** | `AUD-004` through `AUD-015` |
| **Total P2 — MEDIUM Issues** | **12** | `AUD-016` through `AUD-027` |
| **Total P3 — LOW Issues** | **5** | `AUD-028` through `AUD-032` |
| **Total P4 — IMPROVEMENT Recommendations** | **3** | `AUD-033`, `AUD-034`, `AUD-035` |

---

### B. Evidence-Based Domain Assessment & Weighted Readiness Score

> **Scoring Methodology:** Each of the 12 domains is scored `0–100` based strictly on verified evidence, penalized for P0/P1/P2 defects AND capped when critical runtime checks remain unverified (`UNVERIFIED_ITEMS.md`). No domain with unverified runtime behavior receives >80.
>
> **Weights:** Functionality (15%), Security (15%), Data Integrity (15%), Stability (10%), Google Play Readiness (10%), Automated Testing (10%), UI/UX (5%), Performance (5%), Compatibility (5%), Accessibility (4%), Architecture (3%), Code Quality (3%) = **100%**.

| Domain | Weight | Score (/100) | Weighted | Evidence Basis & Key Drivers | Unverified Areas Capping Score |
|---|---:|---:|---:|---|---|
| **Architecture** | 3% | **64** | 1.92 | Clean pure-Dart domain layer; penalized for 4,174-line `LocalSales` God class, 64-method `StoreWorkspace`, >1k-line UI files (`AUD-033`), `material_ui` dep (`AUD-034`), `SimulatedCloudGateway` fallback (`AUD-027`). | — |
| **Code Quality** | 3% | **78** | 2.34 | 0 `flutter analyze` issues, 0 `TODO`/`FIXME`, clean formatting, 0 Android Lint errors; minor Gradle deprecations & duplicated SQL/widgets. | — |
| **Functionality** | 15% | **55** | 8.25 | Rich offline POS feature set; heavily penalized by `AUD-001` (P0 returns vs profit), `AUD-009` (4 unwired POS-032/033/035 UI flows), `AUD-023` (5 edge-case mismatches). | Native camera scanner, biometric, share sheet, live cloud E2E (`UNV-05`–`09`). |
| **Stability** | 10% | **60** | 6.00 | Clean controller disposal, checkout `PopScope` & idempotency; penalized by 7 unguarded `initState` loads, 0 state restoration, missing `PopScope` on forms (`AUD-013`), unpaused BG timer & missing dialog locks (`AUD-026`). | Process death & low-storage device tests (`UNV-13`). |
| **Security** | 15% | **42** | 6.30 | Strong Supabase RLS & entitlement trigger, minimal permissions; heavily penalized by `allowBackup=true` (`AUD-004`), weak SHA-256 PIN + no rate limit (`AUD-005`), logout data retention (`AUD-006`), SQLi in restore (`AUD-011`), Edge Function gaps (`AUD-017`). | Live Supabase Auth/Storage & biometric runtime (`UNV-03`, `UNV-06`, `UNV-09`). |
| **Performance** | 5% | **50** | 2.50 | Clean 15–18 MB per-ABI Play download & 99% icon tree-shaking; penalized by idle double full-DB auto-sync (`AUD-008`), missing `cost_revisions(part_id)` index, unbounded 14-table history join, 4–5× backup RAM (`AUD-010`). | On-device CPU/RAM/FPS/startup profiling (`UNV-10`). |
| **UI/UX** | 5% | **66** | 3.30 | Cohesive typography/theme, small-screen checkout polish; penalized by Android 15 `SystemUiOverlayStyle` gap & dark contrast fails (`AUD-012`), unscrollable input dialogs & fixed-height font-scale overflow risks (`AUD-024`), legacy icon/splash (`AUD-014`). | Live visual inspection on physical device & landscape (`UNV-11`, `UNV-12`). |
| **Data Integrity** | 15% | **58** | 8.70 | Integer centavos, `BigInt` cost allocation, atomic transactions, `PRAGMA foreign_keys=ON`; heavily penalized by `AUD-001` (returns profit), `AUD-007` (untracked return `stock_moves`), `AUD-006` (logout wipe), `AUD-019` (sync race), `AUD-020` (no WAL), `AUD-022` (lost categories/UTC dayKey). | `v2`–`v10` schema upgrades (`UNV-14`). |
| **Compatibility** | 5% | **68** | 3.40 | `targetSdk=36`, `minSdk=24`, **100% 16 KB ELF alignment** on all 8 `arm64-v8a` `.so` libs; penalized by Android 15 edge-to-edge overlay gap (`AUD-012`), missing adaptive icon & Android 12+ splash (`AUD-014`), iOS `Info.plist` keys (`AUD-032`). | Multi-API emulator/device matrix API 24–36 & tablets (`UNV-11`). |
| **Accessibility** | 4% | **38** | 1.52 | Bilingual EN/FIL toggle exists; heavily penalized by near-absent `Semantics`, 28–44dp touch targets, WCAG AA contrast fails (`AUD-012`, `AUD-025`), untranslated raw enum codes in `history_page.dart`, 0 accessibility tests. | Live TalkBack & 2.0x font scale walkthrough (`UNV-12`). |
| **Automated Testing** | 10% | **66** | 6.60 | 154/154 passing tests, 91.4% coverage on `local_sales.dart`, 77.79% hand-written line coverage; penalized by **0%** on `history_page.dart` (336 lines) and `supabase_cloud_gateway.dart` (299 lines), missing `v2`–`v10` migrations, 0 integration/accessibility tests (`AUD-015`). | `integration_test/` & `connectedAndroidTest` (`UNV-05`–`09`). |
| **Google Play Readiness** | 10% | **35** | 3.50 | `ph.saripos.app`, `targetSdk=36`, 16 KB `.so` alignment, R8 AAB builds cleanly (72.35 MB), no ad SDKs; blocked by missing keystore (`AUD-002`), placeholder/unhosted Privacy Policy, Terms & Web Deletion URL (`AUD-003`), `allowBackup=true` (`AUD-004`), adaptive icon/splash (`AUD-014`). | Play Console Data Safety, Content Rating & Supabase SMTP (`UNV-01`–`04`). |
| **OVERALL WEIGHTED SCORE** | **100%** | — | **54.3 / 100** | **Not Ready for Release (`RED`)** | Significant runtime & Play Console verification still pending. |

---

## 3. Audit Artifact Index (All 12 Reports in `audit/`)

1. [MASTER_AUDIT_REPORT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/MASTER_AUDIT_REPORT.md) — Executive summary, weighted Quality Dashboard, and `RED` release recommendation.
2. [FEATURE_VERIFICATION_MATRIX.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/FEATURE_VERIFICATION_MATRIX.md) — Complete 34-feature inventory and verification status matrix.
3. [BUG_REPORT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/BUG_REPORT.md) — Detailed technical report for all 35 issues (`AUD-001`–`AUD-035`) with file/line citations, repro steps, root causes, and fix guidance.
4. [SECURITY_AUDIT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/SECURITY_AUDIT.md) — OWASP MASVS v2 defensive security, Supabase RLS, Edge Function, and privacy review.
5. [PERFORMANCE_AUDIT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/PERFORMANCE_AUDIT.md) — Measured AAB/APK breakdown, static query/memory/sync bottlenecks, and profiling targets.
6. [UI_UX_AUDIT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/UI_UX_AUDIT.md) — Visual/theme contrast, Android 15 edge-to-edge, font scaling, accessibility, and localization audit.
7. [TEST_COVERAGE_REPORT.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/TEST_COVERAGE_REPORT.md) — Exact LCOV line coverage (51.47% total / 77.79% hand-written) and critical blind spots.
8. [PLAY_STORE_READINESS.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/PLAY_STORE_READINESS.md) — Official Google Play policy & Android 16 / 16 KB page-size compliance review (dated 2026-12-18).
9. [PRIORITIZED_FIX_PLAN.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/PRIORITIZED_FIX_PLAN.md) — 10-category phased remediation roadmap with effort, risks, and acceptance criteria.
10. [TEST_EXECUTION_LOG.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/TEST_EXECUTION_LOG.md) — Chronological record of all 14 commands executed, exit codes, and outputs.
11. [REGRESSION_TEST_PLAN.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/REGRESSION_TEST_PLAN.md) — Repeatable automated & physical-device release gate checklist.
12. [UNVERIFIED_ITEMS.md](file:///c:/Users/Jenno/Desktop/sari_pos/audit/UNVERIFIED_ITEMS.md) — Complete register of all 14 blocked or runtime-untested items (`UNV-01`–`UNV-14`).

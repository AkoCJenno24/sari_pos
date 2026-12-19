# Sari POS — Regression Test Plan

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Purpose:** Repeatable automated + physical-device regression checklist to execute before every release candidate and Google Play Internal/Production rollout.

---

## 1. Automated Gate (Must Pass 100% Before Any Release Build)

1. `dart format --output=none --set-exit-if-changed lib test`
2. `flutter analyze` → **0 issues**
3. `flutter test --coverage` → **100% pass**, with coverage checks on:
   - `lib/features/history/presentation/history_page.dart` (target ≥80%)
   - `lib/infrastructure/supabase/supabase_cloud_gateway.dart` (target ≥75%)
   - `lib/infrastructure/database/local_sales.dart` (target ≥90%)
4. `.\gradlew.bat :app:lintRelease` → **0 errors**
5. `flutter build appbundle --release` → Signed with release upload keystore (verify via `jarsigner -verify`), verify ELF 16 KB alignment on all `arm64-v8a/*.so`.

---

## 2. Critical Business Logic Regression Scenarios (SQLite + UI)

| ID | Scenario | Expected Result | Covers |
|---|---|---|---|
| **REG-01** | **Cash Sale + Full & Partial Returns (Known & Unknown Cost)** | Sell 2 pcs @ ₱100 (cost ₱70) → return 1 pc → Net sales ₱100, known COGS ₱70, gross profit ₱30, Product Sales qty 1. Return 2nd pc → Net sales ₱0, COGS ₱0, gross profit ₱0, Product Sales qty 0. | `AUD-001` |
| **REG-02** | **Resalable Return of Untracked Product** | Sell 2 untracked items → return 1 resalable → `stock_moves` count remains 0. | `AUD-007` |
| **REG-03** | **Idempotent Double-Tap Checkout & Shortage Update** | Rapid double-tap on Confirm Sale produces 1 receipt; rapid double-tap on `confirm-update-stock` produces 1 stock adjustment. | `AUD-026`, `POS-002` |
| **REG-04** | **Moving Average Cost & Opening Unit Cost** | Add tracked product with opening stock 4 @ ₱10 → reload app → receive 6 @ ₱15 → price-increase warning triggers; moving average = ₱13; 12 pcs @ 10,000 centavos exhausts exactly 10,000 centavos at 0 stock. | `AUD-023`, `POS-009` |
| **REG-05** | **Utang Credit Limit, Split Payment, Overpayment & Debt-First Return** | Split Cash/GCash/Maya + Utang allowed; Cash+GCash rejected; ₱500 utang → ₱200 paid → ₱80 new utang → ₱400 return clears ₱380 debt + ₱20 refund; digital overpayment refund settled once. | `POS-011`, `POS-022`, `POS-033` |
| **REG-06** | **Free-Plan Report Cutoff & Offline Export** | Free account on Jan 15, 2027 includes Dec 1, 2026 – Jan 15, 2027 only in UI, CSV, and PDF; Nov 30 excluded; missing-cost warning preserved in both exports. | `POS-020` |
| **REG-07** | **POS-032 / POS-033 / POS-035 UI Completeness** | Archive & restore product from UI; delete/archive/restore customer from UI; settle digital overpayment refund from UI; correct expense with mandatory reason from UI. | `AUD-009` |
| **REG-08** | **Schema Migrations (`v1`..`v11 → v12`)** | Upgrade real snapshot DBs from every prior schema version; `PRAGMA foreign_key_check` returns 0 rows; existing sales/balances intact. | `AUD-015`, `AUD-031` |

---

## 3. Security, Privacy & Cloud Sync Regression Scenarios

| ID | Scenario | Expected Result | Covers |
|---|---|---|---|
| **REG-09** | **Sign-Out & Account Deletion Local Wipe** | Account A creates products/photos/sales → signs out → Account B logs in (no cloud backup) → 0 products, 0 sales, 0 customers, 0 photos, 0 `rec_*` keys from Account A. | `AUD-006`, `AUD-021` |
| **REG-10** | **Owner Lock Hardening** | 5 wrong PINs trigger persistent cooldown across restart; background + resume re-locks app; disabling/changing PIN requires current PIN or biometric; legacy SHA-256 PIN transparently migrates to PBKDF2. | `AUD-005`, `AUD-016` |
| **REG-11** | **Tampered Snapshot SQL Injection Rejection** | Crafted JSON snapshot with SQL in column key + recomputed SHA-256 is rejected with `BackupConflict.invalidSnapshot`; DB untouched. | `AUD-011` |
| **REG-12** | **Idle Auto-Sync & Concurrency Mutex** | Idle Dashboard refresh (>30s) performs 0 cloud uploads; concurrent `backupNow` + `autoSyncIfEligible` serialize without `rec_ack_seq` regression; custom categories/colors survive restore. | `AUD-008`, `AUD-019`, `AUD-022` |
| **REG-13** | **HTTP Error & Timeout Resilience** | Mocked 400/401/403/404/409/413/429/500/503 + socket timeout on `SupabaseCloudGateway` map to clear user-facing errors without infinite spinners. | `AUD-018` |
| **REG-14** | **Backup Extraction Blocked** | `android:allowBackup="false"` in merged release manifest; `adb backup` refused. | `AUD-004` |

---

## 4. Physical Android Device Regression Checklist (Mandatory Before Play Rollout)

Execute on at least 2 physical devices (e.g., `itel S688LN` Android 15 + an Android 10–13 mid/low-end phone):
1. **Fresh Install & Cold Start:** Verify adaptive icon (circle/squircle/themed), Android 12+ branded splash screen, no crash, empty store.
2. **Airplane Mode Offline Selling:** Complete cash sale, force close, reopen → receipt & dashboard KPIs persist identically.
3. **Android 15 Edge-to-Edge & Theme Toggle:** Toggle Light/Dark mode opposite to OS theme → status bar & nav bar icons remain crisp and readable on every screen.
4. **Native Hardware Integrations:**
   - Camera barcode scanner (scan EAN-13/QR, toggle torch, deny permission → manual fallback).
   - Product photo Camera + Gallery pick → move/zoom crop → save → replace photo → verify old file removed.
   - Biometric Owner Lock unlock + PIN fallback.
   - Offline CSV & PDF report export → native Android share sheet opens with readable file.
5. **Accessibility & Font Scale:** Enable 2.0x system font size + TalkBack → verify Dashboard, BottomAppBar, Checkout, Inventory, and Delete/Edit dialogs have zero overflow and meaningful spoken labels.
6. **Lifecycle & Process Death:** Enable "Don't keep activities" / kill background process while mid-checkout and mid-`ReceiveStockPage` → verify safe recovery and `PopScope` discard warnings.
7. **Disposable Test Account Cloud Flow:** Online register → email confirm → onboarding → offline sale → reconnect → auto-sync → restore on second device → password reset email → delete account → verify Storage & DB purged.

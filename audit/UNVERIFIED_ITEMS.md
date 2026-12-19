# Sari POS — Unverified, Blocked & Not-Tested Items

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Rule Followed:** No untested item has been marked as PASS. Every check that could not be executed in this read-only audit pass is transparently documented below with its exact status, reason, and required verification method.

---

## 1. Blocked Items (Requires Owner Credentials, Play Console, or External Setup)

| ID | Area | Status | Why Blocked | How to Unblock & Verify |
|---|---|---|---|---|
| **UNV-01** | Release Keystore Signing & Play App Signing (`AUD-002`) | **BLOCKED** | `android/key.properties` and `upload-keystore.jks` do not exist in workspace. | Owner generates keystore, configures `key.properties`, builds signed AAB, and verifies with `jarsigner -verify`. |
| **UNV-02** | Google Play Console Declarations (Data Safety, Content Rating, Store Listing, Web Deletion URL) (`AUD-003`) | **BLOCKED** | Requires owner's Google Play Console access and hosted HTTPS legal/deletion URLs. | Host Privacy Policy, Terms, and Web Deletion page; complete Play Console App Content forms. |
| **UNV-03** | Supabase Dashboard Settings (Custom SMTP & Leaked Password Protection) | **BLOCKED** | Requires owner's Supabase Dashboard access; not inspectable via local repository files (live production project was intentionally not mutated). | Owner enables Custom SMTP + Leaked Password Protection in Supabase Auth settings and tests password reset email delivery. |
| **UNV-04** | Google Play Billing / Subscription Purchase Flow (`F-33`, `AUD-035`) | **BLOCKED** | Not yet implemented (intentionally deferred for Free + 60-day trial launch). | Implement `in_app_purchase` + receipt-verification Edge Function and test in Play Billing sandbox before Day 60. |

---

## 2. Not Tested at Runtime in This Read-Only Audit Pass

To strictly obey Phase 0 rules (*"Do not access production user data"*, *"Do not modify existing user work"*, *"Do not install/overwrite app state on production/personal devices without disposable test accounts"*), the following runtime/device checks were **NOT executed** in this pass:

| ID | Area | Status | Reason | Required Verification |
|---|---|---|---|---|
| **UNV-05** | Native Camera Barcode Scanner (`F-13`, `native_barcode_scanner.dart`) | **NOT TESTED** | Hardware camera runtime not driven on physical device; only 3.5% automated line coverage. | Manual QA on physical Android device (scan barcode, torch on/off, flashless device, denied camera permission). |
| **UNV-06** | Native Biometric Unlock (`F-23`, `native_biometric_authenticator.dart`) | **NOT TESTED** | Requires enrolled fingerprint/face on physical device; 0% automated coverage. | Manual QA on `itel S688LN` (biometric success, cancel, hardware unavailable, PIN fallback). |
| **UNV-07** | Native OS Share Sheet for CSV/PDF (`F-20`, `report_exporter.dart`) | **NOT TESTED** | Requires Android OS share intent UI; 3.8% automated coverage. | Manual QA exporting CSV & PDF in airplane mode and opening in viewer/WhatsApp/Files. |
| **UNV-08** | Native Camera/Gallery Photo Picker (`F-11`, `product_photo_picker_native.dart`) | **NOT TESTED** | Requires Android Photo Picker / Camera intent; 0% automated coverage. | Manual QA capturing & cropping product photo on Android 15. |
| **UNV-09** | Live Supabase Auth / Storage / `delete-account` E2E | **NOT TESTED** | Live production project `sari-pos` not probed/mutated; `supabase_cloud_gateway.dart` has 0% automated tests. | Add mocked HTTP unit tests + run disposable test account E2E in staging/Play Internal Testing. |
| **UNV-10** | Physical Device Performance Profiling (Cold Start, FPS, RAM, Battery) | **NOT TESTED** | No `flutter run --profile` / DevTools trace or large-dataset (10k sales) stress test executed. | Profile on `itel S688LN` and a low-end 2–3 GB RAM phone with seeded 1,000 products / 10,000 sales. |
| **UNV-11** | Multi-Device & Android Version Compatibility Matrix (API 24–36) | **NOT TESTED** | Only 1 physical device connected (`itel S688LN`, Android 15 / API 35); no emulators for API 24, 29, 31, 33, 36 or tablets/foldables were launched. | Test release AAB on Android 7 (API 24), Android 12 (API 31), Android 15 (API 35), Android 16 (API 36) emulator/devices + small 320dp & tablet screens. |
| **UNV-12** | Live TalkBack Screen Reader & 2.0x System Font Visual Check | **NOT TESTED** | Static accessibility review only; no live TalkBack traversal or screenshot capture performed. | Enable TalkBack & 2.0x font scale on physical Android 15 device and walk all 10 feature modules. |
| **UNV-13** | Process Death & Low-Storage / Battery-Saver Stress Tests | **NOT TESTED** | Static lifecycle review confirmed 0 `restorationScopeId` usage; runtime OS kill not simulated. | Test via `adb shell am kill ph.saripos.app` while app is backgrounded mid-checkout and mid-stock-receipt. |
| **UNV-14** | Incremental DB Migrations from `v2` through `v10` | **NOT TESTED** | `local_sales_test.dart` only exercises `v1 → v11`; `v2..v10 → v11` have 0 automated tests. | Add automated fixture-based migration tests for `v2`–`v10` before shipping schema v12. |

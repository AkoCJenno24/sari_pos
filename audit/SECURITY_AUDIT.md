# Sari POS — Security & Privacy Audit (OWASP MASVS)

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Methodology:** Defensive static code review, manifest/build inspection, Supabase SQL RLS & Edge Function review, and legal/privacy compliance check aligned with **OWASP MASVS v2**. No live production data was accessed; no intrusive scanning or exploitation was performed; all keys/tokens are redacted.

---

## Executive Security Summary

Sari POS demonstrates solid baseline Supabase RLS isolation (`(select auth.uid()) = owner_id`), immutable trial-date/paid-entitlement database triggers (`20261216000001_harden_store_entitlements.sql`), server-side JWT verification in `delete-account`, and clean minimal Android permissions (`INTERNET`, `CAMERA`, `USE_BIOMETRIC`).

However, **multiple High and Medium client-side and backend-edge vulnerabilities must be resolved before public Google Play release**:
1. **`android:allowBackup` defaults to `true`** (`AUD-004`, P1) — allows backup extraction of unencrypted `sari_pos.sqlite` and auth/PIN data.
2. **Weak Owner Lock PIN hashing (single SHA-256) + zero brute-force rate limiting** (`AUD-005`, P1) + no background re-lock or current-PIN check on disable (`AUD-016`, P2).
3. **Sign-out and Account Deletion do not wipe local SQLite store tables** (`AUD-006`, P1) — cross-account data exposure on shared devices.
4. **SQL injection vector in `restoreFromPayload()`** (`AUD-011`, P1) — unvalidated JSON column names interpolated into `INSERT` statements behind an unkeyed SHA-256 hash.
5. **Privacy Policy / Terms blockers** (`AUD-003`, P0) — placeholder support email, unhosted legal/deletion URLs, and inaccurate camera disclosure.
6. **`delete-account` Edge Function hardening gaps** (`AUD-017`, P2) — unchecked DB/Storage errors, CORS `*`, and orphaned Storage objects.

---

## OWASP MASVS Control-by-Control Assessment

| MASVS Domain | Control | Status | Findings & Evidence |
|---|---|---|---|
| **MASVS-STORAGE** | Sensitive data in Android Auto Backup | **FAIL** | `AndroidManifest.xml:6-9` omits `android:allowBackup="false"` (`AUD-004`). |
| **MASVS-STORAGE** | Local database encryption | **PARTIAL** | `sari_pos.sqlite` (`open_native.dart:17`) is unencrypted in `getApplicationSupportDirectory()`. Stores customer names/phones/addresses, sales ledgers, owner email, and PIN hash/salt (`AUD-021`). |
| **MASVS-STORAGE** | Sensitive data in logs | **PARTIAL** | `main.dart:26,29` runs `debugPrint` in release builds on uncaught errors (`AUD-029`). No other `print`/`debugPrint` calls in `lib/`. |
| **MASVS-STORAGE** | Data cleanup on logout / account deletion | **FAIL** | `_clearLocalAccountSettings()` (`local_sales.dart:3336-3366`) leaves all 22 SQLite store tables and `product_photos/` on disk, and misses `rec_ack_seq`/`rec_generation` (`AUD-006`). |
| **MASVS-CRYPTO** | PIN hashing strength | **FAIL** | `owner_lock.dart:11-12` uses single unslowed SHA-256 over a 4–6 digit PIN (`AUD-005`). |
| **MASVS-CRYPTO** | Snapshot integrity verification | **PARTIAL** | `backup_and_account.dart:81-95` uses unkeyed SHA-256 `manifestHash` (detects accidental corruption, not tampering). Combined with unvalidated SQL column interpolation in `local_sales.dart:3714-3720` (`AUD-011`). |
| **MASVS-AUTH** | Brute-force protection on Owner Lock | **FAIL** | `owner_lock_page.dart:48-60` has zero attempt counter, delay, or lockout (`AUD-005`). |
| **MASVS-AUTH** | Re-lock on background & PIN change auth | **FAIL** | `dashboard.dart:88-93` never re-locks on resume; `owner_lock_page.dart:199-236` allows disabling/changing PIN without verifying current PIN (`AUD-016`). |
| **MASVS-AUTH** | Password policy (registration vs login) | **PASS** | `password_policy.dart` enforces 8–72 chars with ≥1 letter and ≥1 number on registration; login delegates verification to Supabase Auth. *(Supabase Auth Leaked Password Protection still needs enabling in Dashboard per `STATUS.md:4`.)* |
| **MASVS-AUTH** | Biometric authentication | **PASS (Static)** | `native_biometric_authenticator.dart` delegates to `local_auth` (`FlutterFragmentActivity`). Runtime device test still pending (`UNVERIFIED_ITEMS.md`). |
| **MASVS-NETWORK** | Cleartext HTTP traffic | **PASS** | Supabase URL is HTTPS (`supabase_config.dart:8-10`); `AndroidManifest.xml` does not enable `usesCleartextTraffic` (defaults `false` on API 28+). |
| **MASVS-NETWORK** | Certificate validation | **PASS** | Uses standard OS/Dart TLS trust store; no custom `badCertificateCallback` bypasses exist in `lib/`. |
| **MASVS-NETWORK** | Request timeouts & error disclosure | **PARTIAL** | `supabase_cloud_gateway.dart` lacks `.timeout(...)` and collapses 413/429/5xx/`FunctionException` (`AUD-018`). |
| **MASVS-PLATFORM** | Permissions minimization | **PASS** | Only `INTERNET`, `CAMERA` (`required="false"`), and `USE_BIOMETRIC` declared in `AndroidManifest.xml:2-5` (plus transitive `ACCESS_NETWORK_STATE`, `USE_FINGERPRINT` from plugins). |
| **MASVS-PLATFORM** | Exported components & deep links | **PASS** | Only `.MainActivity` is `android:exported="true"` (MAIN/LAUNCHER). No exported services, receivers, content providers, or unsafe deep-link handlers. |
| **MASVS-PLATFORM** | WebView security | **N/A** | App does not instantiate any WebView (`url_launcher`'s `WebViewActivity` is merged transitively by `supabase_flutter` but not used directly). |
| **MASVS-CODE** | Release minification & obfuscation | **PASS** | `isMinifyEnabled = true`, `isShrinkResources = true`, `proguard-rules.pro` configured (`build.gradle.kts:55-60`). |
| **MASVS-CODE** | Release signing & debug code | **FAIL** | Missing `android/key.properties` silently falls back to debug signing (`AUD-002`); `SimulatedCloudGateway` fallback in `AuthGate`/`Dashboard` (`AUD-027`). |
| **MASVS-CODE** | SQL injection resistance | **FAIL** | Parameterized queries used everywhere *except* dynamic column interpolation in `restoreFromPayload()` (`local_sales.dart:3714-3720`, `AUD-011`). |
| **MASVS-RESILIENCE** | Screenshot protection on sensitive screens | **NOT IMPLEMENTED** | `FLAG_SECURE` is not set on Owner Lock or financial screens (acceptable for POS receipts/reports, optional for PIN screen). |

---

## Backend & Supabase Security Review

### 1. Hardcoded Credentials & Keys Check
- **Result:** No service-role keys, database passwords, or private API secrets found in `lib/`, `android/`, `test/`, or `supabase/`.
- `lib/infrastructure/supabase/supabase_config.dart:8-16` embeds default `SUPABASE_URL` (`https://<redacted-project-ref>.supabase.co`) and `SUPABASE_PUBLISHABLE_KEY` (`sb_publishable_<redacted>`) as `String.fromEnvironment` fallbacks. Because this is a client-side publishable key protected by RLS, exposure is acceptable by Supabase design, though supplying it via CI `--dart-define` without hardcoded prod fallbacks is cleaner.
- `.gitignore:50-53` properly excludes `/android/key.properties`, `*.jks`, and `*.keystore`.

### 2. Row Level Security (RLS) & Entitlement Integrity
Reviewed `supabase/migrations/20261215000001_sari_pos_cloud_schema.sql`, `20261215000002_add_owner_name_to_stores.sql`, and `20261216000001_harden_store_entitlements.sql`:
- **PASS:** RLS enabled on `public.stores`, `public.store_backups`, and `storage.objects` (`sari-pos-backups` bucket is private with 10 MB file size limit).
- **PASS:** `anon` privileges revoked on `stores` and `store_backups`; all policies scoped `TO authenticated` using `(select auth.uid()) = owner_id`.
- **PASS:** Trigger `trg_preserve_store_trial_dates` (`20261216000001:5-63`) prevents `authenticated`/`anon` roles from setting or extending `paid_expires_at` or resetting `trial_starts_at`/`trial_ends_at`.
- **LOW (`AUD-031`):** `store_backups_insert_own` (`20261215000001:86-88`) checks `auth.uid() = owner_id` but does not verify that `store_id` belongs to `owner_id` (recommend adding `AND EXISTS (SELECT 1 FROM public.stores s WHERE s.id = store_id AND s.owner_id = (select auth.uid()))`).

### 3. Edge Function `delete-account` (`supabase/functions/delete-account/index.ts`)
- **PASS:** Extracts Bearer JWT and validates caller identity via `userClient.auth.getUser()` (`lines 35-45`) before invoking service-role `adminClient`.
- **MEDIUM (`AUD-017`):**
  - Line `5`: `"Access-Control-Allow-Origin": "*"` is overly permissive.
  - Lines `53-67`: Ignores returned `error` from `store_backups` query, `storage.remove(...)`, and `stores.delete()`.
  - Lines `53-64`: Only deletes paths recorded in `store_backups`; orphaned files in `sari-pos-backups/${userId}/` from interrupted uploads are never purged.
  - Lines `67-81`: If `auth.admin.deleteUser` fails after `stores` and storage were already deleted, the user is left in a half-deleted state with no recovery.

---

## Privacy & Legal Compliance Review

1. **Placeholder Support Contact (`AUD-003`, P0):**
   - `docs/PRIVACY_POLICY.md:40`: `support@saripos.ph *(replace with your real support email before publishing)*`
   - `docs/TERMS_OF_SERVICE.md:34`: `support@saripos.ph *(replace with your real support email before publishing)*`
2. **Inaccurate Camera / Photo Disclosure (`AUD-003`, P0):**
   - `docs/PRIVACY_POLICY.md:13` and `lib/features/settings/presentation/settings_page.dart:526-527` claim the camera is used *only* for barcode scanning and never saves images, contradicting `product_photo_picker_native.dart:32-68` which captures and saves product photos locally.
3. **Inaccurate Account Deletion Path (`AUD-003`, P0):**
   - `docs/PRIVACY_POLICY.md:30` states `Settings → Delete Account`; actual path is `Settings → User Profile → Delete Account`.
4. **Missing Hosted Web URLs (`AUD-003`, P0):**
   - Neither Privacy Policy, Terms of Service, nor a Google Play–mandated **Web Account Deletion URL** is hosted yet.
5. **Third-Party SDK Privacy:**
   - Uses `supabase_flutter` (Auth/DB/Storage in `ap-southeast-1`), `mobile_scanner` (on-device Google ML Kit barcode scanning), `local_auth`, `image_picker`, `share_plus`. No advertising SDKs, no third-party analytics/tracking SDKs, and no crash-reporting SDKs are bundled.

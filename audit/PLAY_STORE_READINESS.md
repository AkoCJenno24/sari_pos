# Sari POS — Google Play Store Readiness Assessment

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Policy Review Date:** 2026-12-18  
**Disclaimer:** This assessment evaluates technical and policy readiness against official Google Play and Android documentation as of the review date. Passing these checks does not guarantee Google Play approval; final review is performed by Google Play.

---

## Official References Consulted (Review Date: 2026-12-18)
1. **Google Play Target API Level Requirements:** https://developer.android.com/google/play/requirements/target-sdk (Android 16 / API 36 required for new apps and updates starting August 31, 2026).
2. **Android 16 KB Page Size Requirement:** https://developer.android.com/guide/practices/page-sizes (All apps with native `.so` libraries targeting API 35+ must support 16 KB page sizes on 64-bit devices; Google Play enforcement deadline February 1, 2027).
3. **Google Play Account Deletion Policy:** https://support.google.com/googleplay/android-developer/answer/13327111 (Requires both in-app deletion path AND a hosted web deletion URL).
4. **Google Play Data Safety Section:** https://support.google.com/googleplay/android-developer/answer/10787469 (Requires accurate declaration of all collected/shared data and deletion practices).

---

## Release Readiness Checklist

| Requirement | Status | Evidence & Notes | Owner / Play Console Action Needed |
|---|---|---|---|
| **Target API Level (API 36)** | **PASS** | Resolved `targetSdk=36` (Android 16), `minSdk=24`, `compileSdk=36` verified via connected device `dumpsys package ph.saripos.app`. Meets Aug 31, 2026 API 36 mandate. | None |
| **16 KB Native Page Size Alignment** | **PASS** | Verified ELF64 `PT_LOAD` `p_align >= 16384` on all 8 `arm64-v8a/*.so` libraries in `app-release.aab` (`libapp.so` & `libflutter.so` = 65536; `libbarhopper_v3.so`, `libsqlite3.so`, `libdartjni.so`, `libdatastore_shared_counter.so`, `libimage_processing_util_jni.so`, `libsurface_util_jni.so` = 16384). | None |
| **Application ID** | **PASS** | `ph.saripos.app` (`android/app/build.gradle.kts:18,28`, `MainActivity.kt`). Non-default production namespace. | Reserve in Play Console |
| **Version Code & Name** | **PASS** | `version: 1.0.0+1` (`versionCode=1`, `versionName=1.0.0`). | Increment for each upload |
| **Release Signing Configuration** | **FAIL (P0 — `AUD-002`)** | `android/key.properties` does not exist (`Test-Path` = `False`); `build.gradle.kts:50-54` silently falls back to debug keystore. | Generate `upload-keystore.jks` + `key.properties`, enroll in Play App Signing |
| **Android App Bundle (AAB) & R8** | **PASS (Build)** | `flutter build appbundle --release` succeeded (`72.35 MB`, R8 `isMinifyEnabled=true`, `isShrinkResources=true`, `proguard-rules.pro` present, icons tree-shaken 99%). | Re-build after signing & fixes |
| **Adaptive Icon (`mipmap-anydpi-v26`)** | **FAIL (P1 — `AUD-014`)** | Only legacy raster PNGs exist in `res/mipmap-*`; no adaptive icon XML or Android 13+ monochrome icon. | Add adaptive icon layers |
| **Android 12+ Splash Screen** | **FAIL (P1 — `AUD-014`)** | Blank Flutter template `launch_background.xml`; missing `values-v31/styles.xml` and `values-night-v31/styles.xml`. | Configure branded Android 12+ SplashScreen |
| **Android 15 Edge-to-Edge Compliance** | **FAIL (P1 — `AUD-012`)** | No `SystemUiOverlayStyle` / `AnnotatedRegion` in `lib/`; status bar icons can become unreadable when in-app theme differs from OS theme. | Add `AnnotatedRegion<SystemUiOverlayStyle>` |
| **Permissions & Restricted Permissions** | **PASS** | Only `INTERNET`, `CAMERA` (`required="false"`), and `USE_BIOMETRIC` (+ plugin `ACCESS_NETWORK_STATE`, `USE_FINGERPRINT`). Zero restricted/sensitive permissions (no SMS, Call Log, Background Location, All Files Access). | Declare Camera rationale if requested |
| **Backup Configuration (`allowBackup`)** | **FAIL (P1 — `AUD-004`)** | `android:allowBackup` omitted (defaults `true`), allowing backup extraction of unencrypted SQLite & auth/PIN data. | Set `android:allowBackup="false"` + `dataExtractionRules` |
| **Privacy Policy & Terms of Service** | **FAIL (P0 — `AUD-003`)** | Placeholder email `*(replace with your real support email before publishing)*` in `docs/PRIVACY_POLICY.md:40` & `docs/TERMS_OF_SERVICE.md:34`; inaccurate camera disclosure (`PRIVACY_POLICY.md:13`, `settings_page.dart:526-527`); not hosted at live HTTPS URLs. | Fix copy, host over HTTPS, link in Play Console & app |
| **Account Deletion (In-App + Web URL)** | **FAIL (P0 — `AUD-003`, P1 — `AUD-006`)** | In-app flow exists (`UserProfilePage`), but fails to wipe local SQLite tables (`AUD-006`), Edge Function has unchecked errors/orphaned Storage (`AUD-017`), and **no hosted Web Account Deletion URL** exists (mandatory per Google Play policy). | Fix local wipe & Edge Function; host web deletion page & enter URL in Play Console |
| **Data Safety Declarations** | **BLOCKED (Owner / Play Console)** | Must declare: Email address, Owner Name, Store financial/customer records (cloud backups), Camera/Photos (on-device only), encrypted in transit (HTTPS), deletion supported. | Complete Data Safety form in Play Console (`Policy > App content`) |
| **Google Play Billing / Subscriptions** | **CONDITIONAL (`AUD-035`)** | Acceptable for Free + 60-day Free Trial initial launch **only if** no external payment links are offered and no misleading "Buy Now" flow is broken. Must integrate Google Play Billing before Day 60 trial expiry. | Ensure no external payment steering; integrate Play Billing before Day 60 |
| **Advertising SDKs & Tracking** | **PASS** | Zero ad SDKs (`AD_ID` permission not present in merged manifest); zero third-party ad tracking. | Declare "No ads" in Play Console |
| **Content Rating & Target Audience** | **BLOCKED (Owner / Play Console)** | Business/POS utility app for store owners (18+ / Everyone). | Complete IARC Content Rating questionnaire in Play Console |
| **Debugging Disabled & Test Endpoints Removed** | **PARTIAL (`AUD-027`, `AUD-029`)** | Release AAB is non-debuggable; however `debugPrint` runs in release error handlers (`main.dart:26,29`), `SimulatedCloudGateway` is default fallback in `AuthGate`/`Dashboard`, and `lint.checkReleaseBuilds=false`. | Gate `debugPrint`, remove mock fallback, enable release lint |
| **Crash Reporting & Analytics** | **NOT CONFIGURED** | No crash reporting SDK (e.g., Crashlytics/Sentry); uncaught errors only call `debugPrint`. Acceptable for Play policy, but strongly recommended for production observability. | Optional: add privacy-safe crash reporting |
| **Production Backend Readiness (Supabase)** | **BLOCKED (Owner Dashboard)** | `STATUS.md:4` notes Supabase custom SMTP (for reliable password reset/email confirmation) and Leaked Password Protection are not yet enabled in Supabase Dashboard. | Enable custom SMTP & Leaked Password Protection in Supabase Dashboard |

---

## Release Readiness Verdict for Google Play
**NOT READY (`RED`)** — Blocked by 3 P0 blockers (`AUD-001` financial profit bug, `AUD-002` missing release keystore, `AUD-003` unhosted/placeholder Privacy Policy, Terms & Web Account Deletion URL) plus P1 security (`AUD-004`, `AUD-005`, `AUD-006`, `AUD-011`) and Android platform (`AUD-012`, `AUD-014`) defects.

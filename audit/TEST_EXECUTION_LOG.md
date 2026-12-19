# Sari POS — Test & Command Execution Log

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Host Environment:** Windows 11 (25H2), Flutter `3.47.6` (stable), Dart `3.13.5`, Android SDK `36.0.0`, Platform `android-37.0`, Gradle `9.5.0`, AGP `9.3.1`, OpenJDK `25.0.4` (Android Studio JBR)  
**Connected Device:** `itel S688LN` (`1557525595001075`), Android 15 (API 35), `1080×2400 @ 480dpi` (read-only inspection only; no user data modified)

---

## Executed Commands & Outcomes

| # | Phase | Command | Exit Code | Duration | Key Outcome & Evidence |
|---:|---|---|---:|---:|---|
| 1 | Phase 0 | `git status -sb` | 0 | <1s | Branch `main...origin/main`; 28 modified tracked files (Dec 17–18 UI/UX & auth edits) + untracked `assets/` and `Android-Master-Audit.md`. Preserved untouched. |
| 2 | Phase 0 | `flutter --version` | 0 | <1s | Flutter `3.47.6` (stable), Dart `3.13.5`, DevTools `2.60.0`. |
| 3 | Phase 0 | `flutter doctor -v` | 0 | ~5s | Flutter OK, Android toolchain OK (SDK 36.0.0, JBR 25.0.4, licenses accepted), Chrome OK, 4 devices detected; Visual Studio C++ missing (Windows desktop only, N/A for Android). |
| 4 | Phase 0 | `flutter devices` & `adb devices -l` | 0 | <1s | Physical `itel S688LN` (`1557525595001075`, Android 15 / API 35, `1080×2400`, `480dpi`) connected. Installed `ph.saripos.app`: `versionCode=1`, `versionName=1.0.0`, `minSdk=24`, `targetSdk=36`. |
| 5 | Phase 0 | `Test-Path android/key.properties` | 0 | <1s | Returned `False` (release signing keystore not configured → `AUD-002`). |
| 6 | Phase 2 | `flutter analyze` | **0** | 3.4s | **0 issues found.** |
| 7 | Phase 2 & 16 | `flutter test --coverage --reporter compact` | **0** | 45s | **154 / 154 tests passed** across all 17 test files. Generated `coverage/lcov.info`. |
| 8 | Phase 16 | PowerShell LCOV parser on `coverage/lcov.info` | **0** | <1s | Total: **11,017 / 21,403 (51.47%)**; Hand-written (excluding `database.g.dart`): **10,020 / 12,881 (77.79%)**. Critical 0% files: `history_page.dart` (0/336), `supabase_cloud_gateway.dart` (0/299). |
| 9 | Phase 2 | `flutter pub outdated` | **0** | ~2s | 2 upgradable direct deps (`local_auth 3.0.3→3.0.4`, `path_provider 2.1.6→2.1.7`), 1 dev dep (`build_runner 2.17.1→2.17.2`), 14 transitive deps. No critical breakage observed. |
| 10 | Phase 2 | `.\gradlew.bat :app:lintDebug --no-daemon` | **0** | 2m 58s | **0 errors, 3 warnings** in `build/app/reports/lint-results-debug.sarif`: `ObsoleteSdkInt` (`res/drawable-v21`, since `minSdk=24`) and 2× `PropertyEscape` (`android/local.properties:1-2`). Also logged AGP 9.x / Gradle 10 deprecation warnings (`android.builtInKotlin=false`, `android.newDsl=false`, `org.jetbrains.kotlin.android`). |
| 11 | Phase 2 & 9 | Merged Release Manifest Inspection (`build/app/outputs/logs/manifest-merger-release-report.txt`) | **0** | <1s | Confirmed permissions: `INTERNET`, `CAMERA`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `ACCESS_NETWORK_STATE`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Confirmed no `AD_ID`, no exported services/receivers, no `allowBackup="false"`. |
| 12 | Phase 2, 10, 12, 15 | ZIP & ELF64 `PT_LOAD` alignment inspection on `app-release.aab` | **0** | <1s | All 8 `arm64-v8a/*.so` libraries verified **PASS_16KB** (`p_align >= 16384`; `libapp.so` & `libflutter.so` = `65536`). Identified ~31.5 MB debug symbols/mapping in `BUNDLE-METADATA/`. |
| 13 | Phase 2 | `flutter build appbundle --release` | **0** | 2m 18s (132.3s) | **BUILD SUCCESSFUL** on current Dec 18 working tree. Output: `build/app/outputs/bundle/release/app-release.aab` (**72.35 MB**). MaterialIcons tree-shaken 99.0% (`1,645,184 B → 16,216 B`). Signed with debug fallback due to missing `android/key.properties`. |
| 14 | Phase 15 | Official Google Play policy web verification (`search_web`) | **0** | ~2s | Verified current Android 16 (API 36) target SDK requirement (Aug 31, 2026), 16 KB page size enforcement (Feb 1, 2027), Account Deletion (in-app + web URL), and Data Safety rules. |

---

## Tests Not Executed (Read-Only / Environment Scope)

- `flutter drive` / `integration_test` — **NOT TESTED** (`integration_test/` does not exist).
- `./gradlew.bat connectedAndroidTest` — **NOT TESTED** (`android/app/src/androidTest/` does not exist).
- Live on-device manual UI/camera/biometric/share-sheet/airplane-mode/profiling execution on `itel S688LN` — **NOT TESTED** in this read-only audit pass to preserve existing user state on the physical phone (logged in `UNVERIFIED_ITEMS.md`).
- Live Supabase production Auth/Storage/Edge Function mutations — **NOT TESTED** per Phase 0 rule ("Do not access production user data / Do not test against live production systems").

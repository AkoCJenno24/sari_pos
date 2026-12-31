# Sari POS — Full App Review & Pre-Release Checklist

**Date:** 31 December 2026  
**Device Tested:** `itel S688LN` (`360×800 dp`, Android 15, elevated system font scale)  
**Automated Checks:** `202 / 202` Flutter tests passing · `0` analyzer errors/warnings · `39 / 40` Impeccable UX score

---

## 1. Overall Verdict

Sari POS feels like a **shippable v1.0 product** for Philippine sari-sari stores:
- Offline-first SQLite architecture, integer centavos (`₱`), bilingual English/Filipino copy, dark/light + system theme, `12sp` typography floor, `Semantics` / `MergeSemantics`, and unified `SariEmptyState` error recovery are all cohesive and verified on real hardware.
- **No UI/UX or core workflow issues block v1.0 launch.**
- Remaining launch blockers are **operational / store-setup items** (Android release signing, hosted legal URLs, Play Console billing setup, Supabase production auth settings, and minified release-APK verification).

---

## 2. Screen-by-Screen Live QA Notes

- **Home (`Dashboard`):** Store name, date, `?` guide, cloud-done status, emerald `Today's sales` hero, 2×2 KPIs (`Net profit`, `Expenses`, `Cash flow`, `Total Utang`), `Quick actions`, red stock alert, `Latest sale | History ›`, and 4dp-inset `Home` pill all fit cleanly above the fold with zero truncation.
- **`+ Sell` (`New Sale`):** Fast one-handed counter layout, continuous barcode scan with native Android POS beep + mute toggle, `+ Quick Sale`, `Favorites`-first cards, `+ pack units` cue, clear `Out of stock` framing, and sticky bottom `Review & Pay` bar.
- **`Products`:** Scannable list/grid toggle, colored category pills, `All` / `Favorites` filters, and crisp emerald pricing.
- **`Suki & Utang`:** Warm amber `Outstanding utang` summary, debtor filters, credit limit + available credit display, and clear `Owed` vs. `Settled` cards.
- **`More` & `Settings`:** Clean `STORE` / `RECORDS` / `APP` grouping, live red inventory badge, and clear `Current Status` pills (`60-day trial`, `Backed up`, `Lock OFF`).

---

## 3. Quick Polish Wins (10-Minute UI Fixes — Do When Ready)

- [ ] **`Suki & Utang` filter pill sizing:** Shorten `With balance (1)` to `Owed (1)` (or `With utang (1)`) in `lib/features/customers/presentation/customers_page.dart` so `FittedBox` doesn't shrink its font smaller than `All (2)` and `Settled (1)`.
- [ ] **`Suki & Utang` credit limit wrap:** Put `Limit` and `Avail` on separate lines or a `Wrap` without a trailing middot (`Limit ₱2,000.00 ·`) at the end of line 1.
- [ ] **`New Sale` barcode scan button tint:** Style the `scan-barcode` button in `lib/features/checkout/presentation/selection.dart` with `c.primarySoft` background and `c.primaryStrong` icon (matching the brand emerald palette instead of Material 3's default light-blue `filledTonal`).
- [ ] **Unknown barcode action in continuous scan:** Add a quick action or copy-code helper when a scanned barcode isn't found in the catalog.
- [ ] **Persist morning prompt dismissal:** Store `_dismissedMorningPrompt` per business date so dismissing `Start of day: set opening cash` persists across app relaunches on the same day.
- [ ] **Optional minor consistency:** Auto-capitalize display of user-typed lowercase category chips (e.g., `canned` → `Canned`) and consider matching trailing `›` chevrons between `More` and `Settings`.

---

## 4. Required Before Public Google Play Launch (Android Blockers)

- [ ] **Generate release signing keystore:** Create `android/upload-keystore.jks` and `android/key.properties` (keep both gitignored; back up keystore securely outside repo). Currently `android/app/build.gradle.kts` falls back to debug signing.
- [ ] **Verify minified release build on device:** Run `flutter build apk --release` (and `flutter build appbundle --release`) and test on `itel S688LN` with `isMinifyEnabled = true` and `isShrinkResources = true` — verify SQLite/Drift, Supabase auth/backup, camera barcode scanning + POS beep, biometric unlock, and Android 15 predictive Back (`android:enableOnBackInvokedCallback="true"`).
- [ ] **Host legal pages & verify support inbox:** Publish `docs/PRIVACY_POLICY.md` and `docs/TERMS_OF_SERVICE.md` on public HTTPS URLs and ensure `support@saripos.ph` receives mail.
- [ ] **Configure Google Play Billing & Supabase secrets:** Create the monthly subscription product (`kPlayMonthlyProductId`) in Google Play Console, configure the Google Play Developer API service-account secret for `verify-play-purchase`, and verify a real sandbox purchase + restore on Google Play Internal Testing.
- [ ] **Supabase Auth production hardening:** Enable **custom SMTP** and **Leaked Password Protection** in the Supabase dashboard.
- [ ] **Google Play Console listing & Data Safety:** Complete Data Safety + Account Deletion declarations (backed by `delete-account`), verify launcher icon, and upload feature graphic + phone/tablet screenshots.

---

## 5. iOS App Store Blockers (Separate Track)

- [ ] Replace placeholder bundle ID `com.example.sariPos` with `ph.saripos.app` in `ios/Runner.xcodeproj/project.pbxproj` and update `CFBundleDisplayName` to `Sari POS` in `ios/Runner/Info.plist`.
- [ ] Add required usage descriptions to `ios/Runner/Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, and `NSFaceIDUsageDescription`.
- [ ] Implement App Store Server API receipt verification (companion to `verify-play-purchase`) and test via TestFlight on a physical iPhone.

---

## 6. v1.1 Feature Backlog (Post-Launch)

- [ ] **Receipt share / thermal print:** Share receipt summary via Messenger/SMS/image or print via Bluetooth thermal printer.
- [ ] **Suki payment reminder:** 1-tap formatted utang reminder message for Messenger/SMS.
- [ ] **Per-sale discount / suki price** during checkout.
- [ ] **End-of-day variance cue on Home** surfacing `DailySummary.closingVariance`.
- [ ] **Bulk product price/stock updates** and splitting large presentation files (`products_page.dart`, `customers_page.dart`, `dashboard.dart`, `design.dart`, `payment.dart`) into smaller modules.

# Project status

Current phase | Production-readiness hardening complete for Android (`ph.saripos.app`, Free + 60-day trial launch); awaiting owner release keystore, hosted legal URLs, and Google Play Internal Testing verification.
Next | Generate `android/upload-keystore.jks` + `android/key.properties`, host `docs/PRIVACY_POLICY.md` and `docs/TERMS_OF_SERVICE.md`, enable Supabase custom SMTP + Leaked Password Protection, and run Google Play Internal Testing QA.
POS-001 owner acceptance | Approved 15 December 2026.
POS-002 – POS-028, POS-032 – POS-035 owner acceptance | Approved 15 December 2026 (verified on physical itel S688LN, Android 15, live Supabase `sari-pos` release APK).

## 2026-12-21 | Web portal Phase 2 design review (POS-031)

- Reviewed all ten screens. Updated compact phone navigation, tablet sidebar width, dashboard cards, dark selections, contrast and primary actions. Added a skip link, page titles, chart groups, accessible product names, clearer loading and empty states, and links between fields and validation messages.
- Portal lint and production build passed. All 38 portal tests passed using simulated authentication, including automated axe and overflow checks at 320, 768 and 1440 px. Checked light and dark signed-in screens, light login, compact navigation and an invalid payment. Verified all 59 images in the [offline review gallery](portal/test-results/portal-review.html). See [regeneration instructions](portal/README.md#verify). Flutter analysis reported 38 existing deprecation notices. All 170 Flutter tests passed.
- No backend integration or business rule changes. Owner acceptance remains pending. Next, review the gallery and check keyboard, screen reader and touch use on physical devices before deciding whether to start Phase 3.

## 2026-12-21 | Web Settings (POS-031 preview)

- Added Settings from the sidebar and owner menu. Store name and light or dark theme changes last for this tab until refresh or sign-out. English and Filipino apply only to the receipt preview. Owner account uses the masked session email, registered store and existing browser sign-out.
- Subscription comparison, manual backup success and retry, PIN and biometric controls are simulations. No account writes, uploads, billing, device protection or backend changes.
- Portal lint, production build and all 34 portal tests passed with simulated authentication. Checked 320–1440 px layouts and reran both Settings tests after refining narrow phone spacing. All 170 Flutter tests passed. Flutter analysis reported 38 existing deprecation notices.
- All ten planned Phase 1 screens are built. Owner acceptance remains pending. Next, review [Settings](portal/README.md#settings) and start Phase 2 with a cross-page phone and desktop design review, including contrast in both themes.

## 2026-12-21 | Web Analytics (POS-031 preview)

- Added Analytics with daily sales and operating profit comparisons, transaction counts, average sales, hourly activity in Manila time, product rankings by units or revenue and payment shares. Dashboard shares the selected period. Reports and Analytics share product totals. Missing costs trigger a warning and suppress profit percentage comparisons.
- Portal lint, production build and all 32 portal tests passed with simulated authentication. Checked 320–1440 px layouts, chart controls, empty data and reconciliation with Dashboard and Reports. All 170 Flutter tests passed. Flutter analysis reported 38 existing deprecation notices.
- Sample receipt costs are available only at sale level. No product profit ranking, real data integration or backend changes. Owner acceptance pending. Review the [analytics walkthrough](portal/README.md#analytics) and continue Phase 1 with Settings.

## 2026-12-21 | Web Reports (POS-031 preview)

- Added eight reports with Manila presets and custom dates. Dashboard and Reports share the session data. Inventory and utang show current balances. The free preview covers the current and previous calendar months. PDF and CSV previews retain date limits and warnings about unknown costs.
- Portal lint, production build and all 30 portal tests passed with simulated sign-in. Verified dashboard reconciliation, year boundaries, two full calendar months and layouts from 320 to 1440 px. Reran all three report tests after adding desktop sales bars. All 170 Flutter tests passed. Flutter analysis reported 38 existing deprecation notices.
- Fictional data only. Export previews do not create or share files. No backend changes. Owner acceptance pending. Review the [reports walkthrough](portal/README.md#reports) and continue Phase 1 with Analytics.

## 2026-12-21 | Web Sales and transaction history (POS-031 preview)

- Added Sales under Insights and a dashboard link carrying the selected period. Search sample receipts by number or item and filter by method and status. Receipt details show original quantities, prices, partial and full refunds, and void reasons. Filtered net sales exclude refunded and voided amounts.
- Portal lint and production build passed. All 27 portal tests passed with simulated authentication, including 320–1440 px layouts, receipt arithmetic and dashboard reconciliation. All three sales tests passed again after fixing mobile refund amount wrapping. All 170 Flutter tests passed. Flutter analysis reported 38 existing deprecation notices.
- Read-only fictional receipts use fixed sample item prices. No stock, payment or backend changes. Owner acceptance pending. Review the [sales walkthrough](portal/README.md#sales) and continue Phase 1 with Reports.

## 2026-12-21 | Web Expenses (POS-031 preview)

- Added Expenses with period totals, category breakdown, searchable history, Cash, GCash and Maya entries and corrections requiring a reason. Corrected entries remain visible. Dashboard operating profit reflects all active expenses and only cash expenses reduce drawer movement.
- Portal lint and production build passed. All 24 portal tests passed with simulated authentication, including 320–1440 px layouts, the ₱30 cash and ₱40 GCash example, corrections and dashboard navigation. All 170 Flutter tests passed. Flutter analysis reported 38 existing deprecation notices.
- Fictional data resets on refresh or sign-out. No backend changes. Owner acceptance pending. Review the [expense walkthrough](portal/README.md#expenses) before continuing Phase 1 with Sales History.

## 2026-12-21 | Web Customers and Utang (POS-031 preview)

- Added a searchable directory, balance filters, nickname creation and editing, account history and simulated Cash, GCash and Maya collections. Dashboard balances and cash movement reflect collections without increasing sales or profit.
- Portal lint and production build passed. All 21 portal tests passed with simulated authentication. Checked widths from 320 to 1440 px and reviewed screenshots at both ends. Flutter analysis reported 38 deprecation notices in unchanged files. Flutter passed 167 tests before a localhost socket error prevented product_test.dart from loading. Its three tests passed separately on retry.
- Sample accounts use opening balances. Changes reset on refresh or sign-out. No backend changes or real transfers. Owner acceptance pending. Review the [collection walkthrough](portal/README.md#customers) and continue Phase 1 with Expenses.

## 2026-12-19 | Web Inventory page (POS-031 preview)

- Added the authenticated Inventory route, linked stock summary filters, multi-item receiving with pack conversion and supplier cost review, tracking setup, losses, count corrections and movement history. Products and Dashboard share the session ledger. Known losses affect operating profit. Cash purchases affect simulated drawer movement. The sample dashboard treats expenses as cash.
- Portal lint and production build passed. All 18 portal tests passed with simulated authentication, including 320–1440 px layouts, inventory filters, receiving, cancellation, history, pricing, payment effects and exact centavo allocation. Flutter analysis found no issues and all 170 Flutter tests passed.
- Inventory resets on refresh or sign-out. No Flutter or Supabase changes. Owner acceptance remains pending. Next, review receiving and adjustments with fictional data before connecting any store records.

## 2026-12-19 | Web Products page (POS-031 preview)

- Enabled authenticated navigation between Dashboard and Products. Added 24 active and two archived sample products, card and table views, search, sorting, pagination, favorites, image previews, product editing, archive, restore and guarded deletion. The dashboard shares stock alerts with this in-memory catalog. Reload and sign-out reset changes.
- Portal production build and lint passed. All 13 portal tests passed with simulated authentication, including five viewport widths from 320 to 1440 px, form validation, image handling, catalog lifecycle, navigation, alert updates and reset. Flutter analysis found no issues and all 170 tests passed.
- Owner review is pending. The catalog does not sync or persist. Existing costs and stock counts are read-only. Next, review the catalog UX and define inventory operations before connecting store data.

## 2026-12-19 | Owner dashboard preview (POS-031)

- Replaced the signed-in welcome screen with a responsive shadcn/ui dashboard. The authenticated store name comes from the existing owner lookup. Sales, payment mix, operating profit, expenses, utang, recent transactions and stock use labeled fictional data. No phone backups, Flutter code or database schemas changed.
- Portal build and lint passed. All eight portal tests passed, covering calculations, Manila dates, missing costs, store retry, login, session restoration, sign-out, filters, chart hover, sidebar and mobile drawer. Chrome checked widths of 320, 375, 768, 1024 and 1440 px. Flutter analysis found no issues and all 170 Flutter tests passed.
- Owner review and live account verification remain pending. Other sidebar destinations are disabled. Before showing real figures, establish an owner-scoped reporting source and reconcile the same period with mobile.

## 2026-12-19 | Web owner portal login (POS-031 first increment)

- Added a separate [React and Vite portal](portal/README.md) with shadcn/ui, existing owner email/password sign-in, session restoration, owner-scoped store lookup, mobile setup guidance and browser-local sign-out. Flutter and Supabase schemas are unchanged.
- Portal lint and production build passed. Six Chrome tests passed with simulated Supabase responses, including keyboard and validation behavior, four viewport widths (320, 375, 768 and 1440 px), error messages, duplicate submission prevention, reload and local sign-out. Flutter analysis found no issues and all 170 tests passed.
- Next, verify a fictional owner against live Supabase and confirm phone session continuity after browser logout. Owner acceptance remains pending. Reporting, multi-device sync and deployment remain outside this increment.

## 2026-12-18 | Track D — Google Play Billing Prep (`in_app_purchase` + `verify-play-purchase` Edge Function) (`AUD-035`)

- Added `in_app_purchase: ^3.2.0` to [pubspec.yaml](pubspec.yaml) and built injectable `BillingService`, `UnavailableBillingService`, `SimulatedBillingService` ([billing_service.dart](lib/features/cloud/application/billing_service.dart), canonical product ID `sari_pos_premium_monthly`), and production `PlayBillingService` ([play_billing_service.dart](lib/features/cloud/application/play_billing_service.dart), wired in [main.dart](lib/main.dart)).
- Built and deployed live Supabase Edge Function `verify-play-purchase` **v1** (`verify_jwt: true`, `ACTIVE` on project `xjckrrmncwqsmlxcjodm`, [index.ts](supabase/functions/verify-play-purchase/index.ts)): validates caller JWT & store ownership, signs Google OAuth2 RS256 JWT via Web Crypto API, verifies subscription tokens against Google Play Developer API `subscriptionsv2`, and updates `public.stores.paid_expires_at` via `service_role` (returns `503` fail-closed until `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret is configured).
- Extended `CloudGateway`, `UnavailableCloudGateway`, `SimulatedCloudGateway` ([cloud_gateway.dart](lib/features/cloud/application/cloud_gateway.dart)), and `SupabaseCloudGateway` ([supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart)) with `verifyPlayPurchase(...)`, and wired **Subscribe with Google Play** + **Restore Play Purchases** (with automatic fallback to the readiness dialog when the store product is not yet published) in [subscription_plan_page.dart](lib/features/cloud/presentation/subscription_plan_page.dart).
- Verification: formatted all touched Dart files, `flutter analyze` returned **0 issues**, and all **170 / 170** tests passed (including new upgrade & cancellation widget tests in [billing_test.dart](test/features/billing_test.dart)). Remaining external billing step when ready for commercial launch: publish `sari_pos_premium_monthly` in Google Play Console and set `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` in Supabase Edge Function secrets.

## 2026-12-18 | Owner Lock UX & Disable-PIN Fix (Track C Device QA Feedback)

- Fixed `TextEditingController` use-after-dispose crash in `_verifyCurrentPinIfEnabled()` ([owner_lock_page.dart](lib/features/security/presentation/owner_lock_page.dart)) by replacing the dialog controller with plain `onChanged` state and adding a widget regression test in [accessibility_audit_test.dart](test/features/accessibility_audit_test.dart).
- Updated Owner App Lock behavior per owner preference in [dashboard.dart](lib/features/dashboard/dashboard.dart): PIN/biometric is now required only when the app is closed and reopened (cold start) or manually locked via **Lock App Now**, rather than re-locking on brief app switches (e.g., checking GCash/Maya).
- Restored branded [launch_background.xml](android/app/src/main/res/drawable/launch_background.xml) for API 24–30 compatibility after removing `drawable-v21`.
- Verification: formatted touched Dart files, `flutter analyze` returned **0 issues**, all **168 / 168** tests passed, and reinstalled debug APK on physical `itel S688LN` (`1557525595001075`, Android 15); owner confirmed PIN disable and cold-start-only Owner Lock behavior working cleanly on device.

## 2026-12-18 | Track B — Automated Test Blind Spots Closed (`AUD-015`, `AUD-018`, `AUD-020`, `AUD-025`)

- Exposed `@visibleForTesting SupabaseCloudGateway.mapCloudError` in [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart) and added 5 unit tests in [supabase_cloud_gateway_test.dart](test/infrastructure/supabase_cloud_gateway_test.dart) covering `BackupConflict`, `SocketException`/`HttpException`/`TimeoutException`, `FunctionException` (401/403/500/503), `AuthException` (email confirmation, 429, 5xx, network, invalid credentials), `PostgrestException` (42501/23505), and `StorageException` (403/404/413).
- Added automated accessibility & 1.8x font-scaling widget tests in [accessibility_audit_test.dart](test/features/accessibility_audit_test.dart) verifying `labeledTapTargetGuideline`, zero overflow in Light & Dark Mode on `ProductsPage`, `InventoryPage`, and `OwnerLockOverlay`, plus the 5-attempt PIN brute-force lockout (`AUD-005`).
- Added SQLite index & large-dataset benchmark test in [performance_benchmark_test.dart](test/database/performance_benchmark_test.dart) verifying all 8 audit indexes exist, `EXPLAIN QUERY PLAN` uses `cost_revisions_part`, and combined Dashboard + 8 Reports + Analytics + History over 150 products & 500 sales complete well under 5s.
- Verification: formatted touched Dart files, `flutter analyze` returned **0 issues**, and all **167 / 167** tests passed across 21 test files. Next: Track C (physical-device hardware QA on `itel S688LN`) or Track D (future features / Play Billing prep).

## 2026-12-18 | Track A — Codebase Hygiene & Polish Pass 4 (`AUD-013`, `AUD-027`, `AUD-029`, `AUD-032`, `AUD-034`)

- Removed unnecessary `material_ui` wrapper dependency across 36 Dart files (switching to Flutter's built-in `package:flutter/material.dart`) and moved test-only `sqlite3` to `dev_dependencies` in [pubspec.yaml](pubspec.yaml) (`AUD-034`).
- Hardened production defaults: switched un-injected `cloudGateway` fallback in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart) and [dashboard.dart](lib/features/dashboard/dashboard.dart) from `SimulatedCloudGateway()` to fail-closed `const UnavailableCloudGateway()` (`AUD-027`).
- Removed obsolete `android/app/src/main/res/drawable-v21` folder (`minSdk=24`) and enabled `lint { checkReleaseBuilds = true; abortOnError = true }` in [build.gradle.kts](android/app/build.gradle.kts) (`AUD-027`, `AUD-032`).
- Added `PopScope` unsaved-change discard guards to `EditProductPage` ([edit_product_page.dart](lib/features/catalog/presentation/edit_product_page.dart)) and `AddCustomerPage` ([customers_page.dart](lib/features/customers/presentation/customers_page.dart)) (`AUD-013`), and localized remaining Filipino labels (`pcs`/`piraso`, `Paso / Expired`, `I-reset`) in [cash_drawer_page.dart](lib/features/money/presentation/cash_drawer_page.dart), [stock_adjustment_page.dart](lib/features/catalog/presentation/stock_adjustment_page.dart), and [product_photo_crop_page.dart](lib/features/catalog/presentation/product_photo_crop_page.dart) (`AUD-029`).
- Verification: formatted all 94 Dart files (`dart format lib test`), `flutter analyze` returned **0 issues**, and all **159 / 159** tests passed (updating `POS-025 & POS-026` in [widget_test.dart](test/widget_test.dart) to inject `SimulatedCloudGateway()` explicitly). Next recommended track: Track B (close remaining automated test blind spots) or Track C (physical-device hardware QA on `itel S688LN`).

## 2026-12-18 | Deploy Hardened `delete-account` v2, Audit Remediation Pass 3 & Device Install (`AUD-017`, `AUD-021`, `AUD-022`, `AUD-023`)

- Deployed hardened `delete-account` **v2** (`verify_jwt: true`, recursive `sari-pos-backups/${userId}/` prefix cleanup + full DB/Storage error checking) live to Supabase project `sari-pos` (`xjckrrmncwqsmlxcjodm`).
- Added web-safe local photo cleanup (`deleteLocalProductPhoto`, `clearAllLocalProductPhotos`) in [product_photo_picker.dart](lib/features/catalog/application/product_photo_picker.dart) & [product_photo_picker_native.dart](lib/features/catalog/application/product_photo_picker_native.dart) and wired it into `updateProduct`, `deleteProduct`, and `_clearLocalAccountSettings` in [local_sales.dart](lib/infrastructure/database/local_sales.dart) (`AUD-021`).
- Included safe portable category settings (`product_categories_json`, `product_category_colors_json`) in `_exportSnapshot` and `restoreFromPayload` (`AUD-022`) so custom categories and badge colors survive cloud restore.
- Unified `ProductAnalyticsRow.isLowStock` (`<` threshold) in [analytics.dart](lib/features/analytics/domain/analytics.dart) and added opening-stock `unitCost` fallback in `_loadLatestPurchaseCosts()` so opening cost persists across reloads and triggers purchase cost-increase warnings (`AUD-023`).
- Verification: formatted all 6 touched Dart files, `flutter analyze` returned **0 issues**, all **159 / 159** tests passed (including new `AUD-022`/`AUD-023` test in [local_sales_test.dart](test/database/local_sales_test.dart)), and installed updated debug APK on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation. Release signing, hosted legal URLs, and Play Console setup intentionally deferred until final pre-release stage.

## 2026-12-18 | Master Android Audit Remediation Pass 2 (`AUD-009`, `AUD-013`, `AUD-015`, `AUD-025`)

- Wired all 4 missing POS-032 / POS-033 / POS-035 UI workflows (`AUD-009`):
  - **Restore Archived Products** in [products_page.dart](lib/features/catalog/presentation/products_page.dart) (`show-archived-products` bottom sheet + `restore-product-<name>` button).
  - **Customer Delete / Archive / Restore & Digital Overpayment Refund Settlement** in [customers_page.dart](lib/features/customers/presentation/customers_page.dart) (`delete-or-archive-customer`, `show-archived-customers`, `restore-customer-<nickname>`, and pending digital refund cards with `settle-refund-<id>`).
  - **Correct Expense (Mandatory Reason)** in [expenses_page.dart](lib/features/money/presentation/expenses_page.dart) (`correct-expense-<id>` + scrollable `ExpenseCorrectionReason` dialog).
- Localized all `VoidSaleReason`, `ReturnItemReason`, and `CostRevisionReason` labels in [history_page.dart](lib/features/history/presentation/history_page.dart) (`AUD-025`) and fixed a 101px small-phone `Row` overflow in the Return Items quantity dialog caught by our new widget test.
- Added `PopScope` unsaved-draft discard confirmation to multi-line `ReceiveStockPage` in [receive_stock_page.dart](lib/features/catalog/presentation/receive_stock_page.dart) (`AUD-013`).
- Added end-to-end SQLite-backed widget test suite [pass2_ui_and_history_test.dart](test/features/pass2_ui_and_history_test.dart) covering `HistoryPage`, `SaleCorrectionPage`, `CostCorrectionPage`, archived product restore, customer archive/restore + digital refund settlement, and expense correction (`AUD-015`).
- Verification: formatted all touched Dart files, `flutter analyze` returned **0 issues**, and all **158 / 158** tests passed.
- Remaining owner/external steps before Google Play submission: deploy updated [delete-account/index.ts](supabase/functions/delete-account/index.ts) to Supabase, generate `android/upload-keystore.jks` + `android/key.properties` (`AUD-002`), host Privacy Policy / Terms / Web Account Deletion over HTTPS (`AUD-003`), enable Supabase Custom SMTP + Leaked Password Protection, and run physical-device Internal Testing QA on `itel S688LN`.

## 2026-12-18 | Master Android Audit & P0/P1 Remediation Pass 1 (`AUD-001`–`AUD-018`, `AUD-020`, `AUD-024`–`AUD-026`, `AUD-029`–`AUD-030`)

- Completed the 12-report read-only Master Android Audit under `audit/` ([MASTER_AUDIT_REPORT.md](audit/MASTER_AUDIT_REPORT.md), [BUG_REPORT.md](audit/BUG_REPORT.md), [PRIORITIZED_FIX_PLAN.md](audit/PRIORITIZED_FIX_PLAN.md), etc.) and executed Remediation Pass 1 addressing the core P0/P1/P2 financial, security, database, lifecycle, and UI/UX findings:
  - **Financial & Inventory Integrity (`AUD-001`, `AUD-007`):** Added `_loadReturnAdjustments` in [local_sales.dart](lib/infrastructure/database/local_sales.dart) so resalable and damaged returns accurately deduct COGS, gross profit, unknown-cost sales, product sales, daily trend, peak hours, and product analytics across `dailySummary`, `buildReport`, and `buildAnalytics`. Guarded `returnSale` so resalable returns of untracked products (`tracked == 0`) never insert `stock_moves`.
  - **Security & Privacy (`AUD-003`, `AUD-004`, `AUD-005`, `AUD-006`, `AUD-011`, `AUD-016`, `AUD-017`):**
    - Disabled Android Auto Backup (`android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`) in [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) and [data_extraction_rules.xml](android/app/src/main/res/xml/data_extraction_rules.xml).
    - Upgraded Owner Lock PIN hashing to 20,000-iteration salted PBKDF2-HMAC-SHA256 with constant-time legacy SHA-256 fallback in [owner_lock.dart](lib/features/security/domain/owner_lock.dart); added 5-attempt 30s lockout, current-PIN verification before disabling/changing PIN, and `_busy`/`try-catch` guards in [owner_lock_page.dart](lib/features/security/presentation/owner_lock_page.dart); wired background/pause re-lock in [dashboard.dart](lib/features/dashboard/dashboard.dart).
    - Fixed `_clearLocalAccountSettings()` in [local_sales.dart](lib/infrastructure/database/local_sales.dart) to wipe all 21 non-`stores` business tables and all `app_settings` keys (including `rec_ack_seq`/`rec_generation`) on Sign-Out and Delete Account.
    - Added `PRAGMA table_info` column allowlisting and identifier quoting in `restoreFromPayload()` to eliminate SQL injection via crafted snapshot column keys.
    - Hardened [delete-account/index.ts](supabase/functions/delete-account/index.ts) to check all DB/Storage errors and recursively enumerate/purge all objects under `sari-pos-backups/${userId}/` (deploy to Supabase required before release).
    - Updated camera/product-photo, PBKDF2, and deletion-path disclosures in [PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md), [TERMS_OF_SERVICE.md](docs/TERMS_OF_SERVICE.md), and [settings_page.dart](lib/features/settings/presentation/settings_page.dart).
  - **Sync, Database & Network Resilience (`AUD-008`, `AUD-010`, `AUD-018`, `AUD-019`, `AUD-020`, `AUD-022`, `AUD-026`):**
    - Added serialized `_runSerializedSync` mutex and PHT `manilaDay` daily-point tracking (`rec_last_daily_key`) in [local_sales.dart](lib/infrastructure/database/local_sales.dart) so idle Dashboard refreshes perform 0 cloud uploads.
    - Enabled SQLite `PRAGMA journal_mode = WAL` and `PRAGMA busy_timeout = 5000` in [open_native.dart](lib/infrastructure/database/open_native.dart) and added 8 missing indexes (`cost_revisions(part_id)`, `return_lines`, `returns`, `stock_moves`, `debt_entries`, `price_changes`, `operations`) via `CREATE INDEX IF NOT EXISTS` in [database.dart](lib/infrastructure/database/database.dart).
    - Added 25s request timeouts, session refresh on `deleteAccountOnline`, and `TimeoutException`/`FunctionException`/429/5xx error mapping in [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart).
    - Paused Dashboard's 10s connectivity polling timer when backgrounded (`AppLifecycleState.paused`/`hidden`) and guarded `_loadLockState`/`_loadAccount` in [dashboard.dart](lib/features/dashboard/dashboard.dart).
  - **UI/UX, Android 15/12+ & Lifecycle (`AUD-012`, `AUD-013`, `AUD-014`, `AUD-024`, `AUD-025`, `AUD-026`, `AUD-029`, `AUD-030`):**
    - Added `AnnotatedRegion<SystemUiOverlayStyle>` and text-scale-aware header height in [design.dart](lib/app/design.dart), `restorationScopeId: 'sari_pos'` + `kDebugMode`-gated error logging in [main.dart](lib/main.dart), dark-mode badge/chip WCAG contrast fixes in [inventory_page.dart](lib/features/catalog/presentation/inventory_page.dart) and [dashboard.dart](lib/features/dashboard/dashboard.dart), scrollable input dialogs in [user_profile_page.dart](lib/features/settings/presentation/user_profile_page.dart), [categories_page.dart](lib/features/catalog/presentation/categories_page.dart), and [products_page.dart](lib/features/catalog/presentation/products_page.dart), 40×40dp `Semantics` color swatches, missing `tooltip`s in [history_page.dart](lib/features/history/presentation/history_page.dart), double-submit guard on shortage stock update in [payment.dart](lib/features/checkout/presentation/payment.dart), and torch `try/catch` + theme color in [native_barcode_scanner.dart](lib/features/catalog/application/native_barcode_scanner.dart).
    - Added Android Adaptive Icon ([ic_launcher.xml](android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml), [colors.xml](android/app/src/main/res/values/colors.xml)) and Android 12+ Light/Dark SplashScreen themes ([values-v31/styles.xml](android/app/src/main/res/values-v31/styles.xml), [values-night-v31/styles.xml](android/app/src/main/res/values-night-v31/styles.xml)).
- Verification: formatted all 19 touched Dart files, `flutter analyze` returned **0 issues**, and all **156 / 156** tests passed (including new regression tests for `AUD-001`, `AUD-005`, `AUD-006`, `AUD-007`, `AUD-008`, and `AUD-011` in [local_sales_test.dart](test/database/local_sales_test.dart), [security_and_corrections_test.dart](test/features/security_and_corrections_test.dart), and updated net-return assertion in [ui_audit_test.dart](test/ui_audit_test.dart)).
- Remaining unresolved / next (Remediation Pass 2 + Owner steps): wire the 4 missing POS-032/033/035 UI flows (`AUD-009`), add `history_page.dart` & `SupabaseCloudGateway` automated tests (`AUD-015`), add `PopScope` on non-checkout forms (`AUD-013`), redeploy hardened `delete-account` Edge Function to Supabase, and complete owner Play Store prerequisites (`android/key.properties` keystore `AUD-002`, hosted HTTPS Privacy Policy / Terms / Web Deletion URL `AUD-003`, Supabase SMTP + Leaked Password Protection).

## 2026-12-18 | Comprehensive UI/UX Polish (Plus Jakarta Sans + Inter, Contrast, Dark Mode, Nav & Components)

- Bundled offline **Plus Jakarta Sans** (headings, titles, hero cards & peso totals) and **Inter** (body, inputs, tables & labels) static `.ttf` fonts under `assets/fonts/` in [pubspec.yaml](pubspec.yaml), and established a formal `TextTheme` & `SariColorsX` typography scale (`displayStyle`, `titleStyle`, `strongStyle`, `amountStyle`, `kpiAmountStyle`, `labelStyle`, `captionStyle`) in [design.dart](lib/app/design.dart).
- Hardened Light & Dark Mode contrast and elevation in [design.dart](lib/app/design.dart): upgraded `textMuted` to WCAG AA (`#64748B` Light / `#94A3B8` Dark), added dedicated `heroBg`/`onHero` tokens (`#065F46` + `#F8FAFC` in Dark Mode), adapted `_SariStorefrontPainter` to Dark Mode, replaced hardcoded `color: error` with `context.colors.danger` across presentation screens, bumped `DemoPage` horizontal padding to `16px`, added concentric radius tokens (`corners` 16 / `controlCorners` 12 / `innerCorners` 10), subtle Light-mode `cardShadow`, `errorBorder`/`focusedErrorBorder`, floating `SnackBarThemeData`, and compact `dialogConfirmButtonStyle`.
- Removed redundant `OutlineInputBorder()` overrides across 17 form/dialog files so every input inherits the rounded theme uniformly.
- Upgraded navigation & screen ergonomics: added 1-word bilingual labels + filled/outlined active icons to `_GlobalBottomBar`, switched the center docked FAB icon to `Icons.point_of_sale_rounded`, kept top-left back arrows visible on bottom-nav tabs (`ProductsPage`, `CustomersPage`, `SettingsPage`) per owner preference, added crisp `130ms` fade tab transitions and a `View Analytics ›` affordance pill on the Dashboard hero card ([dashboard.dart](lib/features/dashboard/dashboard.dart)), fixed `'Developed by JhenX with '` in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart), added haptic feedback & animated quantity pills in [selection.dart](lib/features/checkout/presentation/selection.dart), polished [receipt.dart](lib/features/checkout/presentation/receipt.dart) with a circular checkmark halo and dashed dividers, and wired reusable `SariEmptyState` / `SariLoadingView` across Products, Inventory, Customers, Expenses, History, and Settings.
- Verification: formatted all Dart files (`dart format lib test`), `flutter analyze` returned 0 issues, and all 154/154 tests passed (including updated assertions in [widget_test.dart](test/widget_test.dart) and [ui_audit_test.dart](test/ui_audit_test.dart)); awaiting physical device visual confirmation on `itel S688LN`.

## 2026-12-18 | Remove Password Textbox Verification on Login Only

- Removed client-side password textbox verification on Login (`!_isRegister`) in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart): `_validatePassword` returns `null` on Login, `_onPasswordFocusChange` only runs on Register, and editing the password field on Login immediately clears any server-returned credential error (`Invalid email or password. Please try again.`), while keeping all Register password rules, strength indicator, and confirm-password checks unchanged.
- Updated `signInOnline` in [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart) to pass the entered password directly to Supabase Auth instead of throwing a client-side `< 6` character `ArgumentError`, while keeping `_requirePassword` intact for `registerOnline`.
- Verification: formatted all 3 touched Dart files, `flutter analyze` returned 0 issues, all 154/154 tests passed (including new Login no-verification and Register verification assertions in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation.

## 2026-12-17 | Separate Products (Catalog) & Inventory (Stock Operations)

- Added `UpdateProductInput`, `validateProductUpdateInput`, and `StoreProduct.needsInventoryAttention` in [product.dart](lib/features/catalog/domain/product.dart), and implemented transactional `updateProduct` (duplicate name/barcode safe, zero SQLite schema bump) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart).
- Built dedicated [inventory_page.dart](lib/features/catalog/presentation/inventory_page.dart) (`InventoryPage`: tracked/low-out/stock-value summary strip, **All** & **Low / Out** filters, **Receive Stock**, and tap-to-adjust stock cards opening `StockAdjustmentPage`) and [edit_product_page.dart](lib/features/catalog/presentation/edit_product_page.dart) (`EditProductPage`: photo move/crop, name, category dropdown, barcode scan, icon, favorite, threshold).
- Refactored `ProductsPage` & `ProductUnitsPage` ([products_page.dart](lib/features/catalog/presentation/products_page.dart)) into pure catalog management (**All** / **Favorites** + List/Grid toggle, pure catalog cards with 2-line wrapping product name, colored `CategoryBadge`, and selling price; **Edit Product**, **Delete / Archive**, and selling units on tap).
- Wired **Inventory** into the Dashboard drawer ([dashboard.dart](lib/features/dashboard/dashboard.dart)) with a live red attention count badge (`drawer-inventory-attention-count`) when tracked items are low or out/negative, pointed the Dashboard low-stock alert to `InventoryPage`, and kept the bottom navigation bar unchanged.
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, all 154/154 tests passed (including `updateProduct` SQLite test in [local_sales_test.dart](test/database/local_sales_test.dart) and Inventory drawer/Edit Product/POS-003/004/009/010 widget tests in [widget_test.dart](test/widget_test.dart) & [ui_audit_test.dart](test/ui_audit_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation.

## 2026-12-17 | Decluttered Product Cards & Owner-Selectable Category Colors

- Added an 8-color Light/Dark-mode category badge palette (`emerald`, `sky`, `amber`, `orange`, `rose`, `violet`, `teal`, `slate`) with starter category defaults in [product_category.dart](lib/features/catalog/domain/product_category.dart), persisted via `app_settings` (`product_category_colors_json`) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) (zero SQLite schema bump).
- Added the reusable `CategoryBadge` widget and 8-swatch color picker to `CategoriesPage` and the quick-add/edit category dialogs in [categories_page.dart](lib/features/catalog/presentation/categories_page.dart).
- Simplified `_ProductCard` (List view) in [products_page.dart](lib/features/catalog/presentation/products_page.dart) into a clean 2-line layout (avatar, name + favorite star, compact stock/low-stock pill + small colored `CategoryBadge`, right-aligned tabular price; pack units, avg cost, and barcode hidden from the list card) and added a top summary card to `ProductUnitsPage` so all details remain clear on tap.
- Verification: formatted all 7 touched Dart files, `flutter analyze` returned 0 issues, all 152/152 tests passed (including category color persistence & picker assertions in [local_sales_test.dart](test/database/local_sales_test.dart) and [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation.

## 2026-12-17 | Product Category Dropdown & Category Management

- Added pure-Dart category helpers and starter sari-sari defaults (`Drinks`, `Snacks`, `Coffee`, `Canned Goods`, `Noodles`, `Personal Care`, `Household`, `Rice & Cooking`) in [product_category.dart](lib/features/catalog/domain/product_category.dart).
- Added `listProductCategories`, `addProductCategory`, `renameProductCategory` (updates matching products atomically), and `deleteProductCategory` (clears matching products' category to `NULL` / Uncategorized while keeping products and sales history intact) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) using `app_settings` + `products.category` (zero SQLite schema bump).
- Built bilingual `CategoriesPage` and `showQuickAddCategoryDialog` in [categories_page.dart](lib/features/catalog/presentation/categories_page.dart), replaced the free-text category field in `AddProductPage` ([products_page.dart](lib/features/catalog/presentation/products_page.dart)) with a dropdown featuring **`+ Add new category...`** + inline **Manage** (`Icons.tune`) button, and added **Product Categories** under **Store & Cloud** in [settings_page.dart](lib/features/settings/presentation/settings_page.dart).
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, all 152/152 tests passed (including [product_category_test.dart](test/features/product_category_test.dart), SQLite tests in [local_sales_test.dart](test/database/local_sales_test.dart), and dropdown/manage widget tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation.

## 2026-12-17 | Interactive Product Photo Move & Crop

- Added pure-Dart crop geometry helpers (`computeCoverScale`, `computeInitialCoverMatrix`, `clampCropTransform`, `zoomTransformAroundCenter`, `computeSourceCropRect`) in [photo_crop.dart](lib/features/catalog/domain/photo_crop.dart).
- Extended `ProductPhotoPicker` ([product_photo_picker.dart](lib/features/catalog/application/product_photo_picker.dart) and [product_photo_picker_native.dart](lib/features/catalog/application/product_photo_picker_native.dart)) with `pickImageBytes` (up to `1280×1280`, quality `88`) and `saveImageBytes` (persisting cropped `512×512` PNGs under `<appDocs>/product_photos/` with zero SQLite schema bump).
- Built the bilingual in-app `ProductPhotoCropPage` ([product_photo_crop_page.dart](lib/features/catalog/presentation/product_photo_crop_page.dart)) with drag-to-move, pinch-to-zoom, one-handed **Zoom − / Reset / Zoom +** controls, a square crop frame with circular `ProductAvatar` preview guide, and `dart:ui` direct pixel cropping; wired it into `AddProductPage` ([products_page.dart](lib/features/catalog/presentation/products_page.dart)) with an **Adjust** button (and tappable preview) to re-crop before saving.
- Verification: formatted all 7 touched Dart files, `flutter analyze` returned 0 issues, all 148/148 tests passed (including 4 new unit tests in [photo_crop_test.dart](test/features/photo_crop_test.dart) and updated `AddProductPage` crop/adjust/cancel widget tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual confirmation.

## 2026-12-17 | Fix DemoPage Header Title & Sync Icon Overlap

- Replaced the fixed-padding `Stack` header in [design.dart](lib/app/design.dart) with `NavigationToolbar(centerMiddle: true, middleSpacing: 8)` inside `DemoPage`, so long titles and active `_SpinningSyncIcon` + `trailing` actions never overlap on narrow screens.
- Verification: formatted touched Dart files, `flutter analyze` returned 0 issues, all 144/144 tests passed (including new narrow-screen overlap regression test in [widget_test.dart](test/widget_test.dart)), and hot-reloaded on physical `itel S688LN` (`1557525595001075`, Android 15); awaiting owner visual check.

## 2026-12-17 | Add Product Photo, Optional Unit Cost & Barcode Scan

- Added `image_picker: ^1.1.2` in [pubspec.yaml](pubspec.yaml) and built web-safe conditional `ProductPhotoPicker` ([product_photo_picker.dart](lib/features/catalog/application/product_photo_picker.dart)) + shared `ProductAvatar` ([product_icons.dart](lib/features/catalog/presentation/product_icons.dart)) storing compressed local JPEGs under `file:<appDocs>/product_photos/` with automatic category-icon fallback on Web or cross-device restore (zero SQLite schema bump).
- Extended [product.dart](lib/features/catalog/domain/product.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) with optional integer-centavo `unitCost` on `NewProductInput` (initializing opening `stock_moves.value_delta = openingStock * unitCost` for tracked products without inventing `0` when left blank).
- Updated `AddProductPage`, `ProductsPage`, `ProductUnitsPage` ([products_page.dart](lib/features/catalog/presentation/products_page.dart)), [selection.dart](lib/features/checkout/presentation/selection.dart), and [dashboard.dart](lib/features/dashboard/dashboard.dart) with Camera/Gallery/Remove product photo controls, Unit Cost input with live profit-per-piece preview, and barcode scan buttons (`scan-product-barcode`, `scan-pack-barcode`).
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, all 143/143 tests passed (including new unit, SQLite, and widget tests in [product_test.dart](test/features/product_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart)), and restarted live debug on physical `itel S688LN` (`1557525595001075`, Android 15).

## 2026-12-17 | Products Page Single-Row Toolbar & List/Grid View Toggle

- Replaced the wrapping chip toolbar in [products_page.dart](lib/features/catalog/presentation/products_page.dart) with a full-width aligned 3-button row (`_ProductToolbarButton`: **All**, **Low stock**, **Receive Stock**) that never wraps or clips even on 320px screens.
- Added an item-count summary row below the toolbar with a right-aligned 2-icon **List | Grid** segmented pill (`_ViewModeToggle`, defaulting to List view) and a 2-column `_ProductGridCard` view matching Sari POS's card styling and low-stock borders.
- Verification: formatted touched Dart files, `flutter analyze` returned 0 issues, all 141/141 tests passed (including new `ProductsPage` alignment & List/Grid toggle coverage in [widget_test.dart](test/widget_test.dart)), and hot-reloaded on physical `itel S688LN` (`1557525595001075`, Android 15).

## 2026-12-17 | Active-Only Sync Indicator & Silent Post-Login Restore

- Removed the post-login `"Welcome back! Latest cloud backup restored."` SnackBar from [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart) while preserving silent background restore and the Dashboard owner greeting (`dashboard-greeting`).
- Added a global reference-counted `SyncActivity` tracker ([sync_activity.dart](lib/core/sync_activity.dart)) wired into the shared `DemoPage` header ([design.dart](lib/app/design.dart)) and all cloud sync operations (`autoSyncIfEligible`, `backupNow`, `syncPlanWithCloud`, `restoreFromCloud` in [local_sales.dart](lib/infrastructure/database/local_sales.dart) and [dashboard.dart](lib/features/dashboard/dashboard.dart)), so the spinning sync icon (`ValueKey('sync-active-indicator')`) appears automatically in the header of whichever screen is open (to the left of the online/offline indicator on Dashboard) whenever any sync runs and hides as soon as it completes.
- Verification: formatted touched Dart files, `flutter analyze` returned 0 issues, all 140/140 tests passed (including new no-snackbar and active-sync-icon widget tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15).

## 2026-12-17 | Login & Registration On-Blur Validation, Password Visibility & Strength Indicator

- Added pure Dart password policy and strength evaluator in [password_policy.dart](lib/features/auth/domain/password_policy.dart) (requiring 8–72 chars with at least 1 letter & 1 number for new registrations while rating `Weak` / `Fair` / `Good` / `Strong` across 4 bars; existing 6+ char accounts remain able to log in).
- Updated `LoginPage` in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart) with `FocusNode` on-blur validation (immediate inline warnings when leaving Email, Password, or Confirm Password, clearing live once fixed), eye-icon visibility toggles on Password & Confirm Password, inline wrong-credential error directly below the Password textbox on Login, a 4-bar + checklist Password Strength Indicator shown only in Register mode, and `SingleChildScrollView` so form fields stay mounted while scrolling.
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, all 139/139 tests passed (including [password_policy_test.dart](test/features/password_policy_test.dart) and new Login/Register UX widget tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15).

## 2026-12-17 | Login Page Storefront Hero Card & Centered Footer

- Extracted shared `SariStorefrontArtwork` (`CustomPainter`) and `kAppVersion = 'v1.0.0'` into [design.dart](lib/app/design.dart) and reused them across [dashboard.dart](lib/features/dashboard/dashboard.dart), [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart), and [settings_page.dart](lib/features/settings/presentation/settings_page.dart).
- Replaced the old `LoginPage` header card in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart) with the Dashboard-style emerald storefront hero card (`Welcome to SariPOS` + `Log in to your store` / `Create your store account`), preserving all Login, Register, and Forgot Password behavior.
- Added the centered Login Page footer (`Develop by JhenX with ♥` + `v1.0.0`) using `Icons.favorite` and `kAppVersion`.
- Verification: formatted all 5 touched files, `flutter analyze` returned 0 issues, all 135/135 tests passed (including updated `AuthGate` assertions in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15).

## 2026-12-17 | Offline Sales & Product Analytics (Premium / Free Trial)

- Added pure Dart analytics domain models and integer-centavo calculations in [analytics.dart](lib/features/analytics/domain/analytics.dart) (`StoreAnalytics`, `SalesTrendPoint`, `HourlySalesBucket`, `PaymentMixSlice`, `ProductAnalyticsRow`, `CategorySalesRow`, `SlowMoverRow`, `previousPeriodRange`, `percentChange`, `buildContinuousDailyTrend`, `buildPaymentMix`, `buildCategoryBreakdown`, and `formatHourLabel`).
- Added `buildAnalytics` to [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and implemented offline SQLite aggregation queries in [local_sales.dart](lib/infrastructure/database/local_sales.dart) (zero schema bump): voided-sale exclusion, return & cost-revision awareness, period-over-period comparisons, gap-filled daily trend, PHT (UTC+8) peak selling hours, payment mix, product rankings, category breakdown, slow movers, and restock priority.
- Built lightweight custom-painted tappable **Bar Charts** (`SalesBarChart`, `PeakHoursBarChart`) and `PaymentMixBar` in [analytics_charts.dart](lib/features/analytics/presentation/analytics_charts.dart) and two-tab `AnalyticsPage` (`Sales` | `Products`) in [analytics_page.dart](lib/features/analytics/presentation/analytics_page.dart) with filter chips (**Today**, **Yesterday**, **This week**, **This month**, **Last 7 days**, **Last month**, **Custom**) and a **Premium-only** upgrade gate for Free accounts (unlocked for Paid Premium, 60-day Free Trial, and Offline Grace).
- Wired **Analytics** into [dashboard.dart](lib/features/dashboard/dashboard.dart) under `RECORDS` in the hamburger drawer (showing a gold `Premium` lock badge when on Free tier) plus one-tap access from the Dashboard **"Today's sales"** hero card, and added Analytics to the Free vs. Premium comparison table in [subscription_plan_page.dart](lib/features/cloud/presentation/subscription_plan_page.dart).
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, all 135/135 tests passed (including [analytics_test.dart](test/features/analytics_test.dart), SQLite tests in [local_sales_test.dart](test/database/local_sales_test.dart), and Free-gate / Free-Trial widget tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15).
- Unresolved / next: owner visual confirmation on `itel S688LN`; pre-submission release steps remain unchanged.

## 2026-12-17 | Drawer Subscription Status Badge & Live Count Badges

- Added a tappable subscription status badge directly beneath **"Store ledger"** in the Dashboard navigation drawer ([dashboard.dart](lib/features/dashboard/dashboard.dart)), tracking live `PlanEntitlement` alongside `AccountBinding` and refreshing on navigation return or connectivity changes.
- Mapped entitlement states to concise bilingual pills: `Premium - Free Trial` (`trialActive`), `Premium` (`paidActive`), `Premium - X Days left` (`trialGrace` / `paidGrace`), and `Free` (`trialExpired` / `paidExpired` / `setupIncomplete`); tapping the badge opens `SubscriptionPlanPage`.
- Added live active-count badges (`trailing` pills with tabular digits, hidden when `0`) to **Products** and **Customers** in the Dashboard drawer ([dashboard.dart](lib/features/dashboard/dashboard.dart)), refreshing automatically on return from Products, Customers, Settings, cloud restore, and bottom-nav transitions.
- Verification: formatted touched Dart files, `flutter analyze` returned 0 issues, all 128/128 tests passed (including drawer subscription badge and live count badge tests in [widget_test.dart](test/widget_test.dart)), and hot-restarted on physical `itel S688LN` (`1557525595001075`, Android 15).
- Unresolved / next: owner visual confirmation on `itel S688LN`; pre-submission release steps (keystore, hosted legal URLs, Supabase SMTP/leaked-password protection, Play Internal Testing) remain unchanged.

## 2026-12-16 | User Profile & Subscription Plan Management

- Added pure Dart indicative Premium price (`kPremiumMonthlyPriceCentavos = 9900`, ₱99.00/month) and monotonic countdown helpers (`remainingDays`, `graceRemainingDays`, `backupTransitionRemainingDays`) to [plan_entitlements.dart](lib/features/cloud/domain/plan_entitlements.dart), plus `updateUserProfile` in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) (no SQLite or Supabase schema bump required).
- Built [user_profile_page.dart](lib/features/settings/presentation/user_profile_page.dart) (`UserProfilePage`: owner initials avatar, editable owner name with offline fallback + Supabase sync, read-only email and linked store, member-since date, **Reset Password**, **Log Out** with pending-backup warning, and **Delete Account** with `DELETE` confirmation).
- Built [subscription_plan_page.dart](lib/features/cloud/presentation/subscription_plan_page.dart) (`SubscriptionPlanPage`: current plan hero card with active trial progress bar and grace/recovery countdowns, indicative ₱99.00/month Premium card, **Sync Plan Status**, Play Store / App Store billing readiness dialog, Free vs. Premium comparison table, and offline-grace/no-data-loss guidance).
- Updated [settings_page.dart](lib/features/settings/presentation/settings_page.dart) with dedicated **Account & Profile** (`User Profile`, `Subscription & Plan`) and **Store & Cloud** (`Store Profile` scoped strictly to store name, `Cloud Backup & Restore`) sections.
- Verification: formatted all touched Dart files, `flutter analyze` returned 0 issues, and all 126/126 tests passed (including new countdown/pricing unit tests in [plan_and_cloud_test.dart](test/features/plan_and_cloud_test.dart) and User Profile / Subscription Plan widget tests in [widget_test.dart](test/widget_test.dart)).
- Unresolved / next: physical device UI check on small Android/iOS screens; real Google Play Billing / App Store IAP integration remains deferred until before Day 60 trial expiry.

## 2026-12-16 | Production-readiness hardening (Android `ph.saripos.app`, Supabase security, account lifecycle, clean seed & auto-sync)

- Configured Android production identity and release pipeline: updated `namespace` and `applicationId` to `ph.saripos.app` in [build.gradle.kts](android/app/build.gradle.kts), moved `MainActivity.kt` to [MainActivity.kt](android/app/src/main/kotlin/ph/saripos/app/MainActivity.kt), added `android/key.properties` signing support + [key.properties.example](android/key.properties.example), ignored keystore files in [.gitignore](.gitignore), enabled R8 minification & resource shrinking with [proguard-rules.pro](android/app/proguard-rules.pro), updated [pubspec.yaml](pubspec.yaml) description, and replaced default Flutter icons with branded Sari POS mipmap launcher icons.
- Hardened Supabase entitlements: applied [20261216000001_harden_store_entitlements.sql](supabase/migrations/20261216000001_harden_store_entitlements.sql) on live project `xjckrrmncwqsmlxcjodm` so `authenticated` clients can never mutate `paid_expires_at` or forge `trial_starts_at`/`trial_ends_at`, removed client-side `paid_expires_at` writes from [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart), and confirmed 0 database/RLS lints via `get_advisors(security)`.
- Implemented Google Play–mandated account lifecycle and legal compliance: deployed live Supabase Edge Function `delete-account` ([index.ts](supabase/functions/delete-account/index.ts), `verify_jwt: true`), wired `requestPasswordReset` and `deleteAccountOnline` across [cloud_gateway.dart](lib/features/cloud/application/cloud_gateway.dart), [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart), [store_workspace.dart](lib/features/catalog/application/store_workspace.dart), and [local_sales.dart](lib/infrastructure/database/local_sales.dart), added **Forgot password?** to [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart), added **Delete Account** (typing `DELETE` confirmation) plus offline **Privacy Policy** / **Terms of Service** dialogs to [settings_page.dart](lib/features/settings/presentation/settings_page.dart), and drafted [PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) and [TERMS_OF_SERVICE.md](docs/TERMS_OF_SERVICE.md).
- Cleaned fresh production installs & enabled true automatic sync: added `seedDemoData` to [database.dart](lib/infrastructure/database/database.dart) (set `false` with `sari_pos.sqlite` in [open_native.dart](lib/infrastructure/database/open_native.dart) so new stores start empty while preserving test fixtures), wired throttled non-blocking `autoSyncIfEligible` on connectivity regain, app resume, and refresh in [dashboard.dart](lib/features/dashboard/dashboard.dart), and added global `FlutterError` / `PlatformDispatcher` handlers in [main.dart](lib/main.dart).
- Verification: formatted all 71 Dart files, `flutter analyze` returned 0 issues, all 123/123 tests passed (including new SQLite empty-seed / `deleteAccount` tests in [local_sales_test.dart](test/database/local_sales_test.dart) and Forgot Password / Privacy Policy / Delete Account widget tests in [widget_test.dart](test/widget_test.dart)), and `flutter build appbundle --release` succeeded (`build\app\outputs\bundle\release\app-release.aab`, 70.3 MB).
- Remaining pre-submission owner steps: generate real upload keystore (`android/key.properties`), replace placeholder support email & host Privacy Policy / Terms URLs for Google Play Console, enable Supabase Auth Leaked Password Protection + custom SMTP, run physical Internal Testing QA (camera scan, biometrics, share sheet, live password reset & account deletion), and integrate Play Billing before Day 60 trial expiry.

## 2026-12-15 | Phase 6 · POS-027 Automatic uploads, POS-028 Trial & plan entitlements, and live Supabase wiring

- Provisioned live Supabase project `sari-pos` (`xjckrrmncwqsmlxcjodm`, `ap-southeast-1`, `https://xjckrrmncwqsmlxcjodm.supabase.co`) and applied [20261215000001_sari_pos_cloud_schema.sql](supabase/migrations/20261215000001_sari_pos_cloud_schema.sql): `public.stores` (with immutable `trial_starts_at`/`trial_ends_at` trigger), `public.store_backups`, private Storage bucket `sari-pos-backups`, and `TO authenticated` owner-scoped RLS policies across tables and storage (`get_advisors(security)` returned 0 lints).
- Added pure Dart POS-028 plan, 60-day trial, 7-day monotonic offline grace, and independent 30-day paid-expiry backup transition evaluator in [plan_entitlements.dart](lib/features/cloud/domain/plan_entitlements.dart).
- Extended [cloud_gateway.dart](lib/features/cloud/application/cloud_gateway.dart), [store_workspace.dart](lib/features/catalog/application/store_workspace.dart), and [local_sales.dart](lib/infrastructure/database/local_sales.dart) with `uploadPremiumBackup` (atomic `auto_latest` + 30-daily-point rolling retention), `pruneExpiredPaidBackups`, `completeStoreSetup`, `updateStoreProfile`, `getPlanEntitlement`, `syncPlanWithCloud`, `applyPaidSubscription`, `autoSyncIfEligible`, and `listCloudBackups` on schema v11.
- Added `supabase_flutter` (`2.18.5`), [supabase_config.dart](lib/infrastructure/supabase/supabase_config.dart) (using the modern publishable key with `--dart-define` overrides), [supabase_cloud_gateway.dart](lib/infrastructure/supabase/supabase_cloud_gateway.dart) (including explicit `BackupConflict.emailConfirmationRequired` handling), and `android.permission.INTERNET` in [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml), wired offline-safely in [main.dart](lib/main.dart).
- Updated [cloud_backup_page.dart](lib/features/cloud/presentation/cloud_backup_page.dart) with password field for Supabase Auth, clear email-confirmation guidance, Plan & Trial status card, **Complete Setup**, **Auto-Sync Pending Now**, **Sync Plan & Check Cloud Versions**, and selectable Cloud Recovery Points.
- Formatted all 62 Dart files, ran `flutter analyze` with no issues, and passed all 117 tests across 12 test files, including [plan_and_cloud_test.dart](test/features/plan_and_cloud_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart).
- Built `build\app\outputs\flutter-apk\app-release.apk` (60.7 MB), installed on physical `itel S688LN` (`1557525595001075`, Android 15), and received owner confirmation after live Supabase verification.
- Wired native OS plugins (`share_plus 13.3.1`, `mobile_scanner 7.5.1`, `local_auth 3.0.3`):
  - Native OS share sheet in [report_exporter.dart](lib/features/reports/application/report_exporter.dart) and [reports_page.dart](lib/features/reports/presentation/reports_page.dart).
  - Native camera barcode scanner with torch toggle, permission-denied fallback, and manual barcode entry in [native_barcode_scanner.dart](lib/features/catalog/application/native_barcode_scanner.dart).
  - Native biometric unlock in [native_biometric_authenticator.dart](lib/features/security/application/native_biometric_authenticator.dart) with `FlutterFragmentActivity` in [MainActivity.kt](android/app/src/main/kotlin/com/example/sari_pos/MainActivity.kt) and `CAMERA` / `USE_BIOMETRIC` permissions in [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml), wired in [main.dart](lib/main.dart).
  - Formatted all 64 Dart files, ran `flutter analyze` (0 issues), passed all 117 tests, rebuilt `app-release.apk` (77.1 MB), and installed on physical `itel S688LN` (pending device confirmation of camera scan, biometric unlock, and OS share sheet).
- Replaced Dashboard bubble shortcuts with a categorized hamburger `Drawer` (flat 7-item list: Products, Customers, Expenses, Cash Drawer, Reports, History, Settings) in [dashboard.dart](lib/features/dashboard/dashboard.dart) and [design.dart](lib/app/design.dart), moved the language toggle out of the header into a tailored [settings_page.dart](lib/features/settings/presentation/settings_page.dart) (Store Profile editing, Account/Plan/Cloud Backup, Owner Lock + Lock Now, Language, About), formatted 65 Dart files, passed `flutter analyze` (0 issues) and 117/117 tests, rebuilt `app-release.apk` (77.2 MB), and installed on physical `itel S688LN`.
- Added startup `AuthGate`, `LoginPage` (with `"Don't have an account? Register here."`, duplicate-email validation via Supabase `already registered` + empty-identities check, and automatic latest cloud backup restore on sign-in), `OnboardingPage` (Your Name + Store Name with Settings notice, completing setup & starting the 60-day trial), `owner_name` column migration ([20261215000002_add_owner_name_to_stores.sql](supabase/migrations/20261215000002_add_owner_name_to_stores.sql)), Store Profile editing (owner name + store name), and **Log Out** with pending-backup warning in [auth_gate.dart](lib/features/auth/presentation/auth_gate.dart) and [settings_page.dart](lib/features/settings/presentation/settings_page.dart).
- Formatted all 66 Dart files, ran `flutter analyze` (0 issues), passed all 118 tests, rebuilt `build\app\outputs\flutter-apk\app-release.apk` (77.3 MB), and installed on physical `itel S688LN` (`1557525595001075`, Android 15).
- Remaining optional checks: accessibility checks and future web owner dashboard.

## 2026-12-15 | Phase 4 acceptance & Phase 5 · POS-025 Registration & POS-026 Manual backup and restore

- Logged owner acceptance of the Phase 4 (`POS-024`) internal trading-day trial on physical `itel S688LN` (`1557525595001075`, Android 15, v11 release APK) covering `POS-002`–`POS-024` and `POS-032`–`POS-035`.
- Added pure Dart account binding, recovery state, email validation, and canonical SHA-256 `StoreSnapshot` serialization/verification in [backup_and_account.dart](lib/features/cloud/domain/backup_and_account.dart) (rejecting CSV/PDF report exports, tampered checksums, wrong owner accounts, and unsupported schema versions).
- Added the `CloudGateway` abstraction and `SimulatedCloudGateway` in [cloud_gateway.dart](lib/features/cloud/application/cloud_gateway.dart) enforcing online-only registration/backup/restore, owner isolation, atomic upload replacement (interrupted uploads preserve the prior complete backup), and free-plan latest-only retention.
- Extended [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) with `getAccountBinding`, `registerOnlineAccount`, `getRecoveryState`, `backupNow`, `restoreFromCloud`, and `restoreFromPayload` using existing schema v11 (`app_settings` for local binding/recovery cursor; full 22-table snapshot export excluding `app_settings`; transactional atomic restore with `PRAGMA foreign_key_check`).
- Built [cloud_backup_page.dart](lib/features/cloud/presentation/cloud_backup_page.dart) (`CloudBackupPage` with first-use connectivity notice, email + store name registration, last backup timestamp, pending changes counter, **Back Up Now**, and **Restore from Cloud** confirmation) and wired the Dashboard **Backup** shortcut in [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Formatted all 58 Dart files, ran `flutter analyze` with no issues, and passed all 110 tests across all 11 test files, including [local_sales_test.dart](test/database/local_sales_test.dart) (offline registration block, online registration + offline restart/cash sale, Backup 1 -> Backup 2 -> interrupted Backup 3 keeps Backup 2, cross-account block, CSV/PDF export rejection, and full restore onto a fresh SQLite database) and [widget_test.dart](test/widget_test.dart).
- Still unverified: live Supabase Auth & Storage adapter (`SupabaseCloudGateway`), physical replacement-phone restore test, native biometric/share/camera plugins, and accessibility checks. Automatic uploads and trial/plan access await Phase 6 (`POS-027`–`POS-028`).

## 2026-12-15 | Phase 3 completion · POS-032 Archives, POS-033 Digital overpayments, POS-034 Historical cost corrections & POS-035 Correction reasons

- Added pure Dart domain models and rules in [phase3_extensions.dart](lib/features/history/domain/phase3_extensions.dart), extended [product.dart](lib/features/catalog/domain/product.dart) and [customer.dart](lib/features/customers/domain/customer.dart) with `archivedAt`, `SavedRepayment.refundOwed`, and allowed digital overpayments (`received >= applied`).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 11 with transactional `v1–v10 -> v11` migration: added `products.archived_at`, `customers.archived_at`, `refunds`, `settlements`, `cost_revisions`, `'refund_settlement'`, `'cost_revision'`, and `'expense_correction'` operation kinds, `cost_revisions`-aware `dailyCostSummary`, and `expense_correction`-aware `dailyExpensesSummary`.
- Implemented `deleteProduct`/`archiveProduct`/`restoreProduct`, `deleteCustomer`/`archiveCustomer`/`restoreCustomer` (POS-032), digital overpayment refund tracking & one-time `settleDigitalRefund` with net digital movement reporting (POS-033), `listUnknownCostParts` & `applyCostRevision` updating original-period reports/exports while preserving unselected sales (POS-034), and mandatory-reason `correctExpense` (POS-035) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart).
- Added `CostCorrectionPage` (select missing-cost lines, preview revised cost/profit, cancel or confirm with required reason) wired into [history_page.dart](lib/features/history/presentation/history_page.dart).
- Formatted all 55 Dart files, ran `flutter analyze` with no issues, and passed all 102 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [cash_and_expenses_test.dart](test/features/cash_and_expenses_test.dart), [reports_test.dart](test/features/reports_test.dart), [security_and_corrections_test.dart](test/features/security_and_corrections_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering unused delete vs. open-balance block vs. resolved archive/restore; GCash & Maya ₱200-on-₱180 overpayment + single settlement; 21×₱12 unknown cost -> 20 selected @ ₱8 => ₱160 cost, ₱80 profit, 1 flagged; and mandatory correction reasons), and [widget_test.dart](test/widget_test.dart).
- Built `build\app\outputs\flutter-apk\app-release.apk` (57.5 MB) and installed on physical `itel S688LN` (`1557525595001075`, Android 15 / API 35) ready for Phase 4 (`POS-024`) offline trading-day review.
- Still unverified: physical Android/iOS device trial (`POS-024` internal trading day in airplane mode), native biometric/share/camera plugins, and accessibility checks. Cloud registration, backup/restore, and plan access await Phases 5–6 (`POS-025`–`POS-028`).

## 2026-12-15 | Increment 6 · POS-021 Owner lock, POS-022 Voids & returns & POS-023 Financial history

- Added pure Dart offline PIN validation, salted SHA-256 hashing, `OwnerLockConfig`, and injectable `BiometricAuthenticator` in [owner_lock.dart](lib/features/security/domain/owner_lock.dart), plus void/return reason enums, debt-first return settlement (`settleReturnAgainstDebt`), and financial history models in [corrections_and_history.dart](lib/features/history/domain/corrections_and_history.dart).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 10 with transactional `v1–v9 -> v10` migration: added `returns`, `return_lines`, `app_settings`, `'sale_void'` and `'sale_return'` operation/stock kinds, `'sale_void'` and `'return_credit'` debt kinds, `dailyReturnsSummary`, and voided-sale exclusions in `dailySalesSummary` / `dailyCostSummary` / `buildReport`.
- Implemented `getOwnerLockConfig`, `saveOwnerLockConfig`, `getSaleDetail`, `voidSale` (restoring stock & debt once and rejecting duplicate voids), `returnSale` (resalable-only stock restoration, cumulative return cap, and debt-first settlement across combined customer utang), and `listFinancialHistory` (showing linked references and price changes `old → new`) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart).
- Built [owner_lock_page.dart](lib/features/security/presentation/owner_lock_page.dart) (`OwnerLockOverlay` & `OwnerLockSettingsPage` with no employee setup) and [history_page.dart](lib/features/history/presentation/history_page.dart) (`HistoryPage` & `SaleCorrectionPage` for voids and returns), wired into [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Formatted all 54 Dart files, ran `flutter analyze` with no issues, and passed all 97 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [cash_and_expenses_test.dart](test/features/cash_and_expenses_test.dart), [reports_test.dart](test/features/reports_test.dart), [security_and_corrections_test.dart](test/features/security_and_corrections_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering PIN persistence, the 12-bottle void + replacement scenario with duplicate-void rejection, the 3-sachet resalable + damaged return scenario, the ₱500 utang / ₱200 collection / ₱80 sale / ₱400 debt-first return scenario, and post-restart financial history with price changes), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native biometric plugin (`local_auth`), native OS share-sheet plugin, native camera barcode plugin, and accessibility checks.

## 2026-12-15 | Increment 5 · POS-016–POS-020 Reports, filters & offline export

- Added pure Dart report models, all 7 date presets (`today`, `yesterday`, `last7Days`, `thisWeek`, `thisMonth`, `lastMonth`, `custom`), and the free-plan calendar cutoff (`freeReportCutoffDate` / `clampRangeForPlan`: first day of previous month through current month to date) in [reports.dart](lib/features/reports/domain/reports.dart).
- Added pure Dart offline RFC-4180 CSV and valid PDF 1.4 (`%PDF-1.4`) generators in [report_export.dart](lib/features/reports/domain/report_export.dart) and injectable [report_exporter.dart](lib/features/reports/application/report_exporter.dart), preserving date ranges, totals, plan cutoff notices, and missing-cost warnings across both formats with zero network or external font dependencies.
- Implemented `buildReport` in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart) covering all 8 MVP reports (Sales, Profit & Loss, Payment Breakdown, Expenses by Category, Utang, Cash Movement, Product Sales, and Inventory) without requiring a schema bump beyond v9.
- Built [reports_page.dart](lib/features/reports/presentation/reports_page.dart) with preset chips, custom date-range picker, free-plan cutoff banner, missing-cost warning, and offline **Export CSV** / **Export PDF** actions, wired to the Dashboard **Reports** shortcut in [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Formatted all 49 Dart files, ran `flutter analyze` with no issues, and passed all 89 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [cash_and_expenses_test.dart](test/features/cash_and_expenses_test.dart), [reports_test.dart](test/features/reports_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (verifying all 8 reports against transactions, single-day custom vs. today preset parity, and the Jan 15, 2027 / Dec 1, 2026 free vs. premium boundary excluding Nov 30 on free), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native OS share-sheet plugin integration (`share_plus`), native camera barcode plugin, and accessibility checks.

## 2026-12-15 | Increment 4 · POS-013 Expenses, POS-014 Drawer reconciliation & POS-015 Owner movements

- Added pure Dart expense, drawer count, and owner movement validation and models in [cash_and_expenses.dart](lib/features/money/domain/cash_and_expenses.dart), and extended [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart) with `openingCash`, `closingCash`, `expectedCash`, `closingVariance`, `ownerCapitalIn`, `ownerCashWithdrawals`, and `withdrawalInKind`.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 9 with transactional `v1–v8 -> v9` migration: added `expenses`, `owner_moves`, `day_counts`, `'expense'`, `'day_count'`, and `'owner_move'` operation kinds, `'personal_consumption'` on `stock_moves.adjustment_kind` (kept separate from inventory losses), and daily/history queries for all three.
- Implemented `recordExpense`, `listExpenses`, `setOpeningCash`, `setClosingCash`, `recordOwnerCashMove`, `recordPersonalConsumption`, and `listOwnerMoves` in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart), wiring cash-only expenses, owner capital/withdrawals, and explicit-zero vs. skipped opening cash into `dailySummary`.
- Built [expenses_page.dart](lib/features/money/presentation/expenses_page.dart) (cash preselected, automatic timestamp, optional notes) and [cash_drawer_page.dart](lib/features/money/presentation/cash_drawer_page.dart) (optional opening/closing counts with variance comparison, capital/withdrawal cash moves, and personal stock consumption at cost), wired to [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Formatted all 44 Dart files, ran `flutter analyze` with no issues, and passed all 84 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [cash_and_expenses_test.dart](test/features/cash_and_expenses_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering ₱30 cash + ₱40 GCash expenses, the full ₱1,650 expected-cash reconciliation scenario, skipped vs. explicit-zero opening cash + skipped closing, and ₱500 capital / ₱100 withdrawal / ₱15 personal consumption), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native camera barcode plugin, and accessibility checks. Reports and PDF/CSV sharing await POS-016–POS-020.

## 2026-12-15 | POS-012 Utang & collections

- Extended [customer.dart](lib/features/customers/domain/customer.dart) with `calculateCashRepayment` (`applied = min(received, debt)`, `changeGiven = received - applied`), `RepaymentInput`, `SavedRepayment`, `RepaymentReversalReason`, `RepaymentReversalInput`, and `RepaymentConflict`, and extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with explicit `splitToUtang` support for one immediate method (`Cash`, `GCash`, or `Maya`) plus Utang for the remaining balance.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 8 with transactional `v1–v7 -> v8` migration: added `operations.reverses_id` (unique FK to `operations`), `'repayment'` and `'repayment_reversal'` operation/debt kinds, `payments.id` FK to `operations(id)` for both sales and collections, `dailyCashRepayments` (net of cash reversals), and payment/reversal details in `customerActivity`.
- Implemented `recordRepayment`, `reverseRepayment` (rejecting duplicate or non-repayment reversals), partial-utang checkout persistence (`applied + utang == total`), and net cash repayment movement in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart).
- Updated [customers_page.dart](lib/features/customers/presentation/customers_page.dart) with **Record Payment** (Cash/GCash/Maya, live applied/change preview) and one-time **Reverse** flow (required predefined reason, optional notes, `Reversed` badge), and updated [payment.dart](lib/features/checkout/presentation/payment.dart) and [receipt.dart](lib/features/checkout/presentation/receipt.dart) for partial Cash/GCash/Maya + Utang checkout.
- Formatted all 40 Dart files, ran `flutter analyze` with no issues, and passed all 72 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering the ₱200 + ₱150/₱50 + ₱180 sequence, ₱300 Maya + ₱50 utang on ₱350 sale, ₱200 cash against ₱180 owed with ₱20 change, and the ₱1,500 → ₱1,000 → reverse → ₱100 reversal sequence with duplicate-reversal rejection), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native camera barcode plugin, and accessibility checks. Digital overpayment refunds (`POS-033`) and returns settling against utang (`POS-022`) await their respective milestones.

## 2026-12-15 | POS-011 Customer accounts

- Added pure Dart customer profile, credit-limit evaluation (below, exact, and above limit), notebook opening balance, and balance-correction validation in [customer.dart](lib/features/customers/domain/customer.dart), and extended [sale.dart](lib/features/checkout/domain/sale.dart), [checkout.dart](lib/features/checkout/application/checkout.dart), and [sale_store.dart](lib/features/checkout/application/sale_store.dart) with `PaymentMethod.utang`, customer binding, and `limitOverride` / `SaleConflict.creditLimitExceeded`.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 7 with transactional `v1–v6 -> v7` migration: added `customers`, `debt_entries` (`opening_balance`, `sale`, `balance_correction`), `sales.customer_id`, `operations.kind` support for `'debt_opening'` and `'debt_correction'`, `LEFT JOIN payments` in `latestReceipt`, and `customerRows`, `customerActivity`, and `totalOutstandingUtang` queries.
- Implemented `listCustomers`, `addCustomer`, `listCustomerActivity`, `recordOpeningBalance`, `recordDebtCorrection`, `checkCreditLimit`, and full-utang credit sales (omitting `payments` row so cash stays unchanged) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart), wiring real `outstandingUtang` into `dailySummary`.
- Built [customers_page.dart](lib/features/customers/presentation/customers_page.dart) (`CustomersPage`, nickname-only `AddCustomerPage`, and `CustomerDetailPage` with exactly three allowed entry types—Opening balance, Merchandise via checkout, and Balance adjustment—with no cash lending option, no due dates, and no overdue labels), wired the Dashboard `Utang` shortcut in [dashboard.dart](lib/features/dashboard/dashboard.dart), and added Utang checkout + credit-limit override prompt in [payment.dart](lib/features/checkout/presentation/payment.dart) and [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Formatted all 40 Dart files, ran `flutter analyze` with no issues, and passed all 63 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [customer_test.dart](test/features/customer_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering the ₱1,250 notebook + ₱100 tracked credit sale + ₱50 overstatement correction scenario and the ₱150 credit limit below/exact/above override scenario from `TASKS.md`), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native camera barcode plugin, and accessibility checks. Partial payment + utang split, repayments with cash change, and repayment reversals await POS-012.

## 2026-12-15 | POS-010 Stock adjustments

- Added pure Dart stock adjustment, categorized loss, count correction, and partial-shortage cost-splitting logic in [stock_adjustment.dart](lib/features/catalog/domain/stock_adjustment.dart), extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with `shortageOverride` (reset automatically on cart edits), and added `inventoryLosses` and `operatingProfit` to [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 6 with transactional `v1–v5 -> v6` migration: added `operations.reason_code`, `operations.notes`, `operations.kind = 'stock_adjustment'`, `stock_moves.shortage_override`, `stock_moves.adjustment_kind` (`expired`, `damaged`, `missing`, `count_correction`), `dailyInventoryLosses`, and `stockAdjustmentHistory`.
- Implemented `checkShortages`, `recordStockAdjustment`, `listStockAdjustments`, and partial-shortage `cost_parts` splitting (`'known'` covered units + `'shortage'` excess units with `NULL` cost) in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart), ensuring untracked goods never warn and later restocks never erase historical missing-cost warnings.
- Built [stock_adjustment_page.dart](lib/features/catalog/presentation/stock_adjustment_page.dart) (required reason, loss/count modes, optional notes, and persisted history) wired into [products_page.dart](lib/features/catalog/presentation/products_page.dart) for tracked items only, added the 3-way insufficient-stock prompt (`Cancel`, `Update Stock`, `Sell Anyway` + explicit negative-stock confirmation) in [payment.dart](lib/features/checkout/presentation/payment.dart), and surfaced inventory loss impact on [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Formatted all 37 Dart files, ran `flutter analyze` with no issues, and passed all 55 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [stock_adjustment_test.dart](test/features/stock_adjustment_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (including the 2-on-hand / sell-5 partial shortage + ₱12 restock scenario and the ₱155 expired/damaged/missing loss scenario from `TASKS.md`), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials in airplane mode, native camera barcode plugin, and accessibility checks. Personal consumption at cost awaits POS-015.

## 2026-12-15 | POS-009 Tingi & purchasing

- Added pure Dart inventory valuation, whole-centavo cost allocation, moving average, supplier cost-increase detection, and pack/purchase validation in [inventory_cost.dart](lib/features/catalog/domain/inventory_cost.dart).
- Extended [product.dart](lib/features/catalog/domain/product.dart), [product_search.dart](lib/features/catalog/domain/product_search.dart), [sale.dart](lib/features/checkout/domain/sale.dart), and [checkout.dart](lib/features/checkout/application/checkout.dart) with `ProductUnit`, `UnitSaleLine`, multi-unit barcode lookup, and distinct pack/piece selling prices sharing base-piece stock.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 5 with transactional `v1–v4 -> v5` migration: added `purchases`, `purchase_lines`, `price_changes`, `stock_moves.purchase_line_id`, and `operations.kind` support for `'purchase'` and `'price_change'`.
- Implemented `addProductUnit`, `updateUnitPrice`, `previewPurchase`, `recordPurchase`, and exact integer-quotient `(V × k) ~/ Q` sale cost allocation in [store_workspace.dart](lib/features/catalog/application/store_workspace.dart) and [local_sales.dart](lib/infrastructure/database/local_sales.dart), with cash-only drawer impact (`cashMovement = cashApplied - cashPurchases`) and immutable historical sale prices.
- Built [receive_stock_page.dart](lib/features/catalog/presentation/receive_stock_page.dart) (multi-product purchase receipt, optional supplier, Cash/GCash/Maya method, unit vs. line-total cost entry, and supplier cost-increase review dialog with keep-or-update selling price), `ProductUnitsPage` in [products_page.dart](lib/features/catalog/presentation/products_page.dart), and pack-unit selection/display in [selection.dart](lib/features/checkout/presentation/selection.dart), [payment.dart](lib/features/checkout/presentation/payment.dart), and [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Formatted all 34 Dart files, ran `flutter analyze` with no issues, and passed all 49 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [inventory_cost_test.dart](test/features/inventory_cost_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (covering shared stock, moving average, multi-product cash/GCash/Maya receipts, supplier cost-increase warnings with price audit, and 10,000-centavo / 12-unit conservation across SQLite restart), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trial of POS-003–POS-009 in airplane mode, native camera barcode plugin, and accessibility checks. Shortage overrides and categorized losses await POS-010.

## 2026-12-15 | POS-008 Wallet entries (GCash & Maya)

- Extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with single-select `PaymentMethod` (`cash`, `gcash`, `maya`), optional `reference`, and explicit `walletVerified` confirmation (invalidated automatically when cart or method changes; one immediate method per sale).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 4 with transactional `v1/v2/v3 -> v4` migration: `payments` now supports `cash`, `gcash`, and `maya` with nullable non-blank `reference`, `verified_by_owner = 1`, and `change_given = 0` for digital receipts, and `dailySalesSummary` tracks `cash_applied`, `gcash_total`, and `maya_total` separately.
- Updated [local_sales.dart](lib/infrastructure/database/local_sales.dart), [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart), [payment.dart](lib/features/checkout/presentation/payment.dart), [receipt.dart](lib/features/checkout/presentation/receipt.dart), and [dashboard.dart](lib/features/dashboard/dashboard.dart): GCash/Maya prompt the owner to verify transfer before confirming, support optional reference numbers, display separate digital totals with no wallet balances and zero drawer cash movement, and preserve the compact 320 × 568 cash layout without scrolling.
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 41 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart) (including the ₱150 GCash without ref + ₱60 Maya with ref scenario from `TASKS.md`).
- Partial wallet + utang split remains wired to arrive with customer accounts in POS-011/POS-012. Physical device test feedback from `itel_S688LN` remains pending.

## 2026-12-15 | POS-007 Checkout & Android toolchain setup

- Set up Eclipse Temurin JDK 17 (`C:\Users\admin\jdk-17`), Android SDK (`platform-tools`, `platforms;android-36`, `build-tools;36.0.0`, `ndk;28.2.13676358`), built `build\app\outputs\flutter-apk\app-release.apk` (53.5 MB), and installed/launched on physical `itel_S688LN` (`1557525595001075`).
- Enhanced [payment.dart](lib/features/checkout/presentation/payment.dart) with single-line item-count header and per-line subtotals (`unit price · line subtotal`) for both registered items and Quick Sale lines, keeping 320 × 568 Filipino layout clean.
- Added removable Quick Sale item chips above the cart footer in [selection.dart](lib/features/checkout/presentation/selection.dart) and an itemized line summary on [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Added dedicated POS-007 acceptance coverage in [widget_test.dart](test/widget_test.dart) verifying disabled empty state, mixed registered + Quick Sale quantity edits, removing down to the last item, absence of denomination buttons, exact & excess cash, receipt line summary, and both completion exits (`New Sale` and `Back to Dashboard`).
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 38 tests with zero warnings.
- Still pending: owner's physical phone test feedback from `itel_S688LN` (airplane mode, force-close restart, one-handed usability).

## 2026-12-15 | POS-006 Quick Sale

- Added pure Dart Quick Sale domain model and validation in [quick_sale.dart](lib/features/checkout/domain/quick_sale.dart) requiring a selling price above ₱0.00 while keeping name and unit cost optional (never inventing `0` for missing cost).
- Extended [sale.dart](lib/features/checkout/domain/sale.dart) and [checkout.dart](lib/features/checkout/application/checkout.dart) with `quickItems`, `adjustQuick`, `addQuick`, and `removeQuick`.
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 3 with transactional `v1/v2 -> v3` migration so `sale_lines` permits nullable `(unit_id, product_id)` for Quick Sale while preserving foreign keys for registered items.
- Updated [local_sales.dart](lib/infrastructure/database/local_sales.dart) to persist Quick Sale lines with `NULL` unit/product IDs, `'known'` vs `'unknown'` (`NULL`) cost parts, no stock movement, and digest replay protection.
- Added [quick_sale_dialog.dart](lib/features/checkout/presentation/quick_sale_dialog.dart) and wired Quick Sale into [selection.dart](lib/features/checkout/presentation/selection.dart) and [payment.dart](lib/features/checkout/presentation/payment.dart).
- Formatted all 31 Dart files, ran `flutter analyze` with no issues, and passed all 36 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (including the ₱250 known-cost + ₱200 unknown-cost Quick Sale scenario from `TASKS.md`), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device trials, native camera barcode plugin, airplane mode, and accessibility checks.

## 2026-12-15 | POS-005 find products & repo organization

- Organized the repository: moved 13 planning/spec Markdown documents into `docs/` with 130 verified local links (0 broken), removed `build/`, and initialized Git on `main`.
- Added pure Dart catalog filtering and barcode matching in [product_search.dart](lib/features/catalog/domain/product_search.dart) (`extractCategories`, `filterProducts`, `findByBarcode`).
- Added an offline `BarcodeScanner` interface and default `OfflineBarcodeScanner` dialog in [barcode_scanner.dart](lib/features/catalog/application/barcode_scanner.dart), wired through [main.dart](lib/main.dart) and [dashboard.dart](lib/features/dashboard/dashboard.dart).
- Updated [selection.dart](lib/features/checkout/presentation/selection.dart) with name/barcode search, Favorites / All / Category filter chips (opening on Favorites when any favorite exists), offline barcode scan (+1 piece on match), and graceful camera-denied fallback that leaves name search and the grid usable.
- Formatted all 29 Dart files, ran `flutter analyze` with no issues, and passed all 33 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart), and [widget_test.dart](test/widget_test.dart).
- Still unverified: native Android/iOS camera barcode scanning plugin integration, physical device restart, Back gestures, airplane mode, and accessibility trials.

## 2026-12-15 | POS-002 hardening, POS-003 bilingual dashboard & POS-004 product setup

- Removed unused local IDE metadata (`.idea/` and `sari_pos.iml`).
- Applied POS-002 hardening: fixed negative centavo formatting and added `signedPesos` in [money.dart](lib/core/money.dart), guarded sequence generation with `COALESCE(MAX(seq), 0) + 1` in [local_sales.dart](lib/infrastructure/database/local_sales.dart), and read persisted `SavedReceipt` figures in [receipt.dart](lib/features/checkout/presentation/receipt.dart).
- Upgraded [schema.drift](lib/infrastructure/database/schema.drift) and [database.dart](lib/infrastructure/database/database.dart) to version 2 with transactional `v1 -> v2` migration: added `category`, `favorite`, `image_key`, `low_stock_threshold` to `products`, unique non-blank `barcode` to `units`, and separate `dailySalesSummary` / `dailyCostSummary` queries.
- Implemented POS-003 in [dashboard.dart](lib/features/dashboard/dashboard.dart) and [daily_summary.dart](lib/features/dashboard/domain/daily_summary.dart): bilingual English/Filipino daily sales, transaction count, known profit with missing-cost notice, expenses, signed cash movement (`No opening cash` notice), utang, low-stock alert banner, and shortcuts (`New Sale`, `Products`, `Utang`, `Expenses`) while keeping `Last saved sale #N` visible at the top.
- Implemented POS-004 in [product.dart](lib/features/catalog/domain/product.dart), [store_workspace.dart](lib/features/catalog/application/store_workspace.dart), [products_page.dart](lib/features/catalog/presentation/products_page.dart), and [selection.dart](lib/features/checkout/presentation/selection.dart): save products with name and selling price only (no cost required), optional category/barcode/icon/favorite, required opening stock when tracking is enabled, low-stock threshold alerts (`available < low_stock_threshold`, never for untracked items), duplicate name/barcode rejection, and live checkout catalog loading.
- Formatted all 27 Dart files, ran `flutter analyze` with no issues, and passed all 30 tests across [money_test.dart](test/core/money_test.dart), [product_test.dart](test/features/product_test.dart), [checkout_test.dart](test/features/checkout_test.dart), [local_sales_test.dart](test/database/local_sales_test.dart) (including v1 → v2 migration and POS-004 SQLite persistence), and [widget_test.dart](test/widget_test.dart).
- Still unverified: physical Android/iOS device restart, Back gestures, airplane mode, and accessibility trials. Utang and Expenses shortcuts remain placeholders pending POS-011/POS-013.

## 2026-12-15 | POS-002 confirmation and Back navigation

- Reproduced the race with system Back and the toolbar Back button immediately after Confirm cash, before pumping a frame. Both tests left the saving screen before the fix.
- The payment route now checks the checkout lock when a pop is requested. This covers system Back, toolbar Back and direct navigator pops, including the gap before the next frame. A pending or uncertain save stays protected. A rejected sale restores editing and Back.
- The checkout state drives receipt display. The payment form can unmount during saving. If the payment route is removed externally, the selection screen displays the pending operation and then the saved receipt.
- Formatted the five touched Dart files. Flutter analysis found no issues and all 25 tests passed, including five new widget regressions in [widget_test.dart](test/widget_test.dart). Physical Android and iOS Back gestures remain unverified.

## 2026-12-15 | POS-002 local sale integrity

- Added the [version 1 Drift schema](lib/infrastructure/database/schema.drift), generated bindings and transactional initialization. Android and iOS use an app-local SQLite file. The browser preview retains the POS-001 in-memory behavior.
- A unique operation ID covers the receipt, cash payment, item and price snapshots, unknown costs and stock issues. Checkout waits for commit. Retrying an uncertain result reuses the same ID. Home shows the most recent saved sale for restart review.
- Technical fixture choices include 100 pieces of each fictional product, no known supplier costs and a Manila business date. Shortages block this demo until quantities are reduced. Full shortage overrides and restocking remain inventory work. No cloud or real data.
- Flutter 3.50.3 on Windows 10. Formatted 21 Dart files, ran Flutter analysis with no issues and passed all 20 tests, including 12 temporary file-backed SQLite tests. Release web build succeeded with local renderer assets.
- Verified ₱45 total, ₱100 received, ₱55 change and 98 Coffee and 99 Soap remaining after replay. Tested six injected write failures, reopen, concurrent retries, changed prices and stock, lost acknowledgement, initial migration interruption and future schema rejection. The UI test verified no success before confirmation and safe retry.
- Still unverified on a phone are native installation, forced termination during commit, physical disk exhaustion, airplane mode and one-handed accessibility. Closing and reopening a database in tests does not reproduce a device power loss. No physical Android or iOS trial was run.

## 2026-12-15 | POS-001 accepted

The owner explicitly approved POS-001. POS-002 can proceed. No physical device results were supplied with approval.

## 2026-12-15 | POS-001 offline cash prototype

- Initialized Flutter Android, iOS and web targets in place. Used the proposed minimal Tindahan home screen, English and Filipino switching, a two-product grid, a separate cash review route and a receipt. Added a discard prompt for nonempty carts. No login, real payments, stock changes, cloud services or storage.
- Implemented integer centavo parsing, whole-piece edits, keypad validation, Exact Amount and single confirmation in memory. The cart clears on a fresh launch. Durable duplicate protection awaits POS-002.
- Installed the checksum-verified stable Flutter 3.50.3 SDK with Dart 3.14.3 under the user profile and added Flutter and the existing Codex Git command directory to the user PATH. Windows 10 Pro, Chrome and Edge detected. No Android SDK, Java or adb on PATH, no mobile target detected. Visual Studio is missing for optional Windows desktop builds. iOS requires macOS and Xcode.
- Formatted 14 Dart files. Flutter analysis found no issues and all 7 tests passed. The 320 × 568 widget trial covered ₱45 → ₱32 → ₱45, ₱5 short, exact payment, ₱55 and ₱0.50 change, rapid confirmation and both exits. Tests also covered invalid input, language switching, larger text, discard and a fresh widget tree. Fixed an off-screen Delete key during validation.
- Built the release web preview with local rendering assets and visually verified the home screen in the in-app browser. See [run instructions](README.md). Browser and widget checks do not establish airplane-mode operation on a physical phone.
- Outstanding checks include installation, cold restart, safe areas, one-handed reach, screen readers and actual trial times. At enlarged text sizes the payment screen can scroll. Record device, OS, language and friction with the [cashier script](TASKS.md). No owner feedback or acceptance recorded.

## 2026-12-15 | Tindahan design approved

- The owner approved [Tindahan](docs/UX_DIRECTIONS.md) after reviewing three dashboard and checkout directions. Recorded the selection in [Owner review](docs/OWNER_REVIEW.md).
- Browser mockup checks covered 320 and 368 pixel widths, a ₱5 shortage and ₱0.50 and ₱55 change. Physical phone and accessibility trials remain pending.
- Design documentation only. Implementation awaits separate authorization. No Flutter checks were run.

## 2026-12-15 | Architecture proposal

- Added [architecture and Flutter layout](docs/ARCHITECTURE.md), [schema and ER diagram](docs/DATABASE.md), [offline operation, recovery and security](docs/OFFLINE_AND_SECURITY.md) and [testing strategy](docs/TESTING.md). Linked them from [README](README.md).
- Reviewed the approved baseline and all project documents. Technical recommendations remain proposals. The demo entry screen, inventory and correction edge cases, recovery policies and commercial decisions remain open at their respective milestones.
- Verified 95 local links across 16 Markdown files and test-plan references to all 35 backlog IDs. Checked 29 diagram relationships and 21 entity names against the design text. Mermaid rendering was not tested.
- Documentation only. No application, database or cloud changes. Flutter analysis, automated tests and device checks were not run.

## 2026-12-15 | Planning baseline approved

- The owner selected Option A. Recorded approval in [DECISIONS.md](docs/DECISIONS.md), [PRD.md](docs/PRD.md) and [OWNER_REVIEW.md](docs/OWNER_REVIEW.md).
- Open issues remain assigned to their milestones. Coding has not been authorized. No implementation milestone has been accepted.
- Documentation only. No Flutter checks run.

## 2026-12-15 | Product discovery, round 15

- Recorded 71 A, 72 B, 73 B, 74 B and 75 B in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, risks and roadmap. Added POS-033 through POS-035 and proposed checks for digital refunds, historical costs and correction reasons.
- Prepared [OWNER_REVIEW.md](docs/OWNER_REVIEW.md) with remaining decisions by milestone. Planning approval and demo acceptance are separate and pending.
- Verified that the backlog and acceptance criteria each contain POS-001 through POS-035 exactly once. All 59 local Markdown links checked resolved. Verified sample arithmetic for refund owed, net cash movement and selected historical costs.
- Documentation only. No application code changed. Flutter analysis, app tests and manual device checks have not run.

## 2026-12-15 | Product discovery, round 14

- Recorded 66 D, 67 C, 68 B, 69 B and 70 D in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, rules, roadmap and report and recovery checks. Added POS-032 for product and customer archives in phase 3.
- Backup history after a trial without subscription and account closure remain open. Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 13

- Recorded 61 B, 62 B, 63 B, 64 C and 65 B in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, rules, backlog and acceptance examples for POS-009, POS-010 and POS-016.
- Checked example arithmetic for purchases, weighted cost, pack rounding, partial shortages and losses. Historical cost correction details and unexplained stock discrepancies remain open.
- Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 12

- Recorded 56 A, 57 C, 58 A, 59 C and 60 A in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, backlog, tasks and checks for POS-011, POS-012 and POS-022.
- Cash lending timing, digital overpayments and mandatory reversal reasons remain open. Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 11

- Recorded 51 A, 52 D, 53 C, 54 B and 55 D in [DECISIONS.md](docs/DECISIONS.md). Updated the PRD, business rules, roadmap, risks and checks for POS-028 and POS-029.
- The Android pilot is internal. The 60-day trial starts at setup completion. Offline expiry allows seven days of grace. The free reporting window and pricing remain open.
- Documentation only. No application code changed or Flutter checks run.

## 2026-12-15 | Product discovery, revised round 10

- Recorded 46 C, 47 C, 48 D, 49 E and 50 A in [DECISIONS.md](docs/DECISIONS.md). Internal validation is authorized. Pilot participation remains open.
- Updated [ROADMAP.md](docs/ROADMAP.md). Drafted [PRD.md](docs/PRD.md), [BUSINESS_RULES.md](docs/BUSINESS_RULES.md), [BACKLOG.md](docs/BACKLOG.md), [ACCEPTANCE_CRITERIA.md](docs/ACCEPTANCE_CRITERIA.md) and [RISKS.md](docs/RISKS.md).
- Documentation only. No implementation, external testing or Flutter checks. Pricing and trial terms remain undecided.

## 2026-12-15 | Product discovery, round 9

- Recorded answers 41–45 in [DECISIONS.md](docs/DECISIONS.md). Updated [ROADMAP.md](docs/ROADMAP.md) and added proposed offline correction and access checks to [TASKS.md](TASKS.md).
- PIN details and the treatment of returns after utang repayments remain open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 8B

- Answers 36.1 A, 37.1 B and 38.1 B resolve the earlier recovery conflict in [DECISIONS.md](docs/DECISIONS.md). Manual backup means owner-initiated cloud backup.
- Added [ROADMAP.md](docs/ROADMAP.md) and proposed recovery checks in [TASKS.md](TASKS.md). The local MVP is internal. Cloud recovery and premium automatic uploads precede public release.
- Backup limits, retention and premium expiry behavior remain open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 8

- Recorded answers 36–40 in [DECISIONS.md](docs/DECISIONS.md). Free manual restore and cloud-only recovery conflict. No recovery policy was selected on the owner's behalf.
- Checked the proposed POS-001 scope in TASKS.md. The offline demo remains separate from production registration and cloud services.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 7

- Recorded answers 31–35 in [DECISIONS.md](docs/DECISIONS.md). Added reporting examples to [TASKS.md](TASKS.md) for later milestones.
- Checked sample arithmetic for credit sales, missing costs and drawer cash. Documentation only. No code changed or Flutter checks run.
- Cash display without an opening count, historical inventory reports and export timing remain open.

## 2026-12-15 | Product discovery, round 6

- Recorded answers 26–30 in [DECISIONS.md](docs/DECISIONS.md) and added offline payment and expense examples to [TASKS.md](TASKS.md).
- The MVP tracks drawer cash and summarizes digital transactions. Cash-in and cash-out services are deferred.
- Reporting when opening cash or product costs are missing remains open. Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 5

- Recorded answers 21–25 in [DECISIONS.md](docs/DECISIONS.md). Repayments reduce one running customer balance. No due dates or overdue indicators.
- Added offline utang examples to [TASKS.md](TASKS.md). Checked the balance and credit-limit arithmetic. No code changed or Flutter checks run.
- Opening balances, standalone debt entries, overpayments and corrections remain open. POS-001 remains cash only.

## 2026-12-15 | Product discovery, round 4

- Recorded answers 16–20 in [DECISIONS.md](docs/DECISIONS.md). Tingi uses whole pieces and packs with shared stock.
- Updated [TASKS.md](TASKS.md) with inventory acceptance examples. Checked the examples by hand. No code changed or Flutter checks run.
- Costing for unknown costs, rounding and negative stock remains open. POS-001 remains a cash demo without stock changes.

## 2026-12-15 | Product discovery, round 3

- Recorded answers 11–15 in [DECISIONS.md](docs/DECISIONS.md) and updated the proposed cashier script in [TASKS.md](TASKS.md).
- Barcode scanning is required at launch. The minimal demo dashboard and timing of product selection features remain proposals.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 2

- Recorded answers 6–10 in [DECISIONS.md](docs/DECISIONS.md). The product opens on the dashboard. Opening cash and daily reconciliation are optional.
- The owner selected separate personal withdrawals, capital contributions and personal consumption at cost.
- Reviewed the decisions against TASKS.md. The checkout demo scope remains proposed. Pricing and MVP scope remain open.
- Documentation only. No code changed or Flutter checks run.

## 2026-12-15 | Product discovery, round 1

- Recorded the owner's five answers in [DECISIONS.md](docs/DECISIONS.md). Daily sales and expense tracking ranked first, followed by utang and profit visibility.
- Updated STATUS.md. No changes to the proposed milestones in TASKS.md.
- Daily routines, MVP boundaries, pricing and feature tiers remain open.
- Documentation only. Flutter analysis and tests were skipped because no code changed.

## Session log template

- Task and date
- Decisions and files changed
- Checks run and actual results
- Checks skipped and why
- Owner feedback
- Next action

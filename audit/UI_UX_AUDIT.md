# Sari POS — UI/UX, Accessibility & Localization Audit

**Application:** Sari POS (`ph.saripos.app`, v1.0.0+1)  
**Audit Date:** 2026-12-18  
**Verification Basis:** Static review of all presentation files (`lib/app/design.dart`, `lib/features/*/presentation/*`, `lib/features/dashboard/dashboard.dart`, `lib/l10n/language.dart`), Android XML resources, and existing widget/UI audit tests (`test/widget_test.dart`, `test/ui_audit_test.dart`). Live visual screenshot capture on physical device was not performed in this read-only audit pass (see `UNVERIFIED_ITEMS.md`).

---

## 1. Visual Design, Theme & Contrast Assessment

### Strengths
- Cohesive emerald-and-slate sari-sari storefront aesthetic with bundled offline **Plus Jakarta Sans** (headings/amounts) and **Inter** (body/labels) fonts (`pubspec.yaml:72-90`, `design.dart`).
- Tabular figures (`FontFeature.tabularFigures()`) applied on peso amounts and counters.
- Consistent `SariEmptyState` and `SariLoadingView` components (`design.dart:1021-1112`).
- Smooth 130ms fade tab transitions, haptic feedback on checkout selection, and receipt checkmark polish.

### Defects Found
1. **Android 15 Edge-to-Edge Status Bar Icon Mismatch (`AUD-012`, P1):**
   - Zero calls to `SystemChrome.setSystemUIOverlayStyle` or `AnnotatedRegion<SystemUiOverlayStyle>` exist in `lib/`.
   - Because `DemoPage` (`design.dart:655-761`) uses a custom header instead of `Scaffold.appBar`, status bar icons do not update when the user toggles in-app Light/Dark mode opposite to the Android OS theme.
2. **Dark-Mode WCAG AA Contrast Failures (`AUD-012`, P1):**
   - `inventory_page.dart:349-353`: Hardcoded `Colors.white` text on dark-mode `c.primary` (`#10b981` → **2.54:1**) and `c.danger` (`#f87171` → **2.75:1**), bypassing `c.onPrimary` (`#022c22`).
   - `dashboard.dart:520,530`: Hardcoded `Colors.white` text on dark-mode `c.danger` (`#f87171` → **2.75:1**).
   - `native_barcode_scanner.dart:62`: Hardcoded light-mode `teal` (`#059669`) ignores dark theme tokens.
   - `user_profile_page.dart:299-301`: Delete confirmation `FilledButton` omits `foregroundColor` and `dialogConfirmButtonStyle` (renders 52px tall instead of compact dialog style).
3. **Light-Mode Primary Button Contrast (`AUD-025`, P2):**
   - `design.dart:108,110,319-326`: `#ffffff` on `#059669` is **3.77:1** (fails WCAG AA 4.5:1 for normal text <18.66px bold). Using `emeraldStrong` (`#047857`, **5.48:1**) resolves this cleanly.
   - Light-mode `textMuted` (`#64748b`) on `elevatedSurface` (`#f1f5f9`) is **4.30:1** (marginally under 4.5:1).
4. **Legacy Icon & Blank Launch Screen (`AUD-014`, P1):**
   - No `mipmap-anydpi-v26/ic_launcher.xml` adaptive icon; no `values-v31/styles.xml` Android 12+ SplashScreen theme; `launch_background.xml` is still the unmodified blank Flutter template.

---

## 2. Layout, Small Screens, Keyboard & Font Scaling

### Strengths
- `AndroidManifest.xml:18` sets `android:windowSoftInputMode="adjustResize"`.
- Core checkout, catalog, login, and dashboard flows have automated widget tests at `320×568`, `320×640`, and `360×700` (`test/widget_test.dart`), plus 1 Filipino 1.6x font-scale checkout test (`widget_test.dart:1545`).
- `DemoPage` header uses `NavigationToolbar(centerMiddle: true, middleSpacing: 8)` (`design.dart`), preventing narrow-screen title/sync-icon overlap.

### Defects Found
1. **Unscrollable Input Dialogs (`AUD-024`, P2):**
   - `user_profile_page.dart:268-291` (Delete Account dialog with `TextField(autofocus: true)`)
   - `categories_page.dart:255` (Add/Rename Category dialog with `TextField` + color swatches)
   - `products_page.dart:742-771` (`_editPrice` dialog with `TextField` + error message)
   - All three use raw `Column` without `SingleChildScrollView`, risking `RenderFlex` overflow when the soft keyboard opens on 320–360dp phones or at increased font sizes.
2. **Fixed Heights Clipping/Overflowing at 1.8x–2.0x Font Scale (`AUD-024`, P2):**
   - `_GlobalBottomBar` (`design.dart:794`): `BottomAppBar(height: 64)` with icon (23px) + padding + 11px label overflows at 1.8x–2.0x Android font scale.
   - `DemoPage` header (`design.dart:680-681`): fixed `SizedBox(height: 48)` clips 20px title at 2.0x scale.
   - `MediaQuery.textScalerOf` is only handled in `payment.dart:987,1033` and `selection.dart:356`.
3. **Missing `SafeArea` in Camera Scanner (`AUD-030`, P3):**
   - `_CameraBarcodePage` (`native_barcode_scanner.dart:59-146`) omits `SafeArea` around its fallback/overlay controls.
4. **Tablet / Foldable / Landscape Layouts (`AUD-035`, P4):**
   - `DemoPage` (`design.dart:664-665`) caps width at `480px` centered — prevents ugly stretching, but provides no adaptive tablet/foldable or landscape layout, and zero landscape tests exist.

---

## 3. Navigation, Back Button & Unsaved Data Loss

- **Checkout protected (`PASS`):** `Selection` (`selection.dart:165`), `Payment` (`payment.dart:414,451`), and `Receipt` (`receipt.dart:33`) use `PopScope` with discard confirmation.
- **All other data-entry forms unprotected (`AUD-013`, P1):** Accidental back gesture silently discards unsaved drafts on `ReceiveStockPage` (multi-line supplier receipt!), `AddProductPage`, `EditProductPage`, `StockAdjustmentPage`, `AddCustomerPage`, `CashDrawerPage`, `ExpensesPage`, and `ProductPhotoCropPage`.
- **Stuck Loading States (`AUD-013`, P1):** 7 screens (`AuthGate`, `Dashboard`, `SettingsPage`, `CloudBackupPage`, `SubscriptionPlanPage`, `UserProfilePage`, `OwnerLockPage`) run unguarded async `_load*()` calls in `initState`; any thrown error leaves them stuck on `SariLoadingView` / `CircularProgressIndicator` with no error message or Retry button.

---

## 4. Accessibility Audit (Phase 13)

| Check | Status | Details |
|---|---|---|
| **TalkBack / `Semantics`** | **FAIL (`AUD-025`)** | `Semantics` is only used in `payment.dart` and `selection.dart`. Zero `Semantics` on interactive `AnalyticsPage` bar charts (`analytics_charts.dart:324`), category color swatches (`categories_page.dart:129-145`), Dashboard KPI cards, or status pills. |
| **`IconButton` Tooltips** | **PARTIAL (`AUD-025`)** | 23/25 `IconButton`s have tooltips; 2 return-quantity buttons in `history_page.dart:310-322` are missing `tooltip`. |
| **Touch Targets ≥48dp** | **FAIL (`AUD-025`)** | `_ColorSwatch` is **28×28dp** (`categories_page.dart:129-134`); Inventory filter chips are **36dp** tall (`inventory_page.dart:366-370`); `dialogConfirmButtonStyle` is **42dp** (`design.dart:321`); payment button is **44dp** (`payment.dart:780`); multiple `VisualDensity.compact` buttons shrink below 48dp; 30-day chart bars shrink well below 48dp wide. |
| **Color Contrast (WCAG AA)** | **FAIL (`AUD-012`, `AUD-025`)** | Dark-mode `Colors.white` on `primary`/`danger` (`2.54:1` / `2.75:1`); Light-mode `FilledButton` (`3.77:1`). |
| **Dynamic Font Scaling** | **PARTIAL (`AUD-024`)** | Checkout verified at 1.6x; BottomAppBar (64px) and DemoPage header (48px) risk overflow at 1.8x–2.0x. |
| **Automated Accessibility Tests** | **FAIL (`AUD-015`)** | Zero calls to `ensureSemantics()`, `androidTapTargetGuideline`, `labeledTapTargetGuideline`, or `textContrastGuideline` in `test/`. |

---

## 5. Localization & Formatting Audit (Phase 13)

- **Bilingual Architecture:** Custom `Language` `InheritedWidget` (`lib/l10n/language.dart`) supporting English (`en`) and Filipino (`fil`).
- **Critical Localization Gaps (`AUD-025`, P2):**
  - `history_page.dart:212`, `:344`, `:638` render raw enum codes (`r.code.replaceAll('_', ' ')`) directly in the UI, completely bypassing Filipino translations.
- **Minor Hardcoded / Untranslated Strings (`AUD-029`, P3):**
  - `cash_drawer_page.dart:446`: hardcoded `'pcs'` instead of `t('pcs', 'piraso')`.
  - `categories_page.dart:516` (`t('Add', 'Add')`), `stock_adjustment_page.dart:52` (`t('Expired', 'Expired')`), `product_photo_crop_page.dart:315` (`t('Reset', 'Reset')`), `subscription_plan_page.dart:594-596`, `settings_page.dart:456,513,524,539,544`.
- **Material Localizations (`AUD-029`, P3):** `MaterialApp` (`main.dart:95`) does not wire `flutter_localizations` / `localizationsDelegates`, so `showDateRangePicker` and system text-selection menus remain English-only.
- **Currency & Date Formatting (`AUD-029`, P3):** `pesos()` (`lib/core/money.dart:13-25`) omits thousands separators (`₱125000.00` instead of `₱125,000.00`), reducing glanceability for larger totals. Dates use hand-rolled `YYYY-MM-DD` / `YYYY-MM-DD HH:mm` (PHT +8h).
- **RTL Support:** Not applicable for target Philippine (EN/FIL) market; LTR only.

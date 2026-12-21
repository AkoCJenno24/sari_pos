# Sari POS owner portal

Run from this directory with Node 24 and npm. Keep the repository's sibling `assets/fonts` directory available for the Inter fonts.

```sh
npm ci
npm run dev
```

Open the local URL printed by Vite. Sign in with an existing fictional owner account. The portal uses the same Supabase project as mobile by default. Only public browser configuration belongs in `.env`. Override `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` in `.env.local` to target a separate test project. Restart Vite after changes.

The signed-in view reads the earliest registered store for the authenticated owner under the existing row-level policies. Complete setup in the mobile app, then refresh. Browser sessions persist across reloads. Sign out on shared machines. Sign-out uses local scope.

## Dashboard

After store setup, the header shows the signed-in owner's store name. All dashboard figures and receipts are fictional and labeled **Sample data**. The portal does not read phone backups. The reporting period defaults to seven Manila calendar days including today. Select Today for four-hour intervals or Last 30 days to see a missing-cost example. Stock and outstanding utang show current balances across all periods.

Use the top-left button to collapse navigation or open the phone drawer. Dashboard, Products, Inventory, Customers, Expenses, Sales, Reports, Analytics and Settings are available. Open the owner menu at the top right for Settings or to sign out.

## Products

Open `/products` after signing in. The catalog starts with 24 active products and two archived products. Switch between cards and a table, filter by category, search by name or barcode, and sort by name, price or quantity. Select a product for details or use its menu to edit, archive, restore or delete it.

Changes and uploaded images stay in the current browser tab until reload or sign-out. No product data is sent to the phone or Supabase. The dashboard uses the same catalog for stock alerts. For example, add a tracked product with two pieces and a threshold of five, then open Dashboard to see the alert. Editing the catalog leaves sample sales unchanged.

Tracked stock must be zero before archiving. Products with history can’t be deleted. Existing costs and quantities are read-only on Products. A future deployment must serve the portal entry page for direct visits to `/products` and `/inventory`.

## Inventory

Open `/inventory` to review stock. Select a summary card to filter products, or use the row menu to start tracking an untracked item. Try receiving two boxes of 24 instant coffees at ₱240 per box. Review the higher supplier cost and choose whether to update the selling price. Confirm to add 48 pieces to the two already in stock. Check the purchase under Movement history, then compare the new quantity on Products.

All inventory operations are fictional and reset on refresh or sign-out. Cash purchases reduce simulated cash movement. Sample expenses are treated as cash. GCash and Maya purchases leave the drawer unchanged. Purchases do not count as operating expenses. Known losses reduce operating profit. Count corrections change quantities without recording a loss, and extra pieces with no recorded cost make the valuation unknown until stock reaches zero.

## Customers

Open `/customers` and search for Lina Cruz. Record a fictional ₱25.01 cash payment against ₱275.00. Expect ₱249.99 remaining, a ₱25.01 increase in dashboard cash movement and unchanged sales and profit. Try a ₱250 Maya payment next. The balance clears and the history shows a ₱0.01 refund to mark settled.

Use fictional nicknames only. New accounts start at zero. Balances come from sample opening entries and collections. No payments or refunds are sent. Reload or sign out to reset the preview.

## Expenses

Open `/expenses` and choose Today. Record ₱30 for Transport in cash and ₱40 for Utilities via GCash. Dashboard expenses should rise by ₱70, operating profit should fall by ₱70 and cash movement should fall by ₱30. Sales stay unchanged.

Select a category in Spending by category to filter history. The summary cards and chart cover the whole selected period. Open a row and choose Correct expense. Select a reason and confirm to exclude the original from totals while retaining its history. Reopen the corrected entry and choose Add similar expense to record a replacement at the current Manila time. Refresh or sign out to reset all sample changes.

## Sales

Open `/sales` or choose **View sales** under Recent transactions. The initial period follows Dashboard. Search by receipt number or product, then filter by payment and status. The cards reflect every matching receipt across pages. Original sales less returns and voids equals net sales.

Choose Last 7 days. Open #3217 for a partial return, #3198 for two refunds totaling ₱39 and #3199 for a void with its reason. The example items use fixed sample prices and stay unchanged when you edit Products. These read-only receipts do not change inventory, customer balances or payments.

## Reports

Open `/reports` and compare Sales, Profit & loss, Expenses and Cash movement with Dashboard for the same Manila dates. Payments separates sales from later collections. Product sales uses the retained items on the fictional receipts. Utang and Inventory always show current balances.

Select Last 30 days and Profit & loss to see sales with missing costs. Open Export preview and switch between PDF and CSV. These are on-screen previews of the selected report only. No files are generated or shared. The free preview includes the previous calendar month through today. Earlier dates are excluded from the report and both previews.

## Analytics

Open `/analytics` to compare Today, Last 7 days or Last 30 days with the preceding period. The selection is shared with Dashboard. Switch Daily performance between sales and operating profit. Last 30 days includes sales with missing costs, so the profit comparison shows known amounts and a warning.

Peak selling hours ranks Manila hours by transaction count. Choose an hour to inspect its sales and revenue. Switch Best sellers between units and revenue, then expand the list to compare with Product sales in Reports. Payment shares cover net sales including utang and exclude later collections.

## Settings

Open `/settings` from the sidebar or owner menu. Enter a fictional store name and choose Apply preview to update the header. Under Appearance, switch between Light and Dark and try the Filipino receipt. The language setting only changes the example receipt. The registered store remains unchanged. Refresh or sign out to reset the preview.

Compare Free and Premium under Subscription. Under Backup, simulate a success followed by an interruption and verify the last successful timestamp remains visible. Try the PIN and biometric switches under Security. These simulations never change billing, create a backup or protect a device. Owner account shows the masked session email and registered store. Its sign-out button ends the actual browser session.

## Verify

For a design review, run `npm test -- accessibility.spec.ts` followed by `node review.mjs` in this directory. Open [the offline gallery](test-results/portal-review.html) to switch pages, viewport sizes and themes. Login uses the default light theme. The gallery also includes the compact drawer and an invalid payment example. Save a copy before the next Playwright run, which clears the output directory.

The automated review checks for horizontal overflow and runs axe on each captured state with WCAG 2.0 and 2.1 A and AA tags. Review keyboard order, readability and touch targets on real devices as well. A passing scan alone cannot establish accessibility conformance.

Run `npm run lint`, `npm run build` and `npm test`. The Chrome tests use a separate local server on port 5181 with mocked Auth and REST responses. Set `PLAYWRIGHT_CHANNEL=msedge` to use installed Edge instead. Screenshots are written under `test-results/`.

For live verification, sign in with a fictional owner already signed in on a test phone, compare store names, refresh the browser, sign out and verify that the phone can still access its account online.

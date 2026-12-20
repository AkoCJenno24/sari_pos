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

Use the top-left button to collapse navigation or open the phone drawer. Dashboard, Products and Inventory are available. Open the owner menu at the top right to sign out.

## Products

Open `/products` after signing in. The catalog starts with 24 active products and two archived products. Switch between cards and a table, filter by category, search by name or barcode, and sort by name, price or quantity. Select a product for details or use its menu to edit, archive, restore or delete it.

Changes and uploaded images stay in the current browser tab until reload or sign-out. No product data is sent to the phone or Supabase. The dashboard uses the same catalog for stock alerts. For example, add a tracked product with two pieces and a threshold of five, then open Dashboard to see the alert. Editing the catalog leaves sample sales unchanged.

Tracked stock must be zero before archiving. Products with history can’t be deleted. Existing costs and quantities are read-only on Products. A future deployment must serve the portal entry page for direct visits to `/products` and `/inventory`.

## Inventory

Open `/inventory` to review stock. Select a summary card to filter products, or use the row menu to start tracking an untracked item. Try receiving two boxes of 24 instant coffees at ₱240 per box. Review the higher supplier cost and choose whether to update the selling price. Confirm to add 48 pieces to the two already in stock. Check the purchase under Movement history, then compare the new quantity on Products.

All inventory operations are fictional and reset on refresh or sign-out. Cash purchases reduce simulated cash movement. Sample expenses are treated as cash. GCash and Maya purchases leave the drawer unchanged. Purchases do not count as operating expenses. Known losses reduce operating profit. Count corrections change quantities without recording a loss, and extra pieces with no recorded cost make the valuation unknown until stock reaches zero.

## Verify

Run `npm run lint`, `npm run build` and `npm test`. The Chrome tests use a separate local server on port 5181 with mocked Auth and REST responses. Set `PLAYWRIGHT_CHANNEL=msedge` to use installed Edge instead. Screenshots are written under `test-results/`.

For live verification, sign in with a fictional owner already signed in on a test phone, compare store names, refresh the browser, sign out and verify that the phone can still access its account online.

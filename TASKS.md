# Sari POS tasks

## Mobile UI redesign · 23 December 2026

The nine phases below cover the Flutter mobile interface. They are separate from the [release roadmap](docs/ROADMAP.md) and the web portal. See [STATUS.md](STATUS.md) for implementation evidence. A checked box means the code and automated checks are complete. Owner acceptance and physical device checks are tracked separately.

### Phase 1 · Design system, dashboard and navigation

- [x] Apply shared emerald colors, typography, action tiles and responsive spacing in light and dark themes.
- [x] Show store name, business date, icon-only connectivity, daily sales, known profit, expenses, cash and outstanding utang.
- [x] Provide shortcuts to collections, expenses and stock receipts. Show stock alerts, digital totals and the latest sale with access to history.
- [x] Keep Home, Products, Sell, Suki and More reachable. Share destinations between More and the drawer.

### Phase 2 · New Sale, product selection and scanning

- [x] Keep search, scan and basket controls accessible while the product list scrolls. Support favorites, categories, barcode search and a retry when the catalog fails to load.
- [x] Show prices, piece and pack quantities, tracked stock and shortage hints. Refresh stock on a new sale after checkout.
- [x] Make Quick Sale price-first with optional name and cost. Keep actions reachable above the keyboard.
- [x] Add a camera guide and offline barcode entry. Preserve manual search and entry when camera access fails.

### Phase 3 · Checkout, payment and receipts

- [x] Make the editable basket collapsible. Keep the amount due, payment method and confirmation accessible on small phones.
- [x] Show cash received, shortage or change with Exact Amount and the keypad. Keep confirmation disabled for invalid tenders.
- [x] Keep GCash and Maya verification adjacent to confirmation. Show the amount paid, amount owed and projected customer balance for split payments and full utang.
- [x] Separate receipt totals from item details. Retain the saved receipt number, payment references, New Sale and Back to Dashboard.

### Phase 4 · Products and inventory

- [x] Refine product search, favorites, categories, add and edit forms, photos, cropping and piece or pack pricing.
- [x] Distinguish low stock from zero stock. Label known inventory value and surface missing costs.
- [x] Simplify receiving stock and adjustments. Verify pack conversions, cost warnings, adjustment reasons and shortage overrides.

### Phase 5 · Suki and utang

- [x] Add customer search, a balance filter and an outstanding total. Keep nickname-only creation available.
- [x] Prioritize payment collection, credit limits, available credit and activity history on the customer account.
- [x] Show applied payment, change, remaining debt and digital refunds. Check partial payments, corrections and reversals.

### Phase 6 · Expenses, drawer and financial history

- [x] Put expense amount and payment source first, followed by recent expenses and corrections.
- [x] Explain expected cash using opening cash and movements. Separate cash counts from capital, withdrawals and personal stock use.
- [x] Group history by day with filters and sale details. Distinguish item returns from full voids. Retain reasons and confirmation of effects on stock and debt.

### Phase 7 · Reports and analytics

- [x] Consolidate date selection and report navigation. Preserve report coverage, export options and plan restrictions.
- [x] Explain known profit, missing costs, stock losses and historical cost corrections.
- [x] Improve sales trends, payment mix, product rankings, category totals and restock priorities. Reconcile totals with the local ledger.

### Phase 8 · Settings, account and security

- [x] Group store and owner profiles, subscription, backup, security, language and theme settings. Make current status clear.
- [x] Review sign-in, registration, password reset, onboarding, account deletion, cloud recovery and trial information.
- [x] Review PIN setup, biometrics and unlock screens. Preserve offline access rules and protect store details while locked.

### Phase 9 · Consistency and device validation

- [x] Check navigation, spacing, contrast, tap targets, screen-reader labels, large text, loading, empty and error states across all phases.
- [ ] Check English and Filipino in both themes at 320 × 568, 390 × 844 and larger sizes. Verify keyboard, camera, torch and one-handed use on Android and iOS.
- [x] Run an offline trading day with fictional data. Restart and reconcile sales, payments, drawer cash, stock, utang, returns and reports. Verify duplicate submission protection.
- [x] Record owner approval of the mobile redesign in STATUS.md (28 December 2026).
- [ ] Record the remaining physical device results and any issues in STATUS.md before closing validation.

### Checks for each phase

Format touched Dart files, run `flutter analyze` and `flutter test`, and record results and unresolved issues in STATUS.md. Keep money in integer centavos, preserve offline checkout and approved business rules, and use fictional data. Provide a text-only change report. Record owner acceptance only after explicit confirmation.

## Original milestone and acceptance scripts

## POS-001 | Prototype approved by owner on 15 December 2026

Implementation scope for owner review. One cashier, one phone, cash only, whole pieces. No login, tax calculation, discount, printing, stock changes or persistent sales. Display a visible demo label. Closing the app clears the demo.

### Cashier acceptance script

1. Open the installed mobile demo in airplane mode. The demo opens on a minimal dashboard with a language switch and New Sale. Tap New Sale. The cart starts empty and Review & Pay is disabled.
2. Tap Coffee (PHP 13) twice and Soap (PHP 19) once on the grid. Expect three items, PHP 45.00 total. Tap Review & Pay to open a separate checkout screen.
3. Remove one coffee. Expect PHP 32.00. Add it again to return to PHP 45.00.
4. Enter PHP 40.00. Show PHP 5.00 short and block confirmation.
5. Tap Exact Amount. Expect PHP 45.00 received and zero change. Manually enter PHP 100.00. Expect PHP 55.00 change. No denomination buttons appear.
6. Tap confirm twice rapidly. Expect a single demo completion with total, cash and change visible until an action is chosen. Tap New Sale and verify an empty cart and cleared cash.
7. Add two coffees and one soap again. Open Review & Pay. Verify that blank, negative, invalid and more than two decimal places cannot complete checkout. PHP 45.50 must return PHP 0.50 change.
8. Complete the second sale and tap Back to Dashboard. Verify the dashboard opens.

Owner check | Can you complete the sale one-handed and see the total and change without scrolling? Record device and any friction.

### Product selection for launch

Include favorites, categories, name search and barcode scanning at launch. Quick Sale accepts a selling price with optional name and cost. Proposed sequencing places these features after the initial cash demo.

## POS-002 | Local sale integrity

Persist one sale atomically with Drift and SQLite, price snapshots and a unique sale ID. Test restart, rollback after simulated failure and duplicate submission. Account for the approved inventory and reporting rules in DECISIONS.md, rounds 4, 7 and 13.

### Native device check

1. On a fresh internal install, enable airplane mode. Sell two coffees and one soap for ₱45. Enter ₱100 and confirm twice quickly.
2. Note the saved receipt number and ₱55 change. Force close and reopen. Home should show the same number, total, received and change. Check this receipt before repeating an interrupted sale.
3. Make a genuinely new identical sale. Expect a new number. Reopen and check the latest receipt again. Record device, OS and results. The browser preview remains temporary and cannot verify native storage.

### Inventory acceptance examples for later milestones

- Save a product with only a name and selling price. Enabling stock tracking requires an opening count. Untracked products do not trigger stock warnings.
- Receive two boxes of 24 sachets. Sell three sachets and one box. Expect 21 sachets left. Reject fractional packs or pieces.
- Receive 10 pieces at PHP 10 each, sell six, then receive six at PHP 15 each. Expect 10 pieces at a moving average of PHP 13 each.
- With one piece left, try selling two. Cancel leaves stock unchanged. Update Stock permits a correction. Sell Anyway followed by confirmation leaves negative one piece.

### Purchase and cost checks for POS-009, POS-010 and POS-016

Use independent fictional scenarios.

- Record two boxes at PHP 240, 12 soaps at PHP 15 and one case at PHP 360 without a supplier name. Verify one purchase for PHP 1,020, all stock additions and no immediate expense or sale. Drawer cash falls PHP 1,020 if paid in cash. Repeat with GCash and Maya and verify no drawer change.
- With four pieces at PHP 10, receive six at PHP 15. Verify a price warning showing PHP 15 new cost and PHP 13 moving average after receipt. Keep the selling price in one run. Change it in another and verify earlier sales retain their original prices.
- Receive 12 pieces for 10,000 centavos. Sell in several transactions with a restart partway through. Verify allocated cost plus remaining value equals 10,000 centavos after each sale. At zero stock expect exactly 10,000 centavos allocated.
- Start with two pieces costing PHP 10 each. Override the warning and sell five at PHP 15. Expect stock of negative three, PHP 75 sales, PHP 10 known gross profit and PHP 45 of sales missing costs. Restock at PHP 12 and verify the historical warning remains.
- Remove three expired items costing PHP 25 each, two broken items at PHP 15 and five missing items at PHP 10. Verify a PHP 155 reduction in inventory value and operating profit, with no cash or sales change. Compare personal consumption in POS-015.

### Utang acceptance examples for a later milestone

Use fictional customers and simulated payments offline.

- Create a customer with a nickname alone. Leave all optional fields blank. Record a PHP 200 sale entirely on utang. Expect PHP 200 owed and zero received.
- For the same customer, record a PHP 150 sale with PHP 50 paid now. Expect PHP 100 added to utang, bringing the balance to PHP 300.
- Record a PHP 180 repayment. Expect PHP 120 owed. Show both purchases and the repayment in history without allocating the payment to either purchase or showing due dates or overdue labels.
- Set a PHP 150 limit. Adding PHP 30 to PHP 120 does not trigger a warning. In a separate trial from PHP 120, adding PHP 50 warns that the proposed balance exceeds the limit by PHP 20. Cancel leaves PHP 120 owed. Override and confirm to reach PHP 170.

### Utang exceptions for POS-011, POS-012 and POS-022

Use independent fictional scenarios.

- Enter PHP 1,250 from a notebook. Expect PHP 1,250 owed with unchanged sales, profit, cash and stock. Require a type for a manual entry. Record one PHP 100 tracked item on credit. Expect PHP 1,350 owed, PHP 100 in sales and one fewer unit. Correct a PHP 50 notebook overstatement with a reason. Expect PHP 1,300 owed and unchanged sales.
- Receive PHP 200 cash against PHP 180 owed. Show PHP 20 change, zero debt and PHP 180 added to cash. No credit or new sale is created.
- From PHP 1,500 owed, enter PHP 1,000 cash, reverse it and record PHP 100. Expect PHP 1,400 owed, net receipts of PHP 100 and all three events retained. Reject a second reversal of the original.
- Record PHP 500 on utang and collect PHP 200 later. In separate runs return PHP 150 or PHP 400 of goods. The first leaves PHP 150 owed and no refund. The second clears the balance and leaves PHP 100 to refund.
- Add PHP 80 from another sale before repeating the PHP 400 return. The customer's combined PHP 380 debt clears and PHP 20 is due back. Verify the original sale alone records the merchandise return.

### Payment and expense acceptance examples for later milestones

Use simulated payments in airplane mode. POS-001 remains cash only.

- Record a PHP 150 GCash sale without a reference and a PHP 60 Maya sale with a fictional reference. Prompt the cashier to check receipt before confirming. Show separate totals, no wallet balances and no cash drawer change.
- For a PHP 350 sale, accept PHP 300 via Maya and PHP 50 in explicitly selected utang. Reject cash plus Maya on the same sale. Full utang remains possible.
- Require an expense amount and category. Verify cash is preselected, date and time are filled in and notes can be blank. Record PHP 30 cash and PHP 40 GCash expenses. Expect PHP 70 in expenses and only PHP 30 deducted from the drawer.

### Reporting acceptance examples for later milestones

Use independent fictional scenarios. Check dashboard and report totals against the same transactions.

- Sell goods costing PHP 75 for PHP 100 entirely on utang. Expect PHP 100 sales, PHP 25 gross profit and zero cash received. Collect PHP 100 in cash tomorrow. Tomorrow's cash receipts rise by PHP 100 and debt falls to zero. Neither sales nor profit increase on collection.
- Record PHP 250 sales with PHP 195 known cost and a PHP 200 Quick Sale with missing cost. Show PHP 450 sales, PHP 55 known gross profit and a warning identifying PHP 200 of sales with missing costs. Preserve the warning in exported profit reports.
- With PHP 500 opening cash, record three sales of PHP 1,200 cash, PHP 500 GCash and PHP 300 utang. Collect PHP 100 of prior utang in cash and pay PHP 150 cash expenses. With PHP 1,450 product costs, expect three sales totaling PHP 2,000, PHP 550 gross profit, PHP 400 operating profit and PHP 1,650 expected cash.
- Check all eight reports in DECISIONS.md, round 7. Compare a single-day custom sales range with the matching preset. Generate PDF and CSV offline, verify dates and totals and open the phone's share menu.

### Proposed owner access and correction checks

Use separate fictional scenarios offline after setup.

- With app locking disabled, open the dashboard without a PIN. Enable locking and lock the app. An incorrect PIN keeps records hidden. The correct PIN unlocks the app offline. On a supported phone, verify biometric unlock and PIN fallback. No employee setup is required.
- Start with 12 bottles costing PHP 15 each. Record a mistaken cash sale of 10 at PHP 20 each. Void it and record one bottle sold. Expect 11 left, PHP 20 net cash received and PHP 5 gross profit. Retain the voided sale and replacement. Reject a second void.
- Sell three sachets at PHP 13 each. Return one resalable sachet for PHP 13. Return the remaining two as damaged for PHP 26. Expect PHP 39 total refunds, only one unit added back to sellable stock and no further return allowed. Verify a separate full return in one step.
- Check history after restart. Confirm that each correction appears once and references its original sale. Verify a price change shows the previous and new prices and leaves completed sale amounts intact.

### Proposed pre-launch account and recovery checks

- Register once online. Restart in airplane mode and complete a simulated cash sale without a fresh online sign-in.
- With a free account, manually back up fictional store data. Restore on a replacement phone through online sign-in and compare products, stock, sales, expenses and utang balances with the saved state.
- Interrupt a backup. Confirm the previous successful backup remains recoverable and the app shows when it was saved. Distinguish pending changes from backed-up data.
- With premium enabled, record an offline sale. Reconnect and retry an interrupted upload. Verify the restored sale appears exactly once and an earlier backup version remains available.

### Proposed POS-028 trial and downgrade checks

- Register and leave setup unfinished. Verify the trial has not started. Complete setup without a sale. Verify full access for 60 days. Restart and edit the store profile without resetting the start date.
- At online expiry without renewal, verify free access. Repeat offline for both trial and paid expiry. Verify premium access just before the seven-day grace ends and free access afterward. Restarting offline must not extend grace.
- Reconnect during grace with a renewed subscription and verify premium access. In a separate run reconnect with confirmed expiry and verify free access.
- Simulate expiry during checkout. Verify the sale completes once. Confirm free product registration, customer creation, collections against older debts and manual cloud recovery.

### Proposed report, recovery and archive checks

- POS-020. On January 15, 2027, free reports and both exports include December 1, 2026 through January 15, 2027. November 30 data remains outside all three, including in a custom range crossing the cutoff. Confirm older transaction lookup and debt collection still work. Premium can include November.
- POS-026 and POS-027. For a free account, complete two backups and interrupt a third. Verify only the second is recoverable. For premium, create 31 successful daily points plus several same-day transaction uploads. Verify points 2 through 31 remain alongside current data.
- POS-028. After paid expiry without renewal, verify older versions can be restored just before the 30-day transition ends. Afterward verify only the latest successful backup remains, with local history unchanged. Test independently of offline grace.
- POS-032. Delete unused fictional entries. Block archiving while stock or utang remains unresolved. After resolution, block deletion of used entries and allow archiving. Confirm active lists exclude archived entries. Restore and verify the same historical sales and repayments appear exactly once.

### Round 15 acceptance examples

Use fictional transactions offline. All wallet entries simulate transfers confirmed by the owner.

- POS-011. Check that merchandise, opening balances and adjustments are available. No cash lending option appears.
- POS-014. Skip opening cash. Take PHP 1,500 cash sales and PHP 300 cash repayments and pay PHP 200 expenses in cash. Display +PHP 1,600 movement with starting cash missing. Repeat with an explicit zero opening count and expect PHP 1,600 drawer cash. Also test an expense-only day for negative movement.
- POS-033. Repeat independently for GCash and Maya. Receive PHP 200 toward PHP 180 owed. Show PHP 200 received, PHP 180 applied, zero remaining debt and PHP 20 refund owed. Restart, mark the external PHP 20 wallet refund settled and verify net digital movement of PHP 180. Reject a second settlement. Sales, profit and drawer cash stay unchanged.
- POS-034. Sell 21 units in separate PHP 12 sales with unknown costs. Select 20 and preview PHP 8 unit cost. Cancel and verify no change. Confirm with a reason. Expect PHP 160 known cost and PHP 80 known gross profit for the selected sales. The remaining PHP 12 sale stays flagged. Verify the original period in reports and exports and the correction timestamp in history.
- POS-035. Test sale void, repayment reversal, expense correction, balance correction, historical cost correction and inventory adjustment with no reason, with reason alone and with reason plus notes. Confirm only valid attempts affect history and balances.

## Later

Follow [ROADMAP.md](docs/ROADMAP.md) for release sequencing. Revisit applicable requirements before live use.

After the MVP, evaluate customer cash-in and cash-out services separately from retail payment recording.

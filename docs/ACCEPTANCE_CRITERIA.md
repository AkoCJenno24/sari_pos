# Sari POS | Proposed acceptance criteria
These checks describe expected results. See [status](../STATUS.md) for completed checks and pending device trials. Use fictional data and simulated payments. Follow the detailed [scenarios](../TASKS.md) and [business rules](BUSINESS_RULES.md). Record device, build, language, input, expected and actual outcome. Policy-dependent cases stay open until the owner decides.

| ID | Feature | Check |
| --- | --- | --- |
| POS-001 | Cashier prototype | Run all eight POS-001 steps in TASKS.md in airplane mode. Verify the demo label, visible change and cleared state after closing. |
| POS-002 | Local sale integrity | Persist one sale with lines, price snapshots, payment and applicable stock changes. Simulate failure midway and expect no partial changes. Retry a duplicate ID and restart. Expect one complete sale. |
| POS-003 | Bilingual dashboard | Switch English to Filipino and back. Reopen offline. Verify identical amounts, readable labels, transaction count, expenses, profit, cash, utang, alerts and all three shortcuts. |
| POS-004 | Product setup | Save defaults with no cost. Add category, image, favorite, barcode and alert threshold. Require opening units when tracking starts. Verify low-stock visibility below threshold. |
| POS-005 | Find products | Find the same item by favorite, category, name and offline scan. Each selection adds one. Denied camera access leaves search usable. |
| POS-006 | Quick Sale | Require price. Accept blank name and cost. Confirm no invented cost appears in reports. |
| POS-007 | Checkout | Change quantities, remove the last item and check the disabled empty state. Enter exact and excess cash. Verify both completion actions and the absence of denomination buttons. |
| POS-008 | Wallet entries | Run GCash and Maya examples in TASKS.md. Allow optional references, one method plus utang, and no transfer processing or wallet balance. |
| POS-009 | Tingi and purchasing | Run shared stock, weighted average, multi-product receipt, price warning and centavo checks in TASKS.md. Reject fractional units and preserve distinct pack and piece prices. |
| POS-010 | Stock adjustments | Record a count correction and verify history. Exercise cancellation, update and override on insufficient stock. Verify untracked goods never warn. Run the partial shortage and categorized loss checks in TASKS.md. |
| POS-011 | Customer accounts | Create a nickname-only account and one with contact details, notes and a limit. Test below, exactly at and above the limit. Verify no overdue labels. Run the notebook, merchandise and correction example in TASKS.md. |
| POS-012 | Utang and collections | Run the PHP 200, PHP 150 and PHP 180 sequence in TASKS.md. Expect PHP 120 outstanding and no extra sale on repayment. Verify cash change and the reversal sequence against both debt and drawer totals. |
| POS-013 | Expenses | Verify required amount, category and method, automatic timestamp, default cash and blank notes. Compare digital and cash impact. |
| POS-014 | Drawer reconciliation | Run the PHP 1,650 example in TASKS.md. Compare actual count against expected. Test skipped and zero opening cash separately. Skip closing and confirm selling still works. |
| POS-015 | Owner movements | Add PHP 500 and withdraw PHP 100. Cash rises PHP 400. Consume one item costing PHP 15. Stock falls one and withdrawal in kind rises PHP 15. Sales and profit stay unchanged. |
| POS-016 | Sales and profit reports | Compare counts, revenue, costs, gross and operating profit in TASKS.md. Verify inventory losses reduce operating profit once and oversold units flag missing costs. Preserve incomplete-cost warnings in exports. |
| POS-017 | Payment and expense reports | Compare immediate cash, GCash, Maya and new utang against sales. Group expenses by category and separate later collections. |
| POS-018 | Utang and cash reports | Verify repayments reduce outstanding debt once and only cash collections enter the drawer. Check against customer history. |
| POS-019 | Product and inventory reports | Sell two pieces at PHP 13. Product sales show two units and PHP 26. Tracked inventory falls two and alerts reflect the remaining count. |
| POS-020 | Filters and sharing | Test today, yesterday, last seven days, this week, this month, last month and custom ranges across midnight. Check the calendar boundary in TASKS.md for viewing, PDF and CSV. Compare totals offline and open the share menu. |
| POS-021 | Owner lock | Run optional PIN, incorrect PIN and biometric fallback checks in TASKS.md. Confirm no employee configuration is required. |
| POS-022 | Voids and returns | Run the bottle void and full and partial sachet returns in TASKS.md. Reject duplicate voids and excess returns. Keep damaged goods out of available stock. Test debt-first settlement after collections and across purchases using the utang examples. |
| POS-023 | Financial history | Compare every supported event in decision 45 B with history after restart. Verify corrections link to originals and previous sales retain original prices. |
| POS-024 | Internal trading day | Repeat on a small Android phone with fictional data. Restart, reconcile all eight reports against the transaction log and record any clipped amount or discrepancy. |
| POS-025 | Registration | Show a clear first-use connectivity message. Register online once and reopen in airplane mode without requiring online sign-in. |
| POS-026 | Manual backup and restore | Verify reminder, manual upload, last success time and recovery checks in TASKS.md. A different account cannot read the store. Report exports cannot be imported as backups. |
| POS-027 | Automatic uploads | Record offline, reconnect, interrupt and retry. Verify one restored copy per transaction and the 30 daily recovery points in TASKS.md. Checkout remains responsive throughout. |
| POS-028 | Trial and plan access | Verify 60 days from initial setup completion. Test trial and subscription expiry offline, seven-day grace, reconnection and free recovery using TASKS.md. Check paid expiry recovery at 30 days. Verify premium reactivation without duplicate records. |
| POS-029 | Release validation | Owner runs an internal pilot with fictional transactions on low-end Android in both languages. Record device, results, outstanding issues and owner decision. Verify iOS before broader availability. |
| POS-030 | Future device sync | Proposed future check. Sell offline on two phones and collect against one balance. Reconnect and verify each unique event once under agreed conflict rules. |
| POS-031 | Future web dashboard | Proposed future check. Compare a synchronized report and date range with the phone. Verify access is confined to the correct store. |
| POS-032 | Product and customer archives | Run the unused, outstanding and settled cases in TASKS.md. Confirm archive and restore preserve original transaction links, counts and balances. |
| POS-033 | Digital overpayments | Run the GCash and Maya cases in TASKS.md. Reconcile the gross receipt, debt reduction, unpaid refund and settlement after restart. Prevent duplicate settlement. |
| POS-034 | Historical cost corrections | Verify selected lines, preview, cancel and confirm. Compare the original sales period, missing-cost warning and correction history using TASKS.md. |
| POS-035 | Correction reasons | For each correction in BUSINESS_RULES.md, reject a missing reason without changing records. Accept a predefined reason with blank notes. Verify reason and optional notes persist after restart. |

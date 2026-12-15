# Sari POS test strategy

[Architecture](ARCHITECTURE.md) · [Acceptance criteria](ACCEPTANCE_CRITERIA.md) · [Cashier and financial examples](../TASKS.md)

Proposed checks only. Use fictional records, controlled clocks and simulated money throughout. The owner decides acceptance. Do not run external trials.

## Where to test

| Layer | Method and evidence |
| --- | --- |
| Pure Dart | Table-driven tests for parsing, pricing, quantities, change, cost allocation, debt, calendar ranges and access. Generate repeatable sequences with fixed seeds. Check invariants after each operation. |
| Application | Fake clock, ID generator, repository and connection status. Exercise double taps, stale confirmations, cancellation, retry, rollback and plan changes during checkout. Assert exact commands and state transitions. |
| SQLite | Use temporary file-backed databases with real Drift transactions, constraints and migrations. Reopen from disk and compare rows and balances. Mocks alone cannot prove durability. |
| Flutter widgets | Exercise keyboard, large text, narrow screens, navigation, focus, language switching, accessibility labels, disabled actions and plain-language errors. |
| Devices | Test in airplane mode on a low-end Android phone. Use profile or release builds for timing. Repeat critical paths on iOS before broader availability, including camera denial, sharing, unlock and recovery. |
| Cloud later | Start with a fake transport that loses, duplicates and delays acknowledgements. Then use isolated test accounts and private storage to verify actual permissions, retention and restore. |

## Coverage and gates

| Backlog | Required evidence |
| --- | --- |
| POS-001 | Run all eight cashier steps. Two coffees and one soap total ₱45. ₱40 blocks, ₱45.50 gives ₱0.50, ₱100 gives ₱55. Test invalid text, rapid taps, both exits, visible demo label and clearing on close. Owner checks one-handed use. |
| POS-002 | Pass the failure matrix below before cloud work. Compare totals, prices, payment, cost parts and stock after reopening. |
| POS-003–008 | Verify both languages, product defaults, favorites, categories, search, offline scan, Quick Sale, cart edits, independent wallet confirmation, full credit and one immediate method plus optional credit. Reject mixed cash and wallet. |
| POS-009–010 | Two boxes of 24 less three pieces and one box leave 21. Check whole quantities, supplier warning, ₱13 average, price snapshots, shortage cancellation and override, loss classification and unknown cost. |
| POS-011–012, POS-033 | Verify opening debt, partial credit, limits, repayments, one reversal and replacement. On ₱200 against ₱180 debt return ₱20 cash change or record ₱20 wallet refund owed. Settle once after restart. Exclude loans. |
| POS-013–015 | Verify default cash expenses, skipped versus zero opening, negative movement, optional closing, withdrawals, capital and personal consumption. |
| POS-016–020, POS-034 | Reconcile all eight reports below. Test every preset and custom filter, midnight and year rollover. On 15 January 2027 free access starts 1 December 2026. Compare screen, PDF and CSV. Correct 20 of 21 unknown ₱12 lines at ₱8 each. Expect ₱80 known profit and ₱12 still flagged. |
| POS-021–023, POS-032, POS-035 | Check offline lock, biometric fallback, void and replacement, partial and full returns, original sale links, history after restart and archive restoration. Reject missing reasons for all six correction types. Allow blank notes. Reject deletion of used records. |
| POS-024 | Complete one simulated trading day offline, interrupt and restart, then independently reconcile reports and activity. Investigate every discrepancy before registration work. |
| POS-025–027 | Verify registration once, offline reopening, reminders, manual snapshot, premium retry, account isolation, interrupted restore, old phone rejection and version retention. |
| POS-028–029 | Check day 60, seven-day offline grace, renewal, paid expiry plus 30 days and free fallback independently. Confirm no restart extends deadlines. Run the owner-only Android pilot in both languages and record release decision separately. |
| POS-030–031 | Future only. Reconnect two phones in both orders after selling the last unit and collecting the same balance. Require agreed conflict outcomes and matching authorized web reports at the same server position. |

## POS-002 failure matrix

For checkout navigation, hold a simulated save open. Invoke system Back, toolbar Back and a direct navigator pop in separate tests immediately after confirmation, without pumping a frame. Verify the same route remains current and the receipt appears once after commit. Separately remove the route externally during a save and verify receipt recovery. On a known stock rejection, verify editing and Back work again.

| Injected condition | Required result |
| --- | --- |
| Fail after each insert group and just before commit, including disk full | All affected tables equal the pre-sale state. No success screen. Retry can finish once. |
| Kill process before commit or immediately afterward before UI acknowledgement | Reopen to zero or one complete sale according to commit outcome. A committed receipt can be retrieved. No orphan rows. |
| Submit the same ID twice concurrently, then again after restart | Same receipt, one deduction. Reusing the ID with changed content fails. Identical carts with distinct IDs can both sell. |
| Change price or available stock between review and submit | Request review again. Never save an unapproved override. Earlier receipts retain their snapshots. |
| Upgrade a populated fixture, interrupt migration, retry and try an unsupported future schema | Preserve the original on failure. Successful upgrade matches fresh schema and reconciles all pre-existing values. |

Repeat rollback tests when debt, settlements, corrections and upload rows join the transaction. Verify no queue entry survives a failed sale and no committed premium change is skipped.

## Independent reconciliation

Use a hand-calculated fixture separate from production query code. Compare before and after restart, migration and restore.

- **Sales and profit and loss.** Three sales of ₱1,200 cash, ₱500 GCash and ₱300 utang total ₱2,000. With ₱1,450 known cost and ₱150 expenses expect ₱550 gross and ₱400 operating profit. Separately check ₱155 categorized inventory losses deducted once.
- **Payment breakdown and expenses by category.** Verify the three sale amounts separately. Collect ₱100 of older debt in cash. Keep it outside sales. Check the ₱150 cash expense against its category.
- **Utang and cash movement.** Debt increases by ₱200 net. Opening ₱500 plus ₱1,200 plus ₱100 less ₱150 gives ₱1,650. Without opening cash show +₱1,150 movement.
- **Product sales and inventory.** Compare line quantities with base-unit movements. Across random sale groupings and restarts, allocated cost plus remaining value for 12 pieces purchased at 10,000 centavos stays 10,000. At zero pieces all cost is allocated.
- **Incomplete costs and corrections.** Confirm a partial shortage leaves known units profitable and flags only uncovered revenue. Verify cancellation changes nothing. After correction, reconcile the original report period, export warnings and separate correction timestamp. Test debt-first returns across multiple sales.

## Recovery and security drills

1. Back up twice on free, interrupt a third. Restore the second on another device. Corrupt a copy and verify the working store survives. Compare IDs, counts, images, balances, corrections and archive flags.
2. Lose the server response after upload, retry and restore once. Run 31 successful premium days with multiple same-day uploads. Recover days 2–31 and latest data. Check dependent files after compaction and paid downgrade. Verify old-generation writes cannot replace restored data.
3. Test anonymous, wrong-owner and expired sessions against list, read, upload, publish, delete and restore. Check logs, task previews, temporary exports and credential exclusion from backups. Test a wrong PIN across restart and unavailable biometrics.
4. Record search and confirmation median and 95th percentile on a small and a year-sized fictional store. Repeat during upload and network failure. Track peak memory, disk use, bytes uploaded and restore duration. Set budgets from measured pilot results.

## Execution and evidence

For implementation changes format touched Dart files, run `flutter analyze` and `flutter test`, then run the relevant device scenarios with `flutter test integration_test` when available. Repeat after fixes. Record build, device, OS, language, fixture, network, steps, expected and actual values, timings and any skipped checks in [status](../STATUS.md). Keep unresolved policy cases pending. A passing automated suite does not establish owner acceptance.

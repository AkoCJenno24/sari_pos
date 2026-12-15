# Sari POS product decisions

## 2026-12-15 | Product requirements baseline approved

The owner selected Option A at the formal product review and approved the [product requirements](PRD.md) as the planning baseline. Resolve the [open decisions](OWNER_REVIEW.md) at their respective milestones. This approval covers product direction only. Coding authorization and milestone acceptance remain separate.

## 2026-12-15 | Round 1 | Owner confirmed

| Topic | Decision |
| --- | --- |
| Primary customer | Traditional neighborhood sari-sari stores in the Philippines |
| Business objective | Build a commercial application for Filipino store owners |
| Revenue model | Freemium with optional premium features |
| First release | One owner using one phone |

The owner ranked these problems in order of importance.

1. Tracking daily sales and expenses.
2. Keeping track of outstanding utang and collecting repayments.
3. Knowing how much profit the store actually earned.

See rounds 8 and 10 for plan decisions. These decisions do not constitute acceptance of POS-001.

## 2026-12-15 | Round 2 | Owner confirmed

| Question | Decision |
| --- | --- |
| 6 B | Opening cash (panukli) is optional. Owners can sell without entering it. |
| 7 C | Group transactions automatically by calendar day. Cash reconciliation is optional. Skipping it never blocks the next day's sales. |
| 8 B | Record personal withdrawals and additional capital separately. Withdrawals reduce cash without reducing profit. Capital increases cash without increasing sales or profit. |
| 9 B | Personal consumption reduces stock and records the goods at cost as an owner withdrawal in kind. It creates no sale or cash receipt. |
| 10 B | Open on the dashboard. Provide a prominent New Sale action. |

Round 7 defines the product dashboard. Which screens to include in the POS-001 demo remains open.

## 2026-12-15 | Round 3 | Owner confirmed

| Question | Decision |
| --- | --- |
| 11 A | Select products on a grid, then review the cart and pay on a separate screen. |
| 12 D | Launch with favorites, categories, name search and barcode scanning. |
| 13 C | Allow Quick Sale for unregistered items. Require a selling price and allow an optional name and cost. |
| 14 B | Accept manual cash entry and offer Exact Amount. Omit suggested denomination buttons. |
| 15 C | Keep total, cash and change visible after confirmation until the cashier chooses New Sale or Back to Dashboard. |

Barcode scanning is a launch requirement. The timing of its first prototype remains open.

## 2026-12-15 | Round 4 | Owner confirmed

| Question | Decision |
| --- | --- |
| 16 C | Require product name and selling price. Default the unit to piece. Cost, category, barcode, image, low-stock alert and favorite status are optional. Require a starting quantity only when stock tracking begins. |
| 17 B | Share one stock count across units. Convert purchases and sales automatically to the smallest configured whole unit. Allow separate selling prices for packs and pieces. |
| 18 A | Sell whole pieces and packs only. Exclude fractional quantities, weight, volume and budget-based dispensing. Quick Sale can still accept a manually entered price. |
| 19 B | Use moving weighted average cost based on remaining stock and incoming purchases. |
| 20 B | When tracked stock is insufficient, warn and offer Update Stock, Sell Anyway or Cancel. An explicit override can take stock below zero. |

Rounds 7 and 13 define incomplete profit reporting, fractional cost allocation and oversold units.

## 2026-12-15 | Round 5 | Owner confirmed

| Question | Decision |
| --- | --- |
| 21 B | Require a customer name or nickname. Mobile number, address or purok, credit limit and notes are optional. |
| 22 B | Allow full or partial utang at checkout. Add only the unpaid portion to the selected customer's balance. |
| 23 A | Deduct repayments from one running balance per customer. Do not allocate repayments to individual purchases. |
| 24 B | Allow an optional per-customer credit limit. Warn when the proposed balance exceeds it and let the owner override or cancel. |
| 25 A | Show the outstanding balance and transaction history without due dates or overdue indicators. |

See round 12 for opening balances, manual entries, cash overpayments and corrections.

## 2026-12-15 | Round 6 | Owner confirmed

| Question | Decision |
| --- | --- |
| 26 B | Record GCash and Maya payments offline with an optional reference number. The cashier verifies receipt independently before confirming. Sari POS does not process or verify the transfer. |
| 27 A | For the MVP, accept one payment method per sale (cash, GCash or Maya) plus optional utang. Full utang remains available. |
| 28 C | Track the physical cash drawer. Summarize recorded GCash and Maya transactions separately without maintaining wallet balances. |
| 29 B | Require an expense amount, category and payment method. Default to cash, populate date and time automatically and allow optional notes. |
| 30 B | Defer customer cash-in and cash-out services to the future roadmap. |

## 2026-12-15 | Round 7 | Owner confirmed

| Question | Decision |
| --- | --- |
| 31 B | Show today's sales, transaction count, profit and expenses, expected drawer cash, total outstanding utang and low-stock alerts. Provide New Sale, Utang and Expenses actions. |
| 32 A | Recognize the sale and its gross profit at checkout, including the portion sold on utang. A later repayment reduces debt and records money received without adding sales or profit again. |
| 33 B | Show gross profit from items with known costs. Warn when profit is incomplete and show the value of sales missing costs. Never assume an unknown cost is zero. |
| 34 B | Include eight MVP reports covering sales, profit and loss, payment breakdown, expenses by category, utang, cash movement, product sales and inventory. |
| 35 C | Offer today, yesterday, last 7 days, this week, this month, last month and custom date ranges. Support PDF and CSV export and sharing through the phone's share menu. |

Round 15 defines cash display when opening cash is skipped. Historical inventory reporting and export rollout timing remain open.

## 2026-12-15 | Rounds 8 and 8B | Owner confirmed

| Question | Selection |
| --- | --- |
| 36 A / 36.1 A | Require online registration once at commercial setup. Routine use on the registered phone works offline. Account recovery requires internet. |
| 37 B / 37.1 B | Free users can initiate cloud backups, receive reminders and restore from the cloud. Premium adds automatic uploads and backup version history. |
| 38 D | For premium users, attempt to upload each transaction when connected. Save locally first, queue offline changes and retry after reconnecting. Checkout never waits for the cloud. |
| 39 C | Restore store data through cloud sign-in only. PDF and CSV exports are reports. They cannot restore the store. |
| 40 A / 38.1 B | Build the single-device MVP locally for internal testing. Add authentication, cloud recovery and automatic uploads before commercial release. Multi-device synchronization and the web dashboard follow later. |

Round 14 defines backup version limits and recovery after premium expires.

## 2026-12-15 | Round 9 | Owner confirmed

| Question | Decision |
| --- | --- |
| 41 B | Offer an optional app PIN and biometric unlocking on supported devices. Routine unlocking works offline after registration. |
| 42 A | Owner-only MVP on one phone. No separate cashier mode, employee profiles or permission settings. |
| 43 C | Correct a completed sale by voiding it and recording a new sale. Preserve the original, mark it void and reverse its effects. |
| 44 C | Support full and partial returns linked to the original sale. Record quantity, reason and whether returned goods can go back into available stock. |
| 45 B | Keep financial activity history for sales, voids, returns, utang, repayments and reversals, expense corrections, stock adjustments, cost and price changes, withdrawals, added capital and backup restorations. |

PIN length, lock timing and recovery remain open. See round 12 for returns involving utang and round 15 for correction reasons. Recording a reversal does not transfer money through GCash or Maya.

## 2026-12-15 | Round 10 | Revised owner selections

These choices supersede the earlier round 10 reply.

| Question | Selection |
| --- | --- |
| 46 C | Offer English and Filipino with a language selector. |
| 47 C | Start with an Android pilot before broader Android and iOS availability. |
| 48 D | Offer a full-featured trial followed by a limited free plan. Round 8B keeps manual cloud backup and recovery free. |
| 49 E | Defer pricing until validation. No subscription price has been approved. |
| 50 A | The owner tests internally and decides release readiness. No external testing is authorized. |

Round 11 resolves the pilot audience and trial terms.

## 2026-12-15 | Round 11 | Owner confirmed

| Question | Decision |
| --- | --- |
| 51 A | The owner runs the Android pilot internally with simulated store operations. |
| 52 D | The full-featured trial lasts 60 days. |
| 53 C | Limit historical reports and premium features on the free plan. Keep daily operations unrestricted, including product and customer counts, sales and utang collections. Manual cloud backup and recovery remain free. |
| 54 B | If the trial or subscription expires offline, allow seven days of premium access while awaiting verification. |
| 55 D | Start the trial automatically when initial store setup is complete. |

Round 14 defines the free reporting window and backup retention. Subscription pricing remains open.

## 2026-12-15 | Round 12 | Owner confirmed

| Question | Decision |
| --- | --- |
| 56 A | Enter existing notebook debt as an opening balance per customer. Only outstanding utang increases. |
| 57 C | Require a type for manual utang. Route goods through a product sale or Quick Sale. Distinguish opening balances and corrections with a reason. Decision 71 A excludes cash borrowing. |
| 58 A | Apply cash up to the outstanding amount and calculate change for the excess. |
| 59 C | Preserve an incorrect repayment, reverse it and record the correct payment separately. |
| 60 A | Link a return involving utang to the original sale. Reduce the customer's current overall debt first and refund any excess. |

Round 15 resolves cash lending, excess digital repayments and repayment reversal reasons.

## 2026-12-15 | Round 13 | Owner confirmed

| Question | Decision |
| --- | --- |
| 61 B | Record multiple products on one stock purchase screen with optional supplier and payment method selection. Update purchase history, quantities, costs and applicable cash movements together. |
| 62 B | Warn when supplier cost increases. Let the owner keep or change the selling price. Distinguish latest unit cost from moving average cost. |
| 63 B | Preserve total stock value in centavos and distribute rounding differences as units leave stock. |
| 64 C | Mark costs unknown for units sold beyond available stock. Exclude those units from known profit until explicitly resolved. A later purchase alone cannot establish their historical cost. |
| 65 B | Categorize inventory adjustments. Damaged, expired and missing goods reduce stock and operating profit at cost. Personal consumption remains an owner withdrawal. |

Round 15 defines historical cost corrections. The financial treatment of unexplained count differences remains open.

## 2026-12-15 | Round 14 | Owner confirmed

| Question | Decision |
| --- | --- |
| 66 D | Free reports cover the current and previous calendar months. Premium covers all available history. Preserve individual transactions, current inventory and outstanding balances across plans. |
| 67 C | Both plans allow PDF and CSV exports within the same dates as report viewing. |
| 68 B | Free retains the latest successful cloud backup. Premium retains the last 30 daily recovery points alongside the latest cloud data. |
| 69 B | Keep existing premium versions recoverable for 30 days after paid subscription expiry. Without renewal, then apply free retention and preserve local records. |
| 70 D | Permanent deletion is available only for unused products and customers. Archive used records, preserve historical links and allow restoration. Resolve stock or outstanding utang before archiving. |

The 30-day recovery period and seven-day offline access grace serve separate purposes. Treatment of trial-only versions and account closure remain open.

## 2026-12-15 | Round 15 | Owner confirmed

| Question | Decision |
| --- | --- |
| 71 A | Exclude cash lending entirely. Utang covers merchandise credit, opening balances and corrections. |
| 72 B | Record the full GCash or Maya repayment received. Apply up to the outstanding debt and show the excess as a refund owed. The owner refunds externally and records settlement. |
| 73 B | Without an opening count, show signed net cash movement and indicate that starting cash was skipped. |
| 74 B | Allow explicit historical cost corrections on selected transactions. Preserve prior values and correction history. Update affected profit reports. |
| 75 B | Require a predefined reason for financial corrections. Written notes are optional. |

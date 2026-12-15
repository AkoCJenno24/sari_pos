# Sari POS | Product requirements
Owner-approved planning baseline • 15 December 2026 • [Approval and open decisions](OWNER_REVIEW.md)

[Owner decisions](DECISIONS.md) govern agreed behavior. The [business rules](BUSINESS_RULES.md), [roadmap](ROADMAP.md), [backlog](BACKLOG.md), [acceptance criteria](ACCEPTANCE_CRITERIA.md) and [risk register](RISKS.md) describe the proposed delivery plan. The owner approved POS-001 on 15 December 2026. Commercial release remains pending.

## Purpose and audience
One owner runs a Philippine neighborhood sari-sari store on one phone. The owner needs to record small purchases quickly, track daily sales and expenses, collect utang and understand earnings even during connectivity outages. The first three questions the dashboard should answer are how much was sold today, how much customers owe and how much profit can be established from recorded costs.

## Release boundaries
- POS-001 demonstrates a single offline cash sale using fictional data. POS-002 tests durable local sales after owner approval. See [cashier walkthrough](../TASKS.md).
- The internal MVP exercises a complete trading day offline. Prioritize a small, low-end Android phone and validate iOS before broad release. Use Flutter and Dart, then Drift and SQLite from POS-002. Riverpod and GoRouter are preferences. Defer Supabase work until local sale integrity is proven.
- Commercial use begins with online registration. Cloud recovery and premium uploads precede commercial release. English and Filipino are selectable. Completing initial store setup starts a 60-day full-featured trial. Offline expiry of a trial or subscription allows a seven-day grace period.
- Free access covers daily operations, reports and PDF/CSV exports for the current and previous calendar months, and recovery from the latest successful manual cloud backup. Premium adds full reporting history, automatic uploads and the last 30 daily recovery points. Existing premium versions remain recoverable for 30 days after paid expiry. Pricing remains open.
- The owner runs the Android pilot internally using simulated store operations and decides release readiness. Verify iOS before broader mobile availability.

## A store day
1. Open the dashboard. See daily sales, transaction count, profit, expenses, total outstanding utang and low-stock alerts. Show expected drawer cash with an opening count, otherwise signed net cash movement. Offer New Sale, Utang and Expenses. Starting cash and daily reconciliation are optional.
2. Tap New Sale. Add products by favorite, category, name or offline barcode scan. Use Quick Sale for unregistered items. Review quantities on a separate payment screen. Show cash change until the owner chooses the next action.
3. Record cash, GCash or Maya, with optional utang, or charge the entire purchase to a customer. Carry notebook debts into opening balances. Classify manual entries, apply collections to one customer balance and show cash change. Reverse incorrect collections before entering replacements. Keep digital payment verification with the owner.
4. Register goods progressively. Share stock across whole packs and pieces. Receive multiple products on one purchase screen. Warn of supplier cost increases and let the owner choose the selling price. Maintain moving weighted average costs and preserve total pack value. Warn before overselling and flag costs for excess units as unknown. Track categorized inventory losses separately from family consumption.
5. Track operating expenses, owner withdrawals and added capital separately. Review financial activity, void erroneous sales or record full and partial returns. For returns involving utang, show how much reduces the customer's current debt and how much remains to refund.
6. Review sales, profit and loss, payment breakdown, categorized expenses, utang, cash movement, product sales and inventory. Filter by period, generate PDF and CSV offline and share through the phone. Clearly identify gaps in cost data.
7. Check the last successful backup. On a replacement phone sign in online to restore. Show how much activity is still pending where possible.

## Exceptions and financial history
Exclude cash lending. For digital utang overpayments, record the full receipt, amount applied and refund owed. Let the owner mark an external refund settled. Keep these amounts separate in payment and customer history.

Require a predefined correction reason and allow optional notes. Let the owner review and correct historical costs for selected transactions. Retain the original cost status, affected records, reason, timestamp and profit changes. Recalculate affected historical reports without silently changing any other sale.

## Record management
Allow permanent deletion only for unused products and customers. Archive used records after resolving stock or debt. Remove archived entries from active selection, preserve their transaction links and allow restoration. Report limits leave individual records, inventory and outstanding balances accessible.

## Experience and reliability
Use readable peso values, large controls, plain language errors and one-handed checkout. Keep total and change visible with the keyboard open. Language switches should preserve amounts and data. Routine work, including optional PIN or supported biometric unlock, functions offline. Never wait for a network response to confirm a locally saved sale. Test calculations separately from screens.

## Out of scope for the first release
Multiple active phones, employee roles, a web dashboard, measured dispensing, combined cash and wallet payments, wallet balances, direct transfer processing and cash-in or cash-out services. Later phases need separate owner review.

## Proposed evidence for owner review
Record device, language, operating system, task times, errors and owner feedback. Reconcile a fictional trading day before and after restart. Demonstrate recovery on a replacement phone. Track duplicate or missing transactions and unresolved balance discrepancies. The owner decides acceptance. Internal checks alone leave willingness to pay and independent store usability unverified.

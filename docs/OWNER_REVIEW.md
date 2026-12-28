# Sari POS | Owner review

15 December 2026 • Planning baseline approved

## Owner decision
The owner selected Option A and approved the [product requirements](PRD.md) as the planning baseline. The [decision log](DECISIONS.md) records 75 numbered answers and three clarifications. The [roadmap](ROADMAP.md) proposes how to deliver them. The recommendations below remain open for their respective milestones. The owner requested implementation beginning with POS-001. The owner approved POS-001 on 15 December 2026.

The owner approved [Tindahan](UX_DIRECTIONS.md) as the dashboard and checkout design direction. The prototype uses the recommended minimal dashboard for owner review.

## Mobile redesign approval

On 28 December 2026, the owner approved the mobile version reviewed on the itel S688LN. Commit `9889bdf` restores the Dart source from that live debug session. The original workspace at `17ded81` differed in 22 files. The remaining [physical device checks](../TASKS.md#phase-9--consistency-and-device-validation) are tracked separately from design approval.

## What the owner should be able to do
Run one store on one phone, in English or Filipino. Complete sales offline after setup, collect utang, count stock by pack or piece and understand daily cash and profit. Use an internal Android pilot with fictional transactions. Verify iOS before broader mobile availability.

| Stage | Evidence for owner review |
| --- | --- |
| Cash demo | Follow the [cashier script](../TASKS.md) one-handed. Two coffees and one soap total ₱45. Tender ₱100 for ₱55 change. A double tap produces one completion. |
| Durable local sales | Restart, interrupt and retry a sale. Confirm one complete transaction or no changes after failure. |
| Internal MVP | Run a simulated day offline. Reconcile drawer movement, digital receipts, inventory, utang and profit. Review missing costs and correct an error. |
| Commercial readiness | Verify registration, both languages, account recovery, backup retention, trial expiry, subscription access and performance on target phones. |

## Commercial terms
The 60-day trial begins at setup completion. Free users keep daily operations, reports and PDF/CSV exports for this and the previous calendar month, plus manual backup and recovery of the latest successful backup. Premium adds full historical reporting, automatic uploads and 30 daily recovery points. Offline expiry allows seven days of grace. Existing paid backup history remains recoverable for 30 days after subscription expiry. Pricing is undecided.

## Open decisions by milestone
The recommendations below are proposals for review.

| When | Unresolved issue | Recommendation and reason |
| --- | --- | --- |
| Cash demo | Entry screen | Include a minimal demo dashboard with New Sale. This tests the approved navigation without building reports. |
| Before corrections | Voids after collections, reversals after a refund, and cross-day reporting | Keep linked events visible. Preview the resulting debt and refund before confirmation. Date reversals when recorded so previous drawer counts remain explainable. |
| Before inventory reporting | Restocking a deficit, unexplained count differences and damaged returns | Require review of discrepancies. Preserve unknown historical costs and ensure a damaged return affects loss only once. Start with current stock in the inventory report. |
| Before daily reconciliation | Late starting cash entry | Allow the opening amount to be entered later with a reminder to use the amount present before the first transaction. |
| Before account recovery | PIN reset, automatic lock timing, trial-only recovery points and account closure | Test recovery on a replacement phone. Define what stays recoverable and for how long before promising that behavior to users. |
| Before commercial release | Subscription pricing, data handling, receipt requirements and support costs | Measure backup costs and review requirements for live use. Internal validation cannot establish demand or willingness to pay. |

## Supporting documents
[Business rules](BUSINESS_RULES.md) · [Backlog](BACKLOG.md) · [Acceptance criteria](ACCEPTANCE_CRITERIA.md) · [Risks](RISKS.md) · [Status](../STATUS.md)

# Sari POS development roadmap

The owner approved this sequence in round 8B. The checks below are proposed acceptance criteria. See [project status](../STATUS.md) for implementation progress.

| Phase | Milestone | Proposed checks |
| --- | --- | --- |
| 1 | POS-001 offline cash prototype | Complete the cashier script in TASKS.md using fake products without signing in. Obtain owner feedback. |
| 2 | POS-002 local sale integrity | Test restart, rollback and duplicate submission before introducing Supabase. |
| 3 | Core store features | Test products, scanning, inventory, checkout, utang, expenses, reports, optional app locking, voids, returns and financial history against TASKS.md. |
| 4 | Internal offline MVP | Run a simulated trading day on one phone in airplane mode. Restart and reconcile cash, stock and customer balances. |
| 5 | Registration and cloud recovery | Register online once. Verify offline reopening and free manual backup and recovery on a replacement phone. |
| 6 | Premium automatic uploads | Verify offline queuing, safe retries and recovery from a previous version. |
| 7 | Internal Android pilot and commercial release | Owner simulates daily operations on Android. Test both languages, trial expiry, free access and recovery. Verify iOS before broader mobile availability. Owner decides readiness. |
| 8 | Multi-device synchronization | Define and test how simultaneous offline sales and repayments reconcile. |
| 9 | Web owner dashboard | Verify access to the correct store and agreement with synchronized reports. |

## Proposed delivery order within phase 3

| Increment | Backlog IDs | Demonstration |
| --- | --- | --- |
| Sell offline | POS-003–008 | Select language, find products, review a basket and record payment. Populate dashboard totals as each workflow lands. |
| Receive and count | POS-009–010 | Buy boxes, sell units, reconcile cost and explain stock discrepancies. |
| Track money | POS-011–015, POS-033 | Start with notebook balances, collect debts, reconcile refunds and count cash. |
| Correct records | POS-021–023, POS-032, POS-035 | Lock the app, reverse errors with reasons and recover archived records. |
| Explain results | POS-016–020, POS-034 | Reconcile all reports and correct selected historical costs. Test plan limits with simulated access until phase 6. |

Phase 4 uses POS-024, phase 5 uses POS-025–026 and phase 6 uses POS-027–028. POS-029 covers owner validation. POS-030 and POS-031 are future work.

See [DECISIONS.md](DECISIONS.md) for owner choices, [BACKLOG.md](BACKLOG.md) for tasks and [ACCEPTANCE_CRITERIA.md](ACCEPTANCE_CRITERIA.md) for checks. Pricing remains open.

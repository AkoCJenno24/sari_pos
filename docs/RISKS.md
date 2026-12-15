# Sari POS | Risk register
Proposed priorities for owner review. The solo developer verifies mitigations and the owner decides residual business risk.

| Priority | Failure and consequence | Mitigation and evidence |
| --- | --- | --- |
| High | A crash or double tap changes cash twice | Save the entire sale once. Test rapid confirmation, interruption, rollback and restart at POS-002. |
| High | A lost phone removes recent sales or utang | Display the last successful cloud backup. Restore a fictional store on a replacement phone and identify unsaved changes. |
| High | Restoring or retrying uploads duplicates records | Test interrupted transfers, retry and compare transaction IDs and balances. Preserve the last good backup. |
| High | Missing costs or inventory losses misstate earnings | Test partial shortages, explicit historical corrections and a damaged return. Reconcile each unit’s cost once. |
| High | A settled refund is paid twice or a reversal recreates debt incorrectly | Link settlement to its receipt, test duplicate confirmation and define the treatment of reversals after settlement before enabling that case. |
| High | A skipped opening count produces a misleading drawer target | Test missing, zero and positive opening counts independently. Show signed movement when missing. |
| High | Trial expiry interrupts checkout or blocks records | Test seven-day offline grace, expiry during a sale, collection of older debts and recovery as a free user. |
| High | Accidental disclosure of customer debts | Minimize customer fields, test account isolation, locking and report sharing. Review privacy, recordkeeping and live-use requirements before external use. |
| High | A recorded wallet payment was never received | Require independent confirmation in the cashier flow. Verify no message implies provider verification. |
| Medium | Small displays or long Filipino labels obscure payment amounts | Test both languages with keyboard open on a low-end Android device. Retain search if camera access fails. |
| Medium | Internal tests miss store habits and pricing resistance | Record which assumptions remain untested. Avoid using internal testing as evidence of willingness to pay. |
| Medium | Cloud costs exceed plan revenue | Measure backup size, version count and upload traffic before choosing limits and pricing. |
| Medium | Offline phones sell the same last item | Retain single-device scope until reconciliation rules and simultaneous offline transaction tests exist. |

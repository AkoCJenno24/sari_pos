# Sari POS | Business rules
Working draft based on [owner decisions](DECISIONS.md). All examples use fictional transactions.

## Sale and payment
Store money in integer centavos. Use whole pack or piece quantities. Preserve the price, cost status and conversion used at sale time. For an ordinary sale, sum quantity times unit price across lines. For full cash payment subtract the total from cash tendered. Reject a short payment unless the owner explicitly chooses utang for the difference.

One immediate method per sale is allowed. Record cash applied after change, or the amount received via GCash or Maya. Digital references are optional. The app records the owner's confirmation. Wallet transfers and refunds happen outside the app.

## Utang
New debt equals the sale amount less the payment applied now. Full utang has zero paid now. Add new debt to the selected customer's running balance. Warn above an optional limit and permit an override. Subtract repayments from the balance without assigning payments to invoices. Keep dated activity without due dates. Count sale revenue and known gross profit at checkout only.

### Manual entries and corrections
Require an entry type. Opening balances bring notebook debt into the running balance without changing sales, profit, cash or stock. Record merchandise through a product sale or Quick Sale exactly once. A balance correction records a reason and adjusts debt. Exclude cash loans.

Apply the smaller of cash tendered and debt owed. Return the excess as change. Only the amount applied enters drawer receipts. To correct a repayment, retain the original, restore the amount applied to debt and reverse its recorded receipt once. Enter the replacement separately. A wallet reversal has no drawer effect.

### Digital repayment excess
Record the full confirmed GCash or Maya receipt. Apply the lesser of the receipt and outstanding debt. Record any excess as a refund owed to this customer, linked to the receipt. Keep sales, profit and cash unchanged. A refund owed cannot be spent as store credit. The owner transfers the money independently and marks settlement once. Preserve the gross receipt, applied amount, excess and settlement separately so reconciliation can explain the net digital movement.

### Returns involving utang
Keep the return linked to the original sale. Apply the smaller of the accepted return value and the customer's current total outstanding balance. The remaining return value is the refund owed. Apply this rule even after partial repayments. With zero debt, the entire return value is due back. Only an actual cash refund reduces the drawer. The settlement split does not change the merchandise value returned.

## Stock and cost
For tracked items, convert packs to pieces at the configured ratio. One box of 24 and two loose units reduce stock by 26. Alert on insufficient stock and permit correction, explicit override or cancellation. Untracked products have no stock shortage check.

For nonnegative stock with known costs, divide remaining inventory value plus purchase cost by remaining units plus received units. Example: four units at ₱10 plus six at ₱15 yield ₱130 over ten units, or ₱13 per unit. Track unknown costs explicitly. Never treat missing costs as zero.

### Purchases, rounding and losses
- Record supplier if supplied, product lines, quantity, unit, purchase cost and payment method. Saving a purchase increases tracked quantities and updates purchase history and cost. Only payment from drawer cash lowers drawer cash. Buying stock creates neither sales nor an immediate operating expense.
- Compare purchase costs on the same unit basis. When cost rises, show previous and new purchase cost and current selling price. Only the owner's explicit price change affects future sales. Keep the latest purchase cost separate from the moving average.
- Allocate whole centavos as stock leaves. With no other movements, allocated cost plus remaining stock value must always equal the original purchase value. For a ₱100 pack of 12, eight units at ₱8.33 and four at ₱8.34 exhaust exactly ₱100. The example does not prescribe allocation order.
- If only part of a sale exceeds available stock, preserve known costs on covered units. Include all units in sales. Show the revenue from excess units as missing cost and exclude those units from known profit. Restocking alone never fills in their historical costs.
- For damage, expiry or missing goods, remove units and recognize the inventory loss once at allocated cost. No cash changes hands. Record the reason and quantity. Classify personal use separately as a withdrawal.

## Financial corrections
Require a predefined reason before committing a void, repayment reversal, expense correction, customer balance adjustment, historical cost correction or stock adjustment. Notes are optional. Store the reason with the event and retain the original record.

For a historical cost correction, preview only the selected transactions. Record affected IDs, original cost or unknown status, new cost, previous and revised profit, correction time and reason. Update the affected sales periods and their missing-cost totals. Leave sale prices, payments, quantities and unrelated transactions unchanged. A catalog edit or later purchase cannot trigger this correction.

## Daily figures
- Group transactions by calendar day. Skipping reconciliation cannot block sales.
- Without opening cash, label the signed daily change as net cash movement and show that starting cash was skipped. Do not infer a drawer balance. An explicit zero opening count is valid and distinct from a skipped count.
- Cash movement includes net cash sales, cash repayments and added cash, less cash expenses, stock purchases paid in cash, cash withdrawals and cash refunds. With an opening count, add this movement to opening cash. Digital entries have no drawer effect.
- Personal consumption removes inventory at cost as a withdrawal in kind. It creates no sale or cash receipt. Capital and withdrawals do not affect operating profit.
- For fully costed sales, gross profit equals sales less cost of goods sold. Deduct operating expenses and inventory losses once each for operating profit. With missing costs, show known gross profit and the sales value affected. Keep the incomplete status visible.
- Void an incorrect sale, keep its history and record the replacement separately. Link returns to original items. Record quantity, reason and whether goods are sellable. Avoid reversing a payment or stock movement twice.

## Trial and plan access
Start the 60-day trial once, at initial store setup completion. Registration alone does not start it. A first sale is unnecessary. If a trial or paid subscription expires offline, keep premium access for up to seven days pending verification. On reconnection apply the verified plan. Without renewal, return to free access when the grace period ends.

Free daily operations include checkout, product and customer records and utang collection without subscription-based count caps. Preserve manual cloud backup and recovery. Restrict historical report access separately from current balances. A report visibility limit is not a data deletion schedule.

## Reports, backups and archiving
- Free reports start on the first day of the previous calendar month and include the current month to date. Use the same boundaries for preset filters, custom ranges, PDF and CSV. Premium users can report on all available history. Preserve access to older transactions and balance details.
- Keep the latest successful cloud backup on free accounts. A failed attempt never replaces it. For premium, keep the latest cloud state and the 30 most recent daily recovery points. Uploading several transactions in a day does not consume several daily versions.
- Allow recovery from existing premium versions for 30 days after paid expiry. Then retain only the latest successful backup if the owner has not renewed. The transition preserves local records. Track this window separately from the seven-day offline grace for premium features.
- Check usage across historical transactions before offering permanent deletion. Resolve remaining stock or debt first. Archive previously used products and customers, hide them from normal selection and preserve their history. Restoring an archive entry must not recreate transactions.

## Owner decisions still needed
- Voids after collections, repayment reversals after refund settlement and the date used in reversal reports.
- Valuing remaining stock after clearing a deficit, unexplained count discrepancies and avoiding duplicate losses on damaged returns.
- Historical inventory reports, late entry of opening cash and report export timing.
- Subscription price, recovery points after a trial without a paid subscription, account closure and PIN recovery.

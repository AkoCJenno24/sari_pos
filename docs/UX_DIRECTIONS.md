# Sari POS mobile design review

15 December 2026 · Owner approved Tindahan for the dashboard and checkout

Use **Tindahan** for the one-handed trial. Its sale button sits above the bottom tabs, the product itself is the tap target, and the amount due sits beside the change. Daily ledger and Big buttons remain reference alternatives.

The dashboard illustrates the [approved store day](PRD.md). Its figures are a fixed fictional example, independent of checkout. The proposed [POS-001 walkthrough](../TASKS.md) needs only a demo label, language control and New Sale on the home screen. Defer financial summaries until reliable local records exist. This review does not authorize implementation.

## Three directions

| Direction | Dashboard | Product selection and payment | Trade-off |
| --- | --- | --- | --- |
| Tindahan | Illustrated sales banner, four labeled figures, stock warning, bottom sale button | Tap illustrated tiles repeatedly. Quantity badges count pieces. Total and change sit just above cash entry. | Easy recognition. Removing a piece needs the review screen. |
| Daily ledger | Ruled rows align pesos along the right edge. Sales lead the page. | Adjust quantities directly with minus and plus. Read the received amount first, then compare total and change above the keypad. | Corrections are easy. The smaller plus target needs more precise taps. |
| Big buttons | Yellow New Sale under today's sales, then Utang and Expenses shortcuts | Large text tiles and a fixed total and change strip at the top keep amounts in one place as the cart grows. | The action stands out but sits further from the thumb. Test reach on tall phones. |

## Navigation

Open on **Home / Simula**. Keep four labeled bottom destinations on the main screens. Tap a figure to see the records behind it. The review shows sample summaries only.

- **Home / Simula** → New Sale, Utang, Expenses, cash drawer and stock alerts. Utang opens customer balances and collection. Expenses opens today's list and Add Expense.
- **Stock / Paninda** → products, purchases, stock counts, losses and low stock. The alert opens a filtered list.
- **Reports / Ulat** → sales, profit and loss, payment breakdown, expenses, utang, cash movement, product sales and inventory. Preserve the selected period when drilling down.
- **More / Iba pa** → transaction history and corrections, cash drawer and optional reconciliation, owner movements, backup status, settings and language.

Hide tabs during a sale. Back from payment returns to selection with quantities intact and clears the tender so a changed cart requires fresh payment input. For the app, propose a discard prompt only when leaving a nonempty selection. The mockup returns directly home. Keep the current sale intact across language changes.

At launch, open selection on favorites. Put search and offline scanning above the grid, with categories and Quick Sale reachable without opening More. Quick Sale requires a selling price. Name and cost are optional. Keep payment review separate. Default to cash and expose GCash, Maya and explicit utang when those milestones arrive. Ask the owner to verify wallet receipt. Never combine cash and a wallet.

## Cash checkout

With products visible, exact cash takes **seven taps** from Home. Tap New Sale, Coffee twice, Soap once, Review & Pay, Exact Amount and Confirm cash. Entering 100 instead takes nine taps. Use New Sale on the completion screen to start again. No extra success dismissal, tender picker or denomination buttons.

| Component | Behavior |
| --- | --- |
| Product tile or row | Name, unit price and selected quantity. Add one whole piece per tap. Keep order stable after each tap. |
| Cart footer | Show piece count and total. Disable Review & Pay when empty. |
| Review row | Show quantity and unit price. Minus at one removes the line. Removing the last item returns to selection. Only the item list scrolls. |
| Cash keypad | Show immediately. Exact Amount fills the total. The next digit replaces it. Keep Delete available. Use integer centavos and format peso results with two decimal places. |
| Change strip | Blank tender shows a dash. For ₱40 against ₱45 show **Short ₱5.00 / Kulang ₱5.00** and disable confirmation. Show **Change / Sukli** for zero or positive change. |
| Validation | Exclude signs and letters from the keypad. Reject invalid, negative or blank input and extra decimals on every input path. Explain how to correct the value beside the amount. |
| Completion | Accept one confirmation. Keep change largest, with total and received below. No timeout. New Sale clears quantities and cash. Back to Dashboard returns home. |

## Visual system

| Direction | Main colors in light mode | Type and shape |
| --- | --- | --- |
| Tindahan | Deep teal #006354, mint #DAF4E7, gold #FFDA72 | System sans, 16 dp corners, simple line icons with labels |
| Daily ledger | Ink blue #204898, paper #FFFDF6, rule #B9CAE0 | Georgia-style serif for titles and lead figure only, system sans for controls, 4 dp corners |
| Big buttons | Purple #502581, yellow #FFDC59, lilac #E9DEFB | Bold system sans, 20 dp corners, dark outline on primary action |

Use Roboto on Android and the iOS system font on iPhone. Prefer tabular digits with a clear ₱ glyph. Start at 14 sp for supporting text, 16 sp for body, 18–20 sp for actions, 20–26 sp for payment amounts and 32–42 sp for lead figures. Use a 4 dp spacing unit, 8 dp gaps and 12–16 dp page margins. Reserve dark red #A82817 on pale surfaces for errors and amber for warnings. Include a label or symbol with every status.

**Dashboard safeguards.** The example assumes ₱500 opening cash, ₱1,200 cash sales, ₱100 collections and ₱150 cash expenses, giving ₱1,650 expected cash. Without a count, show **Cash movement / Galaw ng cash +₱1,150.00**. An explicit zero counts as an opening amount. Keep outstanding utang across all dates. If costs are incomplete, show known gross profit and the amount of sales missing costs together. Never count collections as new sales.

**Accessibility.** Use at least 48 × 48 dp touch areas and respect device safe areas. Target 4.5 to 1 contrast for normal text and 3 to 1 for large text and essential controls. Allow labels to wrap. At larger text sizes, switch summary cards to rows and stack long amounts without truncating centavos. Announce product, quantity and updated total after a tap. Give each stepper a product-specific accessible name. Announce shortfalls and change without moving focus. Keep the receipt visible until the cashier acts.

**Language.** Offer English and Filipino by name. Translate interface labels immediately. Keep owner-entered product names unchanged in the app. The review uses bilingual sample product names. Check terms such as “Kabuuang tubo” with the owner to ensure gross profit is understood as profit before expenses.

## Owner trial

Test Tindahan one-handed. Ask the cashier to start a sale, correct one coffee, try ₱40, then tender ₱100 and say the change aloud. Switch languages mid-sale. Repeat with ₱45.50. Record phone, OS, language, elapsed time, missed taps, reach problems and any scrolling needed to see change. Test whether the cashier can find outstanding utang when the full dashboard is available.

Physical Android and iOS trials, large system text, TalkBack, VoiceOver, outdoor readability, offline restart and durable duplicate protection remain unverified. The design review uses simulated cash only.

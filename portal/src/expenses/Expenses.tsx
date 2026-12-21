import { NoMatches } from "@/components/NoMatches";
import { useState } from "react";
import {
  Plus,
  ReceiptText,
  Wallet,
  Smartphone,
  ListChecks,
  ChevronRight,
  Search,
  ShoppingBag,
  Truck,
  Zap,
  House,
  Flame,
  Ellipsis,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
} from "@/components/ui/sheet";
import { toast } from "sonner";
import { businessDate, dateLabel, pesos } from "../dashboard/data";
import { parseAmount } from "../products/catalog";
import {
  categories,
  methods,
  reasons,
  addExpense,
  correctExpense,
  summary,
  type Expense,
} from "./records";

const icons = {
  Utilities: Zap,
  Transport: Truck,
  Supplies: ShoppingBag,
  Rent: House,
  "Ice / Gas": Flame,
  Other: Ellipsis,
};
const primary = "h-11 bg-emerald-700 text-white hover:bg-emerald-800";
const selectStyle =
  "h-11 min-w-0 rounded-lg border bg-background px-3 text-sm shadow-xs";
const choice =
  "h-11 aria-pressed:bg-emerald-50 aria-pressed:border-emerald-700 aria-pressed:text-emerald-800 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200";
const day = (at: number) => businessDate(new Date(at));
const stamp = (at: number) =>
  new Date(at).toLocaleString("en-PH", {
    timeZone: "Asia/Manila",
    dateStyle: "medium",
    timeStyle: "short",
  });
type Props = { records: Expense[]; commit: (next: Expense[]) => void };
export default function Expenses({ records, commit }: Props) {
  const [now, setNow] = useState(Date.now);
  const [period, setPeriod] = useState("This month");
  const [expanded, setExpanded] = useState(false);
  const [query, search] = useState("");
  const [category, filter] = useState("");
  const [method, payment] = useState("");
  const [panel, open] = useState<Expense | "new" | null>(null);
  const today = day(now);
  const range = records.filter(
    (r) =>
      period === "All dates" ||
      day(r.at).startsWith(period === "Today" ? today : today.slice(0, 7)),
  );
  const { total, cash, digital, count, breakdown } = summary(range);
  const rows = range.filter(
    (r) =>
      (!category || category === r.category) &&
      (!method || method === r.method) &&
      [
        r.category,
        r.notes,
        "#" + r.id,
        r.correction?.reason,
        r.correction?.notes,
      ]
        .join(" ")
        .toLowerCase()
        .includes(query.trim().toLowerCase()),
  );
  const cards = [
    ["Total expenses", pesos(total), ReceiptText, "bg-amber-50 text-amber-700"],
    ["Cash paid", pesos(cash), Wallet, "bg-emerald-50 text-emerald-700"],
    ["GCash & Maya", pesos(digital), Smartphone, "bg-blue-50 text-blue-700"],
    ["Active entries", count, ListChecks, "bg-violet-50 text-violet-700"],
  ] as const;
  function reset() {
    filter("");
    payment("");
    search("");
  }
  function show(entry: Expense | "new") {
    setNow(Date.now());
    open(entry);
  }
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Expenses
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Track store spending. Sample changes reset on refresh.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <select
            aria-label="Expense period"
            className={selectStyle + " max-sm:px-1"}
            value={period}
            onChange={(e) => {
              setPeriod(e.target.value);
              reset();
            }}
          >
            {["Today", "This month", "All dates"].map((p) => (
              <option key={p}>{p}</option>
            ))}
          </select>
          <Button className={primary} onClick={() => show("new")}>
            <Plus />
            Add expense
          </Button>
        </div>
      </div>
      <div className="grid grid-cols-2 gap-3 xl:grid-cols-4">
        {cards.map(([label, value, Icon, color]) => (
          <div
            className="rounded-xl border bg-card p-3 shadow-xs sm:p-5"
            key={label}
          >
            <div className="flex min-h-10 items-center justify-between gap-1 text-xs font-medium text-muted-foreground sm:text-sm">
              {label}
              <span
                className={
                  "grid size-7 shrink-0 place-items-center rounded-lg " + color
                }
              >
                <Icon className="size-4" />
              </span>
            </div>
            <p className="mt-2 text-lg font-semibold tracking-tight wrap-anywhere sm:text-2xl">
              {value}
            </p>
          </div>
        ))}
      </div>
      <div className="grid items-start gap-5 xl:grid-cols-[minmax(0,1fr)_300px]">
        <section
          id="expense-list"
          className="scroll-mt-20 min-w-0 rounded-xl border bg-card text-sm shadow-xs"
        >
          <div className="grid gap-3 p-3 sm:p-5">
            <div className="flex items-center justify-between">
              <h2 className="text-base font-semibold">Expense history</h2>
              <span className="text-xs text-muted-foreground">
                {rows.length} of {range.length}
              </span>
            </div>
            <div className="grid grid-cols-2 gap-2 lg:grid-cols-[1fr_auto_auto]">
              <div className="relative col-span-2 lg:col-span-1">
                <Search className="absolute top-3.5 left-3 size-4 text-muted-foreground" />
                <Input
                  type="search"
                  aria-label="Search expenses"
                  value={query}
                  onChange={(e) => search(e.target.value)}
                  placeholder="Search expenses"
                  className="h-11 pl-9"
                />
              </div>
              <select
                aria-label="Filter category"
                value={category}
                onChange={(e) => filter(e.target.value)}
                className={selectStyle + " max-sm:px-1"}
              >
                <option value="">All categories</option>
                {categories.map((c) => (
                  <option key={c}>{c}</option>
                ))}
              </select>
              <select
                aria-label="Filter payment"
                value={method}
                onChange={(e) => payment(e.target.value)}
                className={selectStyle + " max-sm:px-1"}
              >
                <option value="">All methods</option>
                {methods.map((m) => (
                  <option key={m}>{m}</option>
                ))}
              </select>
            </div>
          </div>
          {rows.map((r) => {
            const Icon = icons[r.category];
            return (
              <button
                className="flex w-full items-center gap-2 border-t p-3 text-left hover:bg-muted/40 sm:gap-4 sm:px-5 sm:py-4"
                key={r.id}
                onClick={() => show(r)}
              >
                <span className="hidden size-10 shrink-0 place-items-center rounded-xl bg-emerald-50 text-emerald-800 min-[360px]:grid">
                  <Icon className="size-5" />
                </span>
                <span className="grid min-w-0 flex-1 gap-1">
                  <span className="font-medium">{r.category}</span>
                  <span className="truncate text-xs text-muted-foreground">
                    {dateLabel(day(r.at))} · {r.notes || "#" + r.id}
                  </span>
                </span>
                <span className="hidden rounded-full bg-muted px-2 py-1 text-xs sm:block">
                  {r.method}
                </span>
                <span className="grid max-w-[48%] gap-1 text-right sm:w-32">
                  <span
                    className={
                      "font-semibold wrap-anywhere " +
                      (r.correction ? "text-muted-foreground line-through" : "")
                    }
                  >
                    {pesos(r.amount)}
                  </span>
                  {r.correction ? (
                    <span className="text-xs text-amber-800">Corrected</span>
                  ) : (
                    <span className="text-xs text-muted-foreground sm:hidden">
                      {r.method}
                    </span>
                  )}
                </span>
                <ChevronRight className="size-4 shrink-0 text-muted-foreground" />
              </button>
            );
          })}
          {!rows.length && <NoMatches items="expenses" reset={reset} />}
        </section>
        <aside className="rounded-xl border bg-card px-4 py-1 text-sm shadow-xs max-xl:order-first xl:p-5">
          <h2 className="hidden text-base font-semibold xl:block">
            Spending by category
          </h2>
          <button
            className="flex h-11 w-full items-center justify-between font-semibold xl:hidden"
            aria-expanded={expanded}
            aria-controls="category-chart"
            onClick={() => setExpanded(!expanded)}
          >
            Spending by category
            <ChevronRight
              className={expanded ? "size-4 rotate-90" : "size-4"}
            />
          </button>
          <div
            id="category-chart"
            className={expanded ? "" : "hidden xl:block"}
          >
            <p className="mt-1 mb-4 text-xs text-muted-foreground">
              {period} · Excludes corrected entries
            </p>
            {breakdown.map((b) => (
              <button
                key={b.category}
                aria-pressed={category === b.category}
                className="grid w-full gap-2 rounded-lg py-3 text-left hover:bg-muted/40 aria-pressed:text-emerald-700"
                onClick={() => {
                  search("");
                  payment("");
                  filter(category === b.category ? "" : b.category);
                  document
                    .getElementById("expense-list")
                    ?.scrollIntoView({ block: "start" });
                }}
              >
                <span className="flex flex-wrap justify-between gap-1">
                  {b.category}
                  <strong>{pesos(b.amount)}</strong>
                </span>
                <span className="h-2 overflow-hidden rounded-full bg-muted">
                  <span
                    className="block h-full rounded-full bg-emerald-600"
                    style={{ width: (b.amount / total) * 100 + "%" }}
                  />
                </span>
              </button>
            ))}
            {!total && <p>No active expenses.</p>}
          </div>
        </aside>
      </div>
      {panel && (
        <ExpenseSheet
          records={records}
          entry={panel === "new" ? undefined : panel}
          now={now}
          close={() => open(null)}
          commit={(next) => {
            commit(next);
            setNow(Date.now());
            reset();
            open(null);
          }}
        />
      )}
    </>
  );
}

function ExpenseSheet({
  entry,
  now,
  close,
  records,
  commit,
}: Props & { entry?: Expense; now: number; close: () => void }) {
  const [mode, setMode] = useState<"new" | "details" | "correct">(
    entry ? "details" : "new",
  );
  const [raw, enter] = useState(entry ? (entry.amount / 100).toFixed(2) : "");
  const [category, select] = useState<Expense["category"] | "">(
    entry?.category ?? "",
  );
  const [method, choose] = useState<Expense["method"]>(entry?.method ?? "Cash");
  const [notes, write] = useState(entry?.notes ?? "");
  const [reason, pick] = useState<(typeof reasons)[number] | "">("");
  const [comment, explain] = useState("");
  const [error, report] = useState("");
  const correction = entry?.correction;
  const amount = parseAmount(raw);
  return (
    <Sheet
      open
      onOpenChange={(v) => {
        if (!v) close();
      }}
    >
      <SheetContent className="overflow-y-auto p-5 tabular-nums data-[side=right]:w-full data-[side=right]:sm:max-w-md">
        <SheetHeader className="p-0 pr-8">
          <SheetTitle className="text-xl">
            {mode === "new"
              ? "Add expense"
              : mode === "correct"
                ? "Correct expense"
                : "Expense #" + entry?.id}
          </SheetTitle>
          <SheetDescription>
            {stamp(mode === "new" ? now : entry!.at)} · Manila
          </SheetDescription>
        </SheetHeader>
        {entry && mode !== "new" && (
          <div className="grid gap-2 rounded-xl bg-muted/60 p-4">
            <p>
              {entry.category} · {entry.method}
            </p>
            <strong className="text-2xl wrap-anywhere">
              {pesos(entry.amount)}
            </strong>
            <p className="wrap-anywhere">{entry.notes || "No notes"}</p>
          </div>
        )}
        {mode === "details" ? (
          correction ? (
            <>
              <div className="rounded-xl bg-amber-50 p-4 text-amber-950">
                <strong>Corrected · {correction.reason}</strong>
                <p>{stamp(correction.at)} · Manila</p>
                <p className="wrap-anywhere">{correction.notes}</p>
              </div>
              <Button className={primary} onClick={() => setMode("new")}>
                Add similar expense
              </Button>
            </>
          ) : (
            <Button
              className="h-11"
              variant="outline"
              onClick={() => setMode("correct")}
            >
              Correct expense
            </Button>
          )
        ) : (
          <form
            className="grid gap-5"
            onSubmit={(e) => {
              e.preventDefault();
              try {
                const next =
                  mode === "new"
                    ? addExpense(
                        records,
                        raw,
                        category,
                        method,
                        notes,
                        Date.now(),
                      )
                    : correctExpense(
                        records,
                        entry!.id,
                        reason,
                        comment,
                        Date.now(),
                      );
                commit(next);
                toast.success(
                  mode === "new"
                    ? "Expense recorded"
                    : "Expense reversed. Original kept in history.",
                );
              } catch {
                report("Check the amount, category or correction reason.");
              }
            }}
          >
            {mode === "new" ? (
              <>
                <label>
                  Amount (₱)
                  <Input
                    className="mt-2 h-12"
                    placeholder="0.00"
                    inputMode="decimal"
                    required
                    aria-invalid={!!raw && !amount}
                    aria-describedby={
                      raw && !amount ? "expense-error" : undefined
                    }
                    value={raw}
                    onChange={(e) => enter(e.target.value)}
                  />
                </label>
                {raw && !amount && (
                  <p
                    id="expense-error"
                    role="alert"
                    className="text-destructive"
                  >
                    Enter a positive amount with up to two decimal places.
                  </p>
                )}
                <fieldset>
                  <legend className="mb-2">Category</legend>
                  <div className="grid grid-cols-2 gap-2">
                    {categories.map((c) => {
                      const Icon = icons[c];
                      return (
                        <Button
                          key={c}
                          type="button"
                          variant="outline"
                          className={choice}
                          aria-pressed={category === c}
                          onClick={() => select(c)}
                        >
                          <Icon />
                          {c}
                        </Button>
                      );
                    })}
                  </div>
                </fieldset>
                <fieldset>
                  <legend className="mb-2">Paid with</legend>
                  <div className="grid grid-cols-3 gap-2">
                    {methods.map((m) => (
                      <Button
                        key={m}
                        type="button"
                        variant="outline"
                        aria-pressed={method === m}
                        className={choice}
                        onClick={() => choose(m)}
                      >
                        {m}
                      </Button>
                    ))}
                  </div>
                </fieldset>
                <label>
                  Notes (optional)
                  <Input
                    className="mt-2 h-11"
                    placeholder="e.g. Paper bags"
                    value={notes}
                    onChange={(e) => write(e.target.value)}
                  />
                </label>
                <p className="text-muted-foreground">
                  {method === "Cash"
                    ? "Cash expenses reduce drawer cash."
                    : "Drawer cash stays unchanged."}{" "}
                  Use sample data only.
                </p>
              </>
            ) : (
              <>
                <p>
                  This reverses the expense and keeps the original in history.
                  You can enter a replacement separately.
                </p>
                <fieldset>
                  <legend className="mb-2">Reason for correction</legend>
                  <div className="grid gap-2">
                    {reasons.map((r) => (
                      <Button
                        key={r}
                        type="button"
                        variant="outline"
                        className={choice}
                        aria-pressed={reason === r}
                        onClick={() => pick(r)}
                      >
                        {r}
                      </Button>
                    ))}
                  </div>
                </fieldset>
                <label>
                  Correction notes (optional)
                  <Input
                    className="mt-2 h-11"
                    value={comment}
                    onChange={(e) => explain(e.target.value)}
                  />
                </label>
              </>
            )}
            {error && (
              <p role="alert" className="text-destructive">
                {error}
              </p>
            )}
            <Button
              type="submit"
              className={primary}
              disabled={mode === "new" ? !amount || !category : !reason}
            >
              {mode === "new" ? "Save expense" : "Confirm correction"}
            </Button>
            <Button
              type="button"
              variant="outline"
              className="h-11"
              onClick={close}
            >
              Cancel
            </Button>
          </form>
        )}
      </SheetContent>
    </Sheet>
  );
}

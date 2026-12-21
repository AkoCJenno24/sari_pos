import { NoMatches } from "@/components/NoMatches";
import { useState, useMemo } from "react";
import {
  ReceiptText,
  Undo2,
  Ban,
  Wallet,
  Search,
  ChevronRight,
  ChevronLeft,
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
import { methods, pesos, dateLabel, type Period } from "../dashboard/data";
import {
  historyRows,
  totals,
  time,
  gross,
  statuses,
  type Receipt,
} from "./history";

const field =
  "min-w-0 h-11 rounded-lg border bg-background px-1 text-sm shadow-xs sm:px-3";
const colors = {
  Paid: "bg-emerald-50 text-emerald-800",
  "On credit": "bg-amber-50 text-amber-800",
  Voided: "bg-red-50 text-red-800",
  Returned: "bg-violet-50 text-violet-800",
  "Partial return": "bg-blue-50 text-blue-800",
};
function Status({ status }: { status: Receipt["status"] }) {
  return (
    <span
      className={
        "w-fit rounded-full px-2 py-1 text-xs font-medium " + colors[status]
      }
    >
      {status}
    </span>
  );
}
const size = 12;
export default function Sales({
  snapshot,
  period,
}: {
  snapshot: number;
  period: Period;
}) {
  const [days, setDays] = useState<number>(period);
  const [query, search] = useState("");
  const [method, payment] = useState("");
  const [status, filter] = useState("");
  const [page, setPage] = useState(0);
  const [selected, select] = useState<Receipt | null>(null);
  const all = useMemo(() => historyRows(snapshot, days), [snapshot, days]);
  const q = query.trim().toLowerCase();
  const rows = all.filter(
    (r) =>
      (!method || method === r.method) &&
      (!status || status === r.status) &&
      (("#" + r.receipt).includes(q) ||
        r.items.some((item) => item.name.toLowerCase().includes(q))),
  );
  const { original, refunds, voids, net } = totals(rows);
  const cards = [
    ["Net sales", net, Wallet, "bg-emerald-50 text-emerald-700"],
    ["Original sales", original, ReceiptText, "bg-blue-50 text-blue-700"],
    ["Returns", refunds, Undo2, "bg-violet-50 text-violet-700"],
    ["Voids", voids, Ban, "bg-red-50 text-red-700"],
  ] as const;
  function reset() {
    search("");
    payment("");
    filter("");
    setPage(0);
  }
  function move(next: number) {
    setPage(next);
    document.getElementById("sales-list")?.scrollIntoView({ block: "start" });
  }
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Sales
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Review receipts, returns and voids in Manila time.
          </p>
        </div>
        <select
          className={field}
          aria-label="Sales period"
          value={days}
          onChange={(e) => {
            setDays(Number(e.target.value));
            setPage(0);
          }}
        >
          {[1, 7, 30, 60].map((d) => (
            <option key={d} value={d}>
              {d === 1 ? "Today" : "Last " + d + " days"}
            </option>
          ))}
        </select>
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
              {pesos(value)}
            </p>
          </div>
        ))}
      </div>
      <section
        id="sales-list"
        className="min-w-0 scroll-mt-20 rounded-xl border bg-card text-sm shadow-xs"
      >
        <div className="grid gap-3 p-3 sm:p-5">
          <div className="flex flex-wrap items-center justify-between gap-1">
            <h2 className="text-base font-semibold">Transaction history</h2>
            <span className="text-xs text-muted-foreground">
              {rows.length} of {all.length} receipts
            </span>
          </div>
          <div className="grid grid-cols-2 gap-2 lg:grid-cols-[1fr_auto_auto]">
            <div className="relative col-span-2 lg:col-span-1">
              <Search className="absolute top-3.5 left-3 size-4 text-muted-foreground" />
              <Input
                type="search"
                aria-label="Search receipts"
                placeholder="Receipt # or product"
                className="h-11 pl-9"
                value={query}
                onChange={(e) => {
                  search(e.target.value);
                  setPage(0);
                }}
              />
            </div>
            <select
              className={field}
              value={method}
              aria-label="Payment method"
              onChange={(e) => {
                payment(e.target.value);
                setPage(0);
              }}
            >
              <option value="">All payments</option>
              {methods.map((m) => (
                <option key={m}>{m}</option>
              ))}
            </select>
            <select
              className={field}
              value={status}
              aria-label="Sale status"
              onChange={(e) => {
                filter(e.target.value);
                setPage(0);
              }}
            >
              <option value="">All statuses</option>
              {statuses.map((s) => (
                <option key={s}>{s}</option>
              ))}
            </select>
          </div>
        </div>
        <div className="hidden grid-cols-[1fr_1.3fr_1fr_1.2fr_1fr_16px] gap-3 border-t bg-muted/50 px-5 py-3 text-xs font-medium text-muted-foreground lg:grid">
          <span>Receipt</span>
          <span>Date & time</span>
          <span>Payment</span>
          <span>Status</span>
          <span className="text-right">Net amount</span>
        </div>
        {rows.slice(page * size, (page + 1) * size).map((r) => (
          <button
            key={r.receipt}
            onClick={() => select(r)}
            className="grid w-full grid-cols-[1fr_auto] items-center gap-2 border-t p-3 text-left hover:bg-muted/40 sm:px-5 lg:grid-cols-[1fr_1.3fr_1fr_1.2fr_1fr_16px] lg:gap-3 lg:py-4"
          >
            <span className="font-semibold">
              #{r.receipt}
              <span className="ml-2 text-xs font-normal text-muted-foreground lg:hidden">
                {r.method}
              </span>
            </span>
            <span className="row-start-2 text-xs text-muted-foreground lg:row-auto lg:text-sm">
              {dateLabel(r.date)} · {time(r.minute)}
            </span>
            <span className="hidden lg:block">{r.method}</span>
            <span className="row-start-2 justify-self-end lg:row-auto lg:justify-self-start">
              <Status status={r.status} />
            </span>
            <span className="text-right font-semibold">
              {pesos(r.net)}
              {r.adjustments.length > 0 && (
                <span className="block text-xs font-normal text-muted-foreground line-through">
                  {pesos(gross(r))}
                </span>
              )}
            </span>
            <ChevronRight className="hidden size-4 text-muted-foreground lg:block" />
          </button>
        ))}
        {!rows.length ? (
          <NoMatches items="receipts" reset={reset} />
        ) : (
          <div className="flex items-center justify-between gap-2 border-t p-3 sm:px-5">
            <span className="text-xs text-muted-foreground">
              Page {page + 1} of {Math.ceil(rows.length / size)}
            </span>
            <div className="flex gap-2">
              <Button
                variant="outline"
                className="size-11"
                aria-label="Previous page"
                disabled={!page}
                onClick={() => move(page - 1)}
              >
                <ChevronLeft />
              </Button>
              <Button
                variant="outline"
                className="size-11"
                aria-label="Next page"
                disabled={(page + 1) * size >= rows.length}
                onClick={() => move(page + 1)}
              >
                <ChevronRight />
              </Button>
            </div>
          </div>
        )}
      </section>
      <Sheet
        open={!!selected}
        onOpenChange={(v) => {
          if (!v) select(null);
        }}
      >
        <SheetContent className="overflow-y-auto p-5 tabular-nums data-[side=right]:w-full data-[side=right]:sm:max-w-md">
          {selected && <ReceiptDetails row={selected} />}
        </SheetContent>
      </Sheet>
    </>
  );
}

function ReceiptDetails({ row: r }: { row: Receipt }) {
  return (
    <>
      <SheetHeader className="p-0 pr-8">
        <SheetTitle className="text-xl">Receipt #{r.receipt}</SheetTitle>
        <SheetDescription>
          {dateLabel(r.date)}, {r.date.slice(0, 4)} · {time(r.minute)} Manila
        </SheetDescription>
      </SheetHeader>
      <div className="rounded-xl bg-muted/60 p-4">
        <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
          <span>{r.method}</span>
          <Status status={r.status} />
        </div>
        <span className="text-xs text-muted-foreground">Net sale</span>
        <p className="text-3xl font-semibold">{pesos(r.net)}</p>
      </div>
      <h3 className="font-semibold">Original items</h3>
      {r.items.map((item, i) => (
        <div key={i} className="flex justify-between gap-2">
          <div>
            {item.name}
            <p className="text-xs text-muted-foreground">
              {item.quantity} × {pesos(item.price)}
            </p>
          </div>
          <strong>{pesos(item.price * item.quantity)}</strong>
        </div>
      ))}
      <div className="flex justify-between border-t pt-3">
        Original total<strong>{pesos(gross(r))}</strong>
      </div>
      {r.adjustments.length > 0 && (
        <>
          <h3 className="font-semibold">Adjustment history</h3>
          {r.adjustments.map((e, i) => (
            <div key={i} className="flex justify-between gap-3">
              <div>
                {e.description}
                <p className="text-xs text-muted-foreground">
                  {time(e.minute)} Manila
                </p>
              </div>
              <strong className="shrink-0 whitespace-nowrap">
                −{pesos(e.amount)}
              </strong>
            </div>
          ))}
        </>
      )}
      <p className="border-t pt-4 text-xs text-muted-foreground">
        Sample receipt · View only
      </p>
    </>
  );
}

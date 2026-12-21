import { useMemo, useState } from "react";
import {
  ChartColumn,
  CalendarDays,
  TrendingUp,
  Wallet,
  ReceiptText,
  Users,
  Banknote,
  Package,
  Boxes,
  FileText,
  TriangleAlert,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
} from "@/components/ui/sheet";
import { businessDate, pesos, type Period } from "../dashboard/data";
import type { SessionData } from "../dashboard/session";
import {
  buildReports,
  csvPreview,
  presets,
  rangeFor,
  type Report,
} from "./model";

const icons = [
  ChartColumn,
  TrendingUp,
  Wallet,
  ReceiptText,
  Users,
  Banknote,
  Package,
  Boxes,
];
const field =
  "h-11 min-w-0 rounded-lg border bg-background px-3 text-sm shadow-xs";
function ReportBody({ report: r }: { report: Report }) {
  const peak =
    r.title === "Sales" && r.rows.length > 1
      ? Math.max(...r.rows.map(([, value]) => value ?? 0))
      : 0;
  return (
    <>
      <div className="mx-4 mb-4 rounded-xl bg-emerald-50 p-4 text-emerald-950 sm:mx-5 dark:bg-emerald-950 dark:text-emerald-100">
        <p className="text-sm font-medium">{r.label}</p>
        <p className="mt-1 text-2xl font-semibold tracking-tight wrap-anywhere">
          {pesos(r.total)}
        </p>
      </div>
      {r.warning && (
        <p className="mx-4 mb-4 flex items-start gap-2 rounded-lg bg-amber-50 p-3 text-sm text-amber-950 sm:mx-5">
          <TriangleAlert className="size-4 shrink-0" />
          {r.warning}
        </p>
      )}
      <div className="flex justify-between border-y bg-muted/50 px-4 py-3 text-xs font-medium text-muted-foreground sm:px-5">
        <span>{r.title === "Sales" ? "Business date" : "Description"}</span>
        <span>Amount (PHP)</span>
      </div>
      {!r.rows.length && (
        <p className="p-5 text-sm text-muted-foreground">No entries to show.</p>
      )}
      {r.rows.map(([label, value, detail], i) => (
        <div
          key={i}
          className="flex items-center justify-between gap-2 border-b px-4 py-3 text-sm last:border-0 sm:px-5"
        >
          <div className={peak ? "w-28 shrink-0" : "min-w-0 wrap-anywhere"}>
            {label}
            {detail && (
              <p className="mt-0.5 text-xs text-muted-foreground">{detail}</p>
            )}
          </div>
          {peak > 0 && value !== null && (
            <span
              aria-hidden="true"
              className="mx-4 hidden h-2 flex-1 overflow-hidden rounded-full bg-muted sm:block"
            >
              <span
                className="block h-full rounded-full bg-emerald-600"
                style={{ width: (value / peak) * 100 + "%" }}
              />
            </span>
          )}
          <span
            className={
              "max-w-[52%] text-right font-medium wrap-anywhere " +
              (peak ? "sm:w-28" : "")
            }
          >
            {value === null ? "Unknown cost" : pesos(value)}
          </span>
        </div>
      ))}
    </>
  );
}
export default function Reports({
  period,
  snapshot,
  accounts,
  expenses,
  ledger,
}: SessionData & { period: Period }) {
  const today = businessDate(new Date(snapshot));
  const [preset, pick] = useState<string>(
    period === 1 ? "Today" : "Last " + period + " days",
  );
  const [custom, setCustom] = useState(() => rangeFor(today, preset));
  const [index, select] = useState(0);
  const [preview, show] = useState<"PDF" | "CSV" | null>(null);
  const { start, end } = preset === "Custom" ? custom : rangeFor(today, preset);
  const result = useMemo(
    () =>
      buildReports({ snapshot, accounts, expenses, ledger }, { start, end }),
    [snapshot, accounts, expenses, ledger, start, end],
  );
  const report = result?.reports[index];
  const dates =
    result &&
    (report?.current
      ? "Current as of " + today
      : result.start === result.end
        ? result.start
        : result.start + " to " + result.end);
  const cutoff = rangeFor(today, "Last month").start;
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Reports
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Review store performance in Manila time.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <label className="relative">
            <CalendarDays className="pointer-events-none absolute top-3 left-3 size-4 text-muted-foreground" />
            <select
              aria-label="Report period"
              value={preset}
              className={field + " pl-9"}
              onChange={(e) => {
                if (e.target.value === "Custom") setCustom({ start, end });
                pick(e.target.value);
              }}
            >
              {presets.map((p) => (
                <option key={p}>{p}</option>
              ))}
            </select>
          </label>
          <Button
            className="h-11 bg-emerald-700 text-white hover:bg-emerald-800"
            disabled={!report}
            onClick={() => show("PDF")}
          >
            <FileText />
            Export preview
          </Button>
        </div>
      </div>
      {preset === "Custom" && (
        <div className="flex flex-wrap gap-3 rounded-xl border bg-card p-4 text-sm">
          {(["start", "end"] as const).map((key) => (
            <label key={key} className="grid min-w-0 flex-1 gap-1 sm:max-w-60">
              {key === "start" ? "Start date" : "End date"}
              <input
                type="date"
                max={today}
                className={field + " w-full"}
                value={custom[key]}
                onChange={(e) =>
                  setCustom({ ...custom, [key]: e.target.value })
                }
              />
            </label>
          ))}
          <p className="w-full text-xs text-muted-foreground">
            Free preview covers {cutoff} through {today}.
          </p>
        </div>
      )}
      {!result || !report || !dates ? (
        <p
          role="alert"
          className="rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm"
        >
          Choose a valid date range ending between {cutoff} and {today}. Start
          must be on or before the end date.
        </p>
      ) : (
        <>
          {result.clamped && (
            <p
              role="status"
              className="rounded-lg bg-amber-50 p-3 text-sm text-amber-950"
            >
              Free reports and previews start on {cutoff}. Earlier days are
              excluded.
            </p>
          )}
          <div className="grid items-start gap-4 lg:grid-cols-[220px_minmax(0,1fr)] xl:grid-cols-[280px_minmax(0,1fr)] xl:gap-6">
            <nav
              aria-label="Report types"
              className="grid grid-cols-2 gap-1 rounded-xl border bg-card p-2 text-sm shadow-xs sm:grid-cols-4 lg:grid-cols-1"
            >
              {result.reports.map((r, i) => {
                const Icon = icons[i];
                return (
                  <button
                    key={r.title}
                    aria-pressed={index === i}
                    onClick={() => select(i)}
                    className="flex min-h-11 items-center gap-1.5 rounded-lg px-2 text-left text-xs font-medium hover:bg-muted aria-pressed:bg-emerald-50 aria-pressed:text-emerald-800 sm:text-sm lg:gap-3 lg:px-3 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200"
                  >
                    <Icon className="size-4 shrink-0" />
                    {r.title}
                  </button>
                );
              })}
            </nav>
            <section
              aria-label="Report details"
              className="min-w-0 overflow-hidden rounded-xl border bg-card shadow-xs"
            >
              <div className="p-4 sm:p-5">
                <h2 className="text-lg font-semibold">{report.title}</h2>
                <p className="mt-1 text-xs text-muted-foreground">{dates}</p>
              </div>
              <ReportBody report={report} />
            </section>
          </div>
          <Sheet
            open={!!preview}
            onOpenChange={(v) => {
              if (!v) show(null);
            }}
          >
            <SheetContent className="overflow-y-auto tabular-nums data-[side=right]:w-full data-[side=right]:sm:max-w-xl">
              <SheetHeader className="pr-10">
                <SheetTitle>Export preview</SheetTitle>
                <SheetDescription>
                  Sample data only. No file will be created or sent.
                </SheetDescription>
              </SheetHeader>
              <div className="mx-4 grid grid-cols-2 gap-2">
                {(["PDF", "CSV"] as const).map((format) => (
                  <Button
                    key={format}
                    className="h-11 aria-pressed:border-emerald-700 aria-pressed:bg-emerald-50 aria-pressed:text-emerald-800 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200"
                    variant="outline"
                    aria-pressed={preview === format}
                    onClick={() => show(format)}
                  >
                    {format}
                  </Button>
                ))}
              </div>
              {preview === "CSV" ? (
                <pre className="mx-4 mb-4 overflow-x-auto rounded-lg border bg-muted/40 p-3 font-mono text-xs leading-6 shrink-0">
                  {csvPreview(report, dates)}
                </pre>
              ) : (
                <div className="mx-4 mb-4 rounded-lg border shadow-xs">
                  <div className="p-4">
                    <p className="text-xs font-medium text-emerald-800">
                      Sari POS · Sample data
                    </p>
                    <h3 className="my-1 text-lg font-semibold">
                      {report.title}
                    </h3>
                    <p className="text-xs text-muted-foreground">{dates}</p>
                  </div>
                  <ReportBody report={report} />
                </div>
              )}
            </SheetContent>
          </Sheet>
        </>
      )}
    </>
  );
}

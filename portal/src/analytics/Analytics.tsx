import { useMemo, useState } from "react";
import {
  ChartColumn,
  TrendingUp,
  ReceiptText,
  ShoppingBag,
  TriangleAlert,
} from "lucide-react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
} from "recharts";
import { change, pesos, type Period } from "../dashboard/data";
import { sessionData, type SessionData } from "../dashboard/session";
import { analytics, averageSale, type Analysis } from "./model";

const panel = "min-w-0 rounded-xl border bg-card p-4 shadow-xs sm:p-5";
const header = "flex flex-wrap items-center justify-between gap-2";
const muted = "text-xs text-muted-foreground";
const colors = {
  Cash: "#059669",
  GCash: "#3b82f6",
  Maya: "#8b5cf6",
  Utang: "#f59e0b",
};
const compact = new Intl.NumberFormat("en-PH", {
  notation: "compact",
  maximumFractionDigits: 1,
});
function Toggle({
  choices,
  active,
  onChange,
}: {
  choices: string[];
  active: number;
  onChange: (i: number) => void;
}) {
  return (
    <div className="flex rounded-lg bg-muted p-1">
      {choices.map((label, i) => (
        <button
          key={label}
          className="min-h-9 rounded-md px-3 text-xs font-medium text-muted-foreground aria-pressed:bg-card aria-pressed:text-foreground aria-pressed:shadow-sm"
          aria-pressed={active === i}
          onClick={() => onChange(i)}
        >
          {label}
        </button>
      ))}
    </div>
  );
}
function Metrics({ data }: { data: Analysis }) {
  const { current: a, previous: b } = data;
  const incomplete = a.missing || a.unknownLoss || b.missing || b.unknownLoss;
  const cards = [
    [
      "Net sales",
      a.sales,
      b.sales,
      ChartColumn,
      "text-emerald-700 bg-emerald-50",
    ],
    [
      incomplete ? "Known profit" : "Operating profit",
      a.profit,
      b.profit,
      TrendingUp,
      "text-blue-700 bg-blue-50",
    ],
    [
      "Transactions",
      a.count,
      b.count,
      ReceiptText,
      "text-violet-700 bg-violet-50",
    ],
    [
      "Average sale",
      averageSale(a),
      averageSale(b),
      ShoppingBag,
      "text-amber-700 bg-amber-50",
    ],
  ] as const;
  return (
    <>
      <div className="grid grid-cols-2 gap-3 xl:grid-cols-4">
        {cards.map(([label, value, previous, Icon, color], i) => {
          const delta = change(value, previous);
          const fmt = i === 2 ? String : pesos;
          return (
            <div key={label} className={panel + " max-sm:p-3"}>
              <div className="flex min-h-10 items-center justify-between gap-1 text-xs font-medium text-muted-foreground sm:text-sm">
                {label}
                <span
                  className={
                    "grid size-7 shrink-0 place-items-center rounded-lg " +
                    color
                  }
                >
                  <Icon className="size-4" />
                </span>
              </div>
              <p className="my-2 text-lg font-semibold tracking-tight wrap-anywhere sm:text-2xl">
                {fmt(value)}
              </p>
              <div className="flex flex-wrap items-center gap-1.5 text-xs text-muted-foreground">
                {delta !== null && !(i === 1 && incomplete) && (
                  <strong
                    className={delta < 0 ? "text-red-700" : "text-emerald-700"}
                  >
                    {delta > 0 ? "+" : ""}
                    {delta}%
                  </strong>
                )}
                <span className="wrap-anywhere">vs {fmt(previous)}</span>
              </div>
            </div>
          );
        })}
      </div>
      {!!incomplete && (
        <div className="flex gap-2 rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-950">
          <TriangleAlert className="size-5 shrink-0" />
          <p>
            Profit is incomplete.{" "}
            {a.missing > 0 &&
              pesos(a.missing) + " in sales missing costs this period. "}
            {b.missing > 0 &&
              pesos(b.missing) +
                " in sales missing costs in the previous period. "}
            {(a.unknownLoss || b.unknownLoss) &&
              "Some inventory losses have unknown costs. "}
            Only known amounts are included.
          </p>
        </div>
      )}
    </>
  );
}

function Trend({ data }: { data: Analysis }) {
  const [metric, setMetric] = useState(0);
  const color = metric ? "#2563eb" : "#059669";
  return (
    <section className={panel}>
      <div className={header}>
        <h2 className="font-semibold">Daily performance</h2>
        <Toggle
          choices={["Sales", "Profit"]}
          active={metric}
          onChange={setMetric}
        />
      </div>
      <div className="my-4 flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted-foreground">
        {[data.range, data.prior].map((label, i) => (
          <span key={label} className="flex items-center gap-1.5">
            <span
              className="size-2.5 rounded-sm"
              style={{ background: i ? "#cbd5e1" : color }}
            />
            {label}
          </span>
        ))}
      </div>
      <div
        className="h-56 w-full overflow-clip text-xs"
        aria-label={metric ? "Daily operating profit" : "Daily net sales"}
        role="group"
      >
        <ResponsiveContainer
          width="100%"
          height="100%"
          minWidth={0}
          initialDimension={{ width: 240, height: 224 }}
        >
          <BarChart
            data={data.daily}
            margin={{ left: 0, right: 6, top: 8, bottom: 0 }}
            maxBarSize={42}
          >
            <CartesianGrid
              vertical={false}
              strokeDasharray="4 4"
              stroke="#e2e8f0"
            />
            <XAxis
              dataKey="label"
              axisLine={false}
              tickLine={false}
              tickMargin={9}
              minTickGap={15}
            />
            <YAxis
              width={50}
              tickLine={false}
              axisLine={false}
              tickFormatter={(n) => "₱" + compact.format(n / 100)}
            />
            <Tooltip
              cursor={{ fill: "#f1f5f9" }}
              isAnimationActive={false}
              content={({ active, payload }) => {
                const point = payload?.[0]?.payload as
                  Analysis["daily"][number] | undefined;
                if (!active || !point) return null;
                return (
                  <div className="grid gap-1 rounded-lg border bg-card p-3 shadow-md">
                    {[point.label, point.prior].map((date, i) => (
                      <div key={date} className="flex justify-between gap-3">
                        <span>{date}</span>
                        <strong>{pesos(Number(payload?.[i]?.value))}</strong>
                      </div>
                    ))}
                  </div>
                );
              }}
            />
            <Bar
              dataKey={metric ? "profit" : "sales"}
              fill={color}
              radius={[4, 4, 0, 0]}
              isAnimationActive={false}
            />
            <Bar
              dataKey={metric ? "previousProfit" : "previousSales"}
              fill="#cbd5e1"
              radius={[4, 4, 0, 0]}
              isAnimationActive={false}
            />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </section>
  );
}

function Hours({ data }: { data: Analysis }) {
  const [hour, setHour] = useState(data.peak.hour);
  const selected = data.hours[hour];
  return (
    <section className={panel}>
      <h2 className="font-semibold">Peak selling hours</h2>
      <p className="mt-1 text-sm text-muted-foreground">
        {data.peak.count
          ? "Busiest hour starts at " + data.peak.label + " · Manila"
          : "No sales in this period"}
      </p>
      <div className="mt-5 flex h-28 gap-px sm:gap-1">
        {data.hours.map((h) => (
          <button
            key={h.hour}
            className="flex min-w-0 flex-1 items-end rounded-sm hover:bg-muted focus-visible:outline-emerald-700"
            aria-label={h.label + ", " + h.count + " sales, " + pesos(h.sales)}
            aria-pressed={hour === h.hour}
            onClick={() => setHour(h.hour)}
            onFocus={() => setHour(h.hour)}
            onMouseEnter={() => setHour(h.hour)}
          >
            <span
              className={
                "w-full rounded-t-sm " +
                (h.hour === hour
                  ? "bg-emerald-700"
                  : h.count
                    ? "bg-emerald-300"
                    : "bg-muted")
              }
              style={{
                height:
                  Math.max(3, (h.count / Math.max(1, data.peak.count)) * 100) +
                  "%",
              }}
            />
          </button>
        ))}
      </div>
      <div className="mt-2 grid grid-cols-4 text-xs text-muted-foreground">
        {[0, 6, 12, 18].map((i) => (
          <span key={i}>{data.hours[i].label}</span>
        ))}
      </div>
      <div className="mt-4 flex flex-wrap items-center justify-between gap-2 rounded-lg bg-muted/60 p-3 text-sm">
        <select
          aria-label="Inspect selling hour"
          value={hour}
          className="h-10 rounded-lg border bg-card px-2"
          onChange={(e) => setHour(Number(e.target.value))}
        >
          {data.hours.map((h) => (
            <option key={h.hour} value={h.hour}>
              {h.label}
            </option>
          ))}
        </select>
        <span>{selected.count} sales</span>
        <strong>{pesos(selected.sales)}</strong>
      </div>
    </section>
  );
}
function Products({ data }: { data: Analysis }) {
  const [metric, setMetric] = useState(0);
  const [all, expand] = useState(false);
  const key = metric ? "value" : "pieces";
  const ranked = [...data.products].sort(
    (a, b) => b[key] - a[key] || a.name.localeCompare(b.name),
  );
  return (
    <section className={panel}>
      <div className={header}>
        <h2 className="font-semibold">Best sellers</h2>
        <Toggle
          choices={["Units", "Revenue"]}
          active={metric}
          onChange={setMetric}
        />
      </div>
      {ranked.slice(0, all ? undefined : 5).map((p, i) => (
        <div key={p.name} className="mt-4">
          <div className="flex flex-wrap items-center justify-between gap-1 text-sm">
            <span>
              <span className="mr-2 text-xs text-muted-foreground">
                {i + 1}
              </span>
              {p.name}
            </span>
            <strong>{metric ? pesos(p.value) : p.pieces + " pcs"}</strong>
          </div>
          <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-muted">
            <div
              className="h-full rounded-full bg-emerald-600"
              style={{ width: (p[key] / ranked[0][key]) * 100 + "%" }}
            />
          </div>
        </div>
      ))}
      {!ranked.length && <p className={muted}>No products sold.</p>}
      {ranked.length > 5 && (
        <button
          className="mt-2 min-h-11 text-sm font-medium text-emerald-700 hover:underline"
          onClick={() => expand(!all)}
        >
          {all ? "Show top 5" : "View all " + ranked.length + " products"}
        </button>
      )}
    </section>
  );
}

export default function Analytics({
  snapshot,
  ledger,
  accounts,
  expenses,
  period,
  setPeriod,
}: SessionData & { period: Period; setPeriod: (p: Period) => void }) {
  const data = useMemo(
    () =>
      analytics(sessionData({ snapshot, ledger, accounts, expenses }), period),
    [snapshot, ledger, accounts, expenses, period],
  );
  return (
    <>
      <div className={header}>
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Analytics
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            {data.range} compared with {data.prior}
          </p>
        </div>
        <select
          aria-label="Analytics period"
          className="h-11 rounded-lg border bg-card px-3 text-sm shadow-xs"
          value={period}
          onChange={(e) => setPeriod(Number(e.target.value) as Period)}
        >
          <option value={1}>Today</option>
          <option value={7}>Last 7 days</option>
          <option value={30}>Last 30 days</option>
        </select>
      </div>
      <Metrics data={data} />
      <div className="grid gap-5 xl:grid-cols-[minmax(0,1.6fr)_minmax(320px,1fr)]">
        <Trend data={data} />
        <Hours key={period} data={data} />
        <Products data={data} />
        <section className={panel}>
          <h2 className="font-semibold">Payment breakdown</h2>
          <p className="mt-1 text-sm text-muted-foreground">
            Share of net sales, including utang
          </p>
          <div className="my-6 flex h-4 overflow-hidden rounded-full bg-muted">
            {data.mix.map((m) => (
              <span
                key={m.method}
                style={{
                  width: m.share * 100 + "%",
                  background: colors[m.method],
                }}
              />
            ))}
          </div>
          {data.mix.map((m) => (
            <div
              key={m.method}
              className="flex flex-wrap items-center gap-2 border-b py-3 text-sm last:border-0"
            >
              <span
                className="size-2.5 rounded-full"
                style={{ background: colors[m.method] }}
              />
              {m.method}
              <span className={muted}>{(m.share * 100).toFixed(1)}%</span>
              <strong className="ml-auto">{pesos(m.value)}</strong>
            </div>
          ))}
        </section>
      </div>
    </>
  );
}

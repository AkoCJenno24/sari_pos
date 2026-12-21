import { businessDate, pesos, totals, methods } from "../dashboard/data";
import { sessionData, type SessionData } from "../dashboard/session";
import { summary } from "../expenses/records";
import { balance, channels } from "../customers/accounts";
import { stocks } from "../inventory/ledger";
import { productSales } from "../sales/history";

export const presets = [
  "Today",
  "Yesterday",
  "Last 7 days",
  "Last 30 days",
  "This week",
  "This month",
  "Last month",
  "Custom",
] as const;
type Range = { start: string; end: string };
export function rangeFor(today: string, preset: string): Range {
  const d = new Date(today);
  const shift = (n: number) =>
    new Date(d.getTime() + 86400000 * n).toISOString().slice(0, 10);
  const first = today.slice(0, 8) + "01";
  const last = shift(-d.getUTCDate());
  let start = today,
    end = today;
  switch (preset) {
    case "Yesterday":
      start = end = shift(-1);
      break;
    case "Last 7 days":
      start = shift(-6);
      break;
    case "Last 30 days":
      start = shift(-29);
      break;
    case "This week":
      start = shift(-((d.getUTCDay() + 6) % 7));
      break;
    case "This month":
      start = first;
      break;
    case "Last month":
      start = last.slice(0, 8) + "01";
      end = last;
      break;
  }
  return { start, end };
}
export type Row = [label: string, value: number | null, detail?: string];
export type Report = {
  title: string;
  label: string;
  total: number;
  rows: Row[];
  warning?: string;
  current?: boolean;
};
function sum(rows: Row[]) {
  return rows.reduce((s, r) => s + (r[1] ?? 0), 0);
}
export function buildReports(input: SessionData, range: Range) {
  const today = businessDate(new Date(input.snapshot));
  const cutoff = rangeFor(today, "Last month").start;
  const start = range.start < cutoff ? cutoff : range.start,
    end = range.end;
  if (!range.start || !end || range.start > end || end > today || end < cutoff)
    return null;
  const matches = (date: string) => date >= start && date <= end;
  const days = sessionData(input).days.filter((d) => matches(d.date));
  const t = totals(days);
  const costs = days
    .flatMap((d) => d.sales)
    .reduce((s, r) => s + (r.cost ?? 0), 0);
  const losses = days.reduce((s, d) => s + d.losses, 0);
  const expenses = summary(
    input.expenses.filter((e) => matches(businessDate(new Date(e.at)))),
  );
  const collections = input.accounts
    .flatMap((a) => a.history)
    .filter((e) => e.method && matches(businessDate(new Date(e.at))));
  const collected = channels.map((method): Row => [
    method + " collections",
    collections
      .filter((e) => e.method === method)
      .reduce((s, e) => s + e.amount, 0),
    "Utang repayments",
  ]);
  const debts = input.accounts
    .map((a): Row => [a.name, balance(a)])
    .filter((r) => r[1])
    .sort((a, b) => b[1]! - a[1]!);
  const inventory = stocks(input.ledger)
    .filter((s) => s.product.remaining !== null)
    .map(({ product: p, value }): Row => [
      p.name,
      value,
      p.remaining +
        " pcs" +
        (p.remaining === 0
          ? " · Out of stock"
          : p.threshold !== null && p.remaining! < p.threshold
            ? " · Low stock"
            : ""),
    ]);
  const missing = inventory.filter((r) => r[1] === null).length;
  const warning = [
    t.missing ? pesos(t.missing) + " in sales missing costs." : "",
    t.unknownLoss ? "Some inventory losses have unknown costs." : "",
  ]
    .filter(Boolean)
    .join(" ");
  const reports: Report[] = [
    {
      title: "Sales",
      label: "Net sales",
      total: t.sales,
      rows: days.map((d) => [
        d.date,
        totals([d]).sales,
        d.sales.length + " sales",
      ]),
    },
    {
      title: "Profit & loss",
      label: warning ? "Known operating profit" : "Operating profit",
      total: t.profit,
      warning,
      rows: [
        ["Net sales", t.sales],
        ...(t.missing
          ? [["Sales excluded from profit", -t.missing, "Missing costs"] as Row]
          : []),
        ["Known cost of goods", -costs],
        ["Known gross profit", t.profit + t.expenses + losses],
        ["Expenses", -t.expenses],
        ["Known inventory losses", -losses],
      ],
    },
    {
      title: "Payments",
      label: "Sales by payment method",
      total: t.sales,
      rows: [
        ...methods.map((m): Row => [m + " sales", t.mix[m]]),
        ...collected.map(([label, value]): Row => [
          label,
          value,
          "Excluded from sales",
        ]),
      ],
    },
    {
      title: "Expenses",
      label: "Operating expenses",
      total: t.expenses,
      rows: expenses.breakdown.map((b) => [b.category, b.amount]),
    },
    {
      title: "Utang",
      label: "Outstanding balance",
      total: sum(debts),
      current: true,
      rows: debts,
    },
    {
      title: "Cash movement",
      label: "Net cash movement",
      total: t.drawerMovement,
      rows: [
        ["Cash sales", t.mix.Cash],
        collected[0],
        ["Cash expenses", -expenses.cash],
        [
          "Cash purchases",
          -days.reduce((s, d) => s + (d.cashPurchases ?? 0), 0),
        ],
      ],
    },
    {
      title: "Product sales",
      label: "Net product sales",
      total: t.sales,
      rows: productSales(days)
        .map((p): Row => [p.name, p.value, p.pieces + " pcs"])
        .sort((a, b) => b[1]! - a[1]!),
    },
    {
      title: "Inventory",
      label: "Known stock value",
      current: true,
      total: sum(inventory),
      rows: inventory,
      warning: missing
        ? missing +
          " tracked products have unknown costs. Their values are excluded."
        : "",
    },
  ];
  return { reports, start, end, today, clamped: start !== range.start };
}
export function csvPreview(report: Report, dates: string) {
  const quote = (s: string) => '"' + s.replaceAll('"', '""') + '"';
  const money = (n: number | null) =>
    n === null ? "Unknown cost" : (n / 100).toFixed(2);
  return [
    ["Sample data", report.title, dates],
    ...(report.warning ? [["Warning", report.warning, ""]] : []),
    ["Description", "Details", "PHP"],
    ...report.rows.map(([name, v, detail]) => [name, detail ?? "", money(v)]),
    [report.label, "", money(report.total)],
  ]
    .map((row) => row.map(quote).join(","))
    .join("\r\n");
}

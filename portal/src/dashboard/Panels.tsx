import {
  ArrowDownRight,
  ArrowUpRight,
  Banknote,
  TrendingUp,
  ReceiptText,
  Users,
  TriangleAlert,
  Package,
} from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Table,
  TableHead,
  TableHeader,
  TableBody,
  TableRow,
  TableCell,
} from "@/components/ui/table";
import { change, dateLabel, pesos, type Overview } from "./data";

function Comparison({
  delta,
  inverse,
  period,
}: {
  delta: number | null;
  inverse: boolean;
  period: number;
}) {
  if (delta === null) return <span>No comparison available</span>;
  const good = inverse ? delta < 0 : delta > 0;
  return (
    <div className="flex flex-wrap items-center gap-1.5">
      <Badge
        variant="secondary"
        className={
          delta === 0
            ? ""
            : good
              ? "bg-emerald-50 text-emerald-800"
              : "bg-rose-50 text-rose-800"
        }
      >
        {delta !== 0 && (delta > 0 ? <ArrowUpRight /> : <ArrowDownRight />)}
        <span className="sr-only">
          {delta < 0 ? "Down" : delta > 0 ? "Up" : "Unchanged"}
        </span>
        {Math.abs(delta)}%
      </Badge>
      <span>vs {period === 1 ? "yesterday" : "prior " + period + " days"}</span>
    </div>
  );
}

export function Metrics({ data }: { data: Overview }) {
  const { current, previous, period } = data;
  const cards = [
    [
      "Total sales",
      Banknote,
      current.sales,
      change(current.sales, previous.sales),
    ],
    [
      "Operating profit",
      TrendingUp,
      current.profit,
      change(current.profit, previous.profit),
    ],
    [
      "Expenses",
      ReceiptText,
      current.expenses,
      change(current.expenses, previous.expenses),
    ],
    ["Outstanding utang", Users, data.outstanding, null],
  ] as const;
  return (
    <div className="grid grid-cols-2 gap-3 lg:gap-5 xl:grid-cols-4">
      {cards.map(([name, Icon, value, delta]) => (
        <Card key={name} className="min-w-0 gap-2 p-3 sm:p-5">
          <div className="flex min-h-10 items-center justify-between gap-1 text-xs font-medium text-muted-foreground sm:text-sm">
            <h2>{name}</h2>
            <Icon className="size-4 shrink-0" />
          </div>
          <p className="text-lg font-semibold tracking-tight wrap-anywhere sm:text-2xl">
            {pesos(value)}
          </p>
          <div className="mt-auto text-xs wrap-anywhere text-muted-foreground">
            {name === "Total sales" && (
              <p className="mb-1">
                Cash movement {pesos(current.drawerMovement)}
              </p>
            )}
            {name === "Operating profit" &&
            (current.unknownLoss || previous.unknownLoss) ? (
              <span className="text-amber-800">
                Incomplete loss costs
                {current.missing > 0
                  ? " · " + pesos(current.missing) + " in sales missing costs"
                  : ""}
              </span>
            ) : name === "Outstanding utang" ? (
              <span>{data.customers} customers with balances</span>
            ) : name === "Operating profit" &&
              (current.missing > 0 || previous.missing > 0) ? (
              <span className="flex items-center gap-1 text-amber-800">
                <TriangleAlert className="size-4 shrink-0" />
                {current.missing
                  ? pesos(current.missing) + " in sales missing costs"
                  : "Prior period missing costs"}
              </span>
            ) : (
              <Comparison
                delta={delta}
                period={period}
                inverse={name === "Expenses"}
              />
            )}
          </div>
        </Card>
      ))}
    </div>
  );
}

export function Details({
  data,
  viewSales,
}: {
  data: Overview;
  viewSales: () => void;
}) {
  return (
    <div className="grid gap-5 xl:grid-cols-[minmax(0,1.85fr)_minmax(320px,1fr)] xl:gap-6">
      <Card className="min-w-0 gap-3 sm:[--card-spacing:1.25rem]">
        <CardHeader>
          <CardTitle className="flex flex-wrap items-center justify-between gap-2">
            <h2>Recent transactions</h2>
            <button
              onClick={viewSales}
              className="min-h-10 text-sm font-medium text-emerald-700 hover:underline"
            >
              View sales →
            </button>
          </CardTitle>
        </CardHeader>
        <CardContent>
          {data.recent.length === 0 ? (
            <p>No sales in this period.</p>
          ) : (
            <Table>
              <TableHeader>
                <TableRow>
                  {["Receipt", "Date", "Payment", "Status", "Amount"].map(
                    (label, i) => (
                      <TableHead
                        key={label}
                        className={
                          i === 4
                            ? "text-right"
                            : i === 1 || i === 3
                              ? "hidden sm:table-cell"
                              : ""
                        }
                      >
                        {label}
                      </TableHead>
                    ),
                  )}
                </TableRow>
              </TableHeader>
              <TableBody>
                {data.recent.map((s) => {
                  const time =
                    dateLabel(s.date) +
                    ", " +
                    String(Math.floor(s.minute / 60)).padStart(2, "0") +
                    ":" +
                    String(s.minute % 60).padStart(2, "0");
                  const status = s.method === "Utang" ? "On credit" : "Paid";
                  return (
                    <TableRow key={s.receipt}>
                      <TableCell className="py-3 font-medium">
                        #{s.receipt}
                        <div className="text-xs font-normal text-muted-foreground sm:hidden">
                          {time}
                        </div>
                      </TableCell>
                      <TableCell className="hidden text-muted-foreground sm:table-cell">
                        {time}
                      </TableCell>
                      <TableCell>
                        {s.method}
                        <div className="text-xs text-muted-foreground sm:hidden">
                          {status}
                        </div>
                      </TableCell>
                      <TableCell className="hidden sm:table-cell">
                        <Badge
                          variant="secondary"
                          className={
                            s.method === "Utang"
                              ? "bg-amber-50 text-amber-800"
                              : "bg-emerald-50 text-emerald-800"
                          }
                        >
                          {status}
                        </Badge>
                      </TableCell>
                      <TableCell className="text-right font-medium">
                        {pesos(s.amount)}
                      </TableCell>
                    </TableRow>
                  );
                })}
              </TableBody>
            </Table>
          )}
        </CardContent>
      </Card>
      <Card className="gap-3 sm:[--card-spacing:1.25rem]">
        <CardHeader>
          <CardTitle className="flex items-center justify-between">
            <h2>Stock alerts</h2>
            <Badge variant="secondary" className="bg-amber-50 text-amber-800">
              {data.low.length} low · {data.out.length} out
            </Badge>
          </CardTitle>
        </CardHeader>
        <CardContent>
          {!data.low.length && !data.out.length && (
            <p>All tracked items are at or above the alert level.</p>
          )}
          <ul className="divide-y">
            {[...data.out, ...data.low].map((p) => (
              <li key={p.name} className="flex items-center gap-3 py-2.5">
                <span className="grid size-8 shrink-0 place-items-center rounded-lg bg-muted text-muted-foreground">
                  <Package className="size-4" />
                </span>
                <div className="min-w-0">
                  <p className="font-medium">{p.name}</p>
                  <p className="text-xs text-muted-foreground">
                    Threshold {p.threshold}
                  </p>
                </div>
                <span className="ml-auto shrink-0 text-sm font-medium text-amber-800">
                  {p.remaining <= 0 ? "Out of stock" : p.remaining + " left"}
                </span>
              </li>
            ))}
          </ul>
        </CardContent>
      </Card>
    </div>
  );
}

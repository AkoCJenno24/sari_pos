import { useMemo, lazy, Suspense } from "react";
import { CalendarDays } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { sessionData, type SessionData } from "./session";
import {
  Select,
  SelectTrigger,
  SelectValue,
  SelectContent,
  SelectItem,
} from "@/components/ui/select";
import { overview, dateLabel, type Period } from "./data";
import { Metrics, Details } from "./Panels";

const Charts = lazy(() => import("./Charts"));

const ranges = [
  { value: 1, label: "Today" },
  { value: 7, label: "Last 7 days" },
  { value: 30, label: "Last 30 days" },
] as const;
export default function Dashboard({
  expenses,
  accounts,
  snapshot,
  viewSales,
  ledger,
  period,
  setPeriod,
}: SessionData & {
  viewSales: () => void;
  period: Period;
  setPeriod: (period: Period) => void;
}) {
  const data = useMemo(() => {
    const sample = sessionData({ snapshot, ledger, accounts, expenses });
    return overview(sample, period);
  }, [snapshot, ledger, period, accounts, expenses]);
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Dashboard
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            {period > 1 && dateLabel(data.start) + " – "}
            {dateLabel(data.end)}, {data.end.slice(0, 4)}
          </p>
        </div>
        <Select
          items={[...ranges]}
          value={period}
          onValueChange={(value) => {
            if (value) setPeriod(value);
          }}
        >
          <SelectTrigger
            aria-label="Reporting period"
            className="h-10! bg-background"
          >
            <CalendarDays />
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {ranges.map((item) => (
              <SelectItem key={item.value} value={item.value}>
                {item.label}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>
      <Metrics data={data} />
      <Suspense fallback={<Skeleton className="h-88" />}>
        <Charts data={data} />
      </Suspense>
      <Details data={data} viewSales={viewSales} />
    </>
  );
}

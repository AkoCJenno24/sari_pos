import { useMemo, lazy, Suspense } from "react";
import { CalendarDays } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { applyMovements, type Ledger } from "../inventory/ledger";
import { dashboardStock } from "../products/catalog";
import {
  Select,
  SelectTrigger,
  SelectValue,
  SelectContent,
  SelectItem,
} from "@/components/ui/select";
import { overview, sampleData, dateLabel, type Period } from "./data";
import { Metrics, Details } from "./Panels";

const Charts = lazy(() => import("./Charts"));

const ranges = [
  { value: 1, label: "Today" },
  { value: 7, label: "Last 7 days" },
  { value: 30, label: "Last 30 days" },
] as const;
export default function Dashboard({
  now,
  ledger,
  period,
  setPeriod,
}: {
  now: Date;
  ledger: Ledger;
  period: Period;
  setPeriod: (period: Period) => void;
}) {
  const data = useMemo(() => {
    const sample = sampleData(
      new Date(Math.max(now.getTime(), ledger.moves[0]?.at ?? 0)),
      dashboardStock(ledger.items),
    );
    applyMovements(sample.days, ledger.moves);
    return overview(sample, period);
  }, [now, ledger, period]);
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
      <Details data={data} />
    </>
  );
}

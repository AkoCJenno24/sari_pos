import {
  Area,
  AreaChart,
  CartesianGrid,
  XAxis,
  YAxis,
  Pie,
  PieChart,
} from "recharts";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
} from "@/components/ui/chart";
import { methods, pesos, type Overview } from "./data";

const colors = {
  Cash: "#059669",
  GCash: "#3b82f6",
  Maya: "#8b5cf6",
  Utang: "#f59e0b",
};
const trend = {
  sales: { label: "Sales", color: colors.Cash },
  previous: { label: "Previous period", color: "#94a3b8" },
};
const compact = new Intl.NumberFormat("en-PH", {
  notation: "compact",
  maximumFractionDigits: 1,
});
export default function Charts({ data }: { data: Overview }) {
  const { current, points } = data;
  const portions = methods.map((method) => ({
    method,
    value: current.mix[method],
    fill: colors[method],
  }));
  return (
    <div className="grid gap-5 xl:grid-cols-[minmax(0,1.85fr)_minmax(320px,1fr)] xl:gap-6">
      <Card className="min-w-0 sm:[--card-spacing:1.25rem]">
        <CardHeader className="flex flex-wrap items-center justify-between gap-3">
          <CardTitle>
            <h2>Sales overview</h2>
          </CardTitle>
          <div className="flex items-center gap-4 text-xs text-muted-foreground">
            <span className="flex items-center gap-1.5">
              <span className="h-0.5 w-4 bg-emerald-600" />
              Sales
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-4 border-t-2 border-dashed border-slate-400" />
              Previous period
            </span>
          </div>
        </CardHeader>
        <CardContent className="my-auto">
          <ChartContainer
            config={trend}
            className="aspect-auto h-[245px] w-full sm:h-[280px]"
            aria-label="Sales compared with previous period"
            role="group"
          >
            <AreaChart
              data={points}
              margin={{ top: 10, left: 0, right: 12, bottom: 0 }}
            >
              <defs>
                <linearGradient id="salesFade" x1="0" y1="0" x2="0" y2="1">
                  <stop
                    offset="0%"
                    stopColor={colors.Cash}
                    stopOpacity={0.26}
                  />
                  <stop
                    offset="100%"
                    stopColor={colors.Cash}
                    stopOpacity={0.01}
                  />
                </linearGradient>
              </defs>
              <CartesianGrid vertical={false} strokeDasharray="4 4" />
              <XAxis
                dataKey="label"
                axisLine={false}
                tickLine={false}
                tickMargin={10}
                minTickGap={18}
              />
              <YAxis
                width={52}
                tickFormatter={(value) => "₱" + compact.format(value / 100)}
                axisLine={false}
                tickLine={false}
                tickMargin={8}
              />
              <ChartTooltip
                content={
                  <ChartTooltipContent
                    formatter={(value, name) => (
                      <div className="flex w-full justify-between gap-3">
                        <span>{trend[name as keyof typeof trend].label}</span>
                        <strong>{pesos(Number(value))}</strong>
                      </div>
                    )}
                  />
                }
              />
              <Area
                type="monotone"
                dataKey="previous"
                stroke="var(--color-previous)"
                strokeDasharray="5 5"
                strokeWidth={2}
                fill="none"
                isAnimationActive={false}
              />
              <Area
                type="monotone"
                dataKey="sales"
                stroke="var(--color-sales)"
                fill="url(#salesFade)"
                strokeWidth={2.5}
                isAnimationActive={false}
                activeDot={{ r: 5 }}
              />
            </AreaChart>
          </ChartContainer>
        </CardContent>
      </Card>
      <Card className="min-w-0 sm:[--card-spacing:1.25rem]">
        <CardHeader>
          <CardTitle>
            <h2>Payment mix</h2>
          </CardTitle>
        </CardHeader>
        <CardContent>
          {current.sales === 0 ? (
            <p>No payments in this period.</p>
          ) : (
            <>
              <div className="relative">
                <ChartContainer
                  config={{ value: { label: "Sales" } }}
                  className="mx-auto aspect-auto h-40 w-full"
                >
                  <PieChart>
                    <Pie
                      data={portions}
                      dataKey="value"
                      nameKey="method"
                      innerRadius={56}
                      outerRadius={76}
                      paddingAngle={2}
                      cornerRadius={3}
                      isAnimationActive={false}
                    />
                    <ChartTooltip
                      content={
                        <ChartTooltipContent
                          hideLabel
                          formatter={(value, name) => (
                            <span>
                              {name} · {pesos(Number(value))}
                            </span>
                          )}
                        />
                      }
                    />
                  </PieChart>
                </ChartContainer>
                <div className="pointer-events-none absolute inset-0 grid place-content-center text-center">
                  <strong className="text-2xl font-semibold">
                    {current.count}
                  </strong>
                  <span className="text-xs text-muted-foreground">Sales</span>
                </div>
              </div>
              <ul className="mt-4 grid gap-2">
                {portions.map((p) => (
                  <li
                    key={p.method}
                    className="flex items-center gap-2 text-sm"
                  >
                    <span
                      className="size-2.5 rounded-full"
                      style={{ background: p.fill }}
                    />
                    {p.method}
                    <span className="ml-auto font-medium">
                      {pesos(p.value)}
                    </span>
                    <span className="w-12 text-right text-xs text-muted-foreground">
                      {((p.value * 100) / current.sales).toFixed(1)}%
                    </span>
                  </li>
                ))}
              </ul>
            </>
          )}
        </CardContent>
      </Card>
    </div>
  );
}

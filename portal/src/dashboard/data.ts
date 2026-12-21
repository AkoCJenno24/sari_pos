import { dashboardStock, seedCatalog } from "../products/catalog";
export const methods = ["Cash", "GCash", "Maya", "Utang"] as const;
export type Method = (typeof methods)[number];
export type Period = 1 | 7 | 30;
export type Sale = {
  receipt: number;
  minute: number;
  method: Method;
  amount: number;
  cost: number | null;
};
export type Day = {
  date: string;
  sales: Sale[];
  expenses: number;
  cashExpenses?: number;
  losses: number;
  cashPurchases?: number;
  cashCollections?: number;
  unknownLoss?: boolean;
};
export type StoreData = {
  // Today first, followed by consecutive Manila business days, including empty days.
  days: Day[];
  balances: number[];
  stock: { name: string; remaining: number; threshold: number }[];
};

const currency = new Intl.NumberFormat("en-PH", {
  style: "currency",
  currency: "PHP",
});
export const pesos = (centavos: number) => currency.format(centavos / 100);
const manila = new Intl.DateTimeFormat("en-CA", {
  timeZone: "Asia/Manila",
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
});
export const businessDate = (now: Date) => manila.format(now);
export const dateLabel = (date: string) =>
  new Date(date).toLocaleDateString("en-US", {
    timeZone: "UTC",
    month: "short",
    day: "numeric",
  });

export function sampleData(
  now: Date,
  stock = dashboardStock(seedCatalog()),
): StoreData {
  const today = Date.parse(businessDate(now));
  const minuteNow = Math.floor((now.getTime() + 8 * 3600000 - today) / 60000);
  // Two full calendar months can span 62 days.
  const days = Array.from({ length: 62 }, (_, i) => {
    const count = [24, 18, 23, 14, 19, 13, 16, 17, 14, 19, 12, 15, 14, 11][
      i % 14
    ];
    const closing = i === 0 ? minuteNow : 1260;
    const opening = Math.min(420, Math.floor(closing / 2));
    const sales = Array.from({ length: count }, (_, j) => {
      const amount = 100 * (28 + ((j * 53 + i * 17) % 148));
      return {
        receipt: 3200 - i * 30 + j,
        minute: opening + Math.floor(((closing - opening) * (j + 1)) / count),
        method: methods[[0, 1, 0, 0, 2, 0, 3, 0, 1, 0, 2, 1][(j + i) % 12]],
        amount,
        cost:
          i === 15 && j === 0
            ? null
            : Math.round((amount * (67 + ((j + i) % 11))) / 100),
      };
    });
    return {
      date: new Date(today - i * 86400000).toISOString().slice(0, 10),
      sales,
      expenses: 100 * (75 + ((i * 37) % 85)),
      losses: i % 9 === 4 ? 2200 : 0,
    };
  });
  return {
    days,
    balances: [
      27500, 34000, 12000, 67000, 14900, 43000, 18000, 9500, 22000, 17500, 6500,
      30000,
    ],
    stock,
  };
}

export function totals(days: Day[]) {
  const mix = { Cash: 0, GCash: 0, Maya: 0, Utang: 0 };
  let sales = 0,
    profit = 0,
    missing = 0,
    expenses = 0,
    count = 0;
  for (const day of days) {
    expenses += day.expenses;
    profit -= day.expenses + day.losses;
    for (const sale of day.sales) {
      sales += sale.amount;
      count++;
      mix[sale.method] += sale.amount;
      if (sale.cost === null) missing += sale.amount;
      else profit += sale.amount - sale.cost;
    }
  }
  const drawerMovement =
    mix.Cash +
    days.reduce((sum, d) => sum + (d.cashCollections ?? 0), 0) -
    days.reduce((sum, d) => sum + (d.cashExpenses ?? d.expenses), 0) -
    days.reduce((total, d) => total + (d.cashPurchases ?? 0), 0);
  return {
    drawerMovement,
    unknownLoss: days.some((d) => d.unknownLoss),
    sales,
    profit,
    missing,
    expenses,
    mix,
    count,
  };
}
export function change(current: number, previous: number) {
  return previous > 0
    ? Math.round(((current - previous) * 1000) / previous) / 10
    : null;
}
export function overview(data: StoreData, period: Period) {
  const days = data.days.slice(0, period);
  const prior = data.days.slice(period, period * 2);
  const current = totals(days);
  const previous = totals(prior);
  const points =
    period === 1
      ? Array.from({ length: 6 }, (_, i) => {
          const bucket = (day: Day) =>
            day.sales.reduce(
              (sum, sale) =>
                sum + (Math.floor(sale.minute / 240) === i ? sale.amount : 0),
              0,
            );
          return {
            label: ["12am", "4am", "8am", "12pm", "4pm", "8pm"][i],
            sales: bucket(days[0]),
            previous: bucket(prior[0]),
          };
        })
      : days
          .map((day, i) => ({
            label: dateLabel(day.date),
            sales: totals([day]).sales,
            previous: totals([prior[i]]).sales,
          }))
          .reverse();
  const balances = data.balances.filter((value) => value > 0);
  return {
    current,
    previous,
    points,
    period,
    start: days[period - 1].date,
    end: days[0].date,
    recent: days
      .flatMap((day) => day.sales.map((s) => ({ ...s, date: day.date })))
      .sort(
        (a, b) =>
          b.date.localeCompare(a.date) ||
          b.minute - a.minute ||
          b.receipt - a.receipt,
      )
      .slice(0, 5),
    outstanding: balances.reduce((sum, n) => sum + n, 0),
    customers: balances.length,
    low: data.stock.filter((p) => p.remaining > 0 && p.remaining < p.threshold),
    out: data.stock.filter((p) => p.remaining <= 0),
  };
}
export type Overview = ReturnType<typeof overview>;

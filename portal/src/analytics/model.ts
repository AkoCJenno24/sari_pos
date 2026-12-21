import {
  dateLabel,
  methods,
  totals,
  type StoreData,
  type Period,
} from "../dashboard/data";
import { productSales } from "../sales/history";

export const hourLabel = (hour: number) =>
  (hour % 12 || 12) + (hour < 12 ? "am" : "pm");
export function analytics(data: StoreData, period: Period) {
  const days = data.days.slice(0, period);
  const prior = data.days.slice(period, period * 2);
  const current = totals(days);
  const previous = totals(prior);
  const daily = days
    .map((d, i) => {
      const a = totals([d]),
        b = totals([prior[i]]);
      return {
        label: dateLabel(d.date),
        prior: dateLabel(prior[i].date),
        sales: a.sales,
        profit: a.profit,
        previousSales: b.sales,
        previousProfit: b.profit,
      };
    })
    .reverse();
  const hours = Array.from({ length: 24 }, (_, hour) => ({
    hour,
    label: hourLabel(hour),
    count: 0,
    sales: 0,
  }));
  for (const day of days)
    for (const sale of day.sales) {
      const bucket = hours[Math.floor(sale.minute / 60)];
      bucket.count++;
      bucket.sales += sale.amount;
    }
  const peak = hours.reduce((best, h) => (h.count > best.count ? h : best));
  const mix = methods.map((method) => ({
    method,
    value: current.mix[method],
    share: current.sales ? current.mix[method] / current.sales : 0,
  }));
  const products = productSales(days);
  const range = (list: typeof days) =>
    list.length === 1
      ? dateLabel(list[0].date)
      : dateLabel(list.at(-1)!.date) + " – " + dateLabel(list[0].date);
  return {
    current,
    previous,
    daily,
    hours,
    peak,
    mix,
    products,
    range: range(days),
    prior: range(prior),
  };
}
export type Analysis = ReturnType<typeof analytics>;
export function averageSale(t: Analysis["current"]) {
  return t.count ? Math.round(t.sales / t.count) : 0;
}

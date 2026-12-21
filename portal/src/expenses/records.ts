import { businessDate, sampleData, type Day } from "../dashboard/data";
import { parseAmount } from "../products/catalog";

export const categories = [
  "Utilities",
  "Transport",
  "Supplies",
  "Rent",
  "Ice / Gas",
  "Other",
] as const;
export const methods = ["Cash", "GCash", "Maya"] as const;
export const reasons = [
  "Wrong amount",
  "Wrong category",
  "Wrong payment method",
  "Duplicate entry",
] as const;
export type Expense = {
  id: number;
  at: number;
  category: (typeof categories)[number];
  method: (typeof methods)[number];
  amount: number;
  notes: string;
  correction?: { at: number; reason: (typeof reasons)[number]; notes: string };
};
export function seedExpenses(now: Date): Expense[] {
  const examples = [
    ["Supplies", "Paper bags"],
    ["Ice / Gas", "Ice delivery"],
    ["Transport", "Market trip"],
    ["Utilities", "Water refill"],
    ["Supplies", "Packing tape"],
    ["Transport", "Tricycle fare"],
    ["Other", "Shelf repair"],
  ] as const;
  const { days } = sampleData(now);
  return days.map((d, i) => {
    const [category, notes] = examples[i % examples.length];
    return {
      id: days.length - i,
      at: Math.min(now.getTime(), Date.parse(d.date + "T10:30:00+08:00")),
      amount: d.expenses,
      method: "Cash",
      category,
      notes,
    };
  });
}
export function addExpense(
  rows: Expense[],
  raw: string,
  category: Expense["category"] | "",
  method: Expense["method"],
  notes: string,
  at: number,
): Expense[] {
  const amount = parseAmount(raw);
  if (
    !amount ||
    !category ||
    !Number.isSafeInteger(summary(rows).total + amount)
  )
    throw new Error("Check the amount and category.");
  return [
    {
      id: (rows[0]?.id ?? 0) + 1,
      amount,
      category,
      method,
      notes: notes.trim(),
      at,
    },
    ...rows,
  ];
}
export function correctExpense(
  rows: Expense[],
  id: number,
  reason: (typeof reasons)[number] | "",
  notes: string,
  at: number,
) {
  const original = rows.find((r) => r.id === id);
  if (!original || original.correction || !reason)
    throw new Error("Choose an active expense and a correction reason.");
  return rows.map((r) =>
    r === original
      ? { ...r, correction: { at, reason, notes: notes.trim() } }
      : r,
  );
}
export function summary(rows: Expense[]) {
  const active = rows.filter((r) => !r.correction);
  const sum = (items: Expense[]) => items.reduce((n, r) => n + r.amount, 0);
  const total = sum(active);
  const cash = sum(active.filter((r) => r.method === "Cash"));
  const breakdown = categories
    .map((category) => ({
      category,
      amount: sum(active.filter((r) => r.category === category)),
    }))
    .filter((c) => c.amount)
    .sort((a, b) => b.amount - a.amount);
  return {
    total,
    cash,
    digital: total - cash,
    count: active.length,
    breakdown,
  };
}
export function applyExpenses(days: Day[], rows: Expense[]) {
  const byDate = new Map(days.map((d) => [d.date, d]));
  for (const day of days) {
    day.expenses = 0;
    day.cashExpenses = 0;
  }
  for (const r of rows) {
    const day = byDate.get(businessDate(new Date(r.at)));
    if (day && !r.correction) {
      day.expenses += r.amount;
      if (r.method === "Cash")
        day.cashExpenses = (day.cashExpenses ?? 0) + r.amount;
    }
  }
}

import { businessDate, sampleData, type StoreData } from "../dashboard/data";
export const channels = ["Cash", "GCash", "Maya"] as const;
type Channel = (typeof channels)[number];
type Entry = {
  at: number;
  amount: number;
  method?: Channel;
  extra?: number;
  refunded?: boolean;
};
export type Account = { name: string; history: Entry[] };
export const balance = (a: Account) =>
  a.history.reduce((sum, e) => sum + (e.method ? -e.amount : e.amount), 0);
export function seedAccounts(now: Date): Account[] {
  const amounts = sampleData(now).balances;
  return [
    "Lina Cruz",
    "Ben Santos",
    "Cora Reyes",
    "Jun Rivera",
    "Ana Ramos",
    "Nena Garcia",
    "Tess Lim",
    "Roy Dizon",
    "Alma Flores",
    "Mario Tan",
    "Joy Luna",
    "Dan Perez",
    "Mila Vega",
    "Leo Diaz",
    "Rose Aquino",
  ].map((name, i) => {
    const due = amounts[i] ?? 0;
    const paid = i % 3 === 0 || !due ? 5000 : 0;
    const at = now.getTime() - i * 86400000;
    const history: Entry[] = [{ at: at - 86400000, amount: due + paid }];
    if (paid) history.unshift({ at, amount: paid, method: "GCash" });
    return { name, history };
  });
}
export function collection(
  due: number,
  received: number,
  method: Channel,
  at: number,
): Entry {
  if (!Number.isSafeInteger(received) || received <= 0 || due <= 0)
    throw new Error("Invalid collection");
  return {
    at,
    method,
    amount: Math.min(due, received),
    extra: Math.max(0, received - due),
  };
}
export function applyAccounts(sample: StoreData, accounts: Account[]) {
  sample.balances = accounts.map(balance);
  for (const a of accounts)
    for (const e of a.history) {
      if (e.method !== "Cash") continue;
      const day = sample.days.find(
        (d) => d.date === businessDate(new Date(e.at)),
      );
      if (day) day.cashCollections = (day.cashCollections ?? 0) + e.amount;
    }
}
export function collected(accounts: Account[], now: Date) {
  const month = businessDate(now).slice(0, 7);
  return accounts
    .flatMap((a) => a.history)
    .reduce(
      (total, e) =>
        total +
        (e.method && businessDate(new Date(e.at)).startsWith(month)
          ? e.amount
          : 0),
      0,
    );
}

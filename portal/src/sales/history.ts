import { sampleData, type Day, type Method } from "../dashboard/data";
import { seedCatalog } from "../products/catalog";

export const statuses = [
  "Paid",
  "On credit",
  "Partial return",
  "Returned",
  "Voided",
] as const;
type Item = { name: string; price: number; quantity: number };
type Adjustment = { description: string; amount: number; minute: number };
export type Receipt = {
  receipt: number;
  date: string;
  minute: number;
  method: Method;
  status: (typeof statuses)[number];
  items: Item[];
  adjustments: Adjustment[];
  net: number;
};

// Build fictional item snapshots from the fixed demo price list, independent of later catalog edits.
const products = seedCatalog().filter(
  (p) => !p.archived && p.used && p.price % 100 === 0,
);
const baskets = new Map<number, Item[]>([[0, []]]);
function basket(amount: number): Item[] {
  const known = baskets.get(amount);
  if (known) return known;
  let best: Item[] = [];
  let fewest = Infinity;
  for (const { price, name } of products) {
    if (price > amount) continue;
    const rest = basket(amount - price);
    if (!rest.length && price !== amount) continue;
    const count = 1 + rest.reduce((n, line) => n + line.quantity, 0);
    if (count >= fewest) continue;
    fewest = count;
    best = rest.some((line) => line.name === name)
      ? rest.map((line) =>
          line.name === name ? { ...line, quantity: line.quantity + 1 } : line,
        )
      : [{ name, price, quantity: 1 }, ...rest];
  }
  baskets.set(amount, best);
  return best;
}
export function productSales(days: Day[]) {
  const products = new Map<
    string,
    { name: string; pieces: number; value: number }
  >();
  for (const d of days)
    for (const sale of d.sales)
      for (const item of basket(sale.amount)) {
        const p = products.get(item.name) ?? {
          name: item.name,
          pieces: 0,
          value: 0,
        };
        p.pieces += item.quantity;
        p.value += item.price * item.quantity;
        products.set(item.name, p);
      }
  return [...products.values()];
}
export const gross = (r: Receipt) =>
  r.items.reduce((sum, line) => sum + line.quantity * line.price, 0);
export const time = (minute: number) =>
  String(Math.floor(minute / 60)).padStart(2, "0") +
  ":" +
  String(minute % 60).padStart(2, "0");

export function historyRows(snapshot: number, days: number) {
  const sample = sampleData(new Date(snapshot));
  const rows: Receipt[] = [];
  for (const [i, day] of sample.days.slice(0, days).entries()) {
    for (const s of day.sales) {
      const items = basket(s.amount);
      if (!items.length) throw new Error("Missing sample receipt items");
      const row: Receipt = {
        receipt: s.receipt,
        method: s.method,
        date: day.date,
        minute: s.minute,
        net: s.amount,
        status: s.method === "Utang" ? "On credit" : "Paid",
        items,
        adjustments: [],
      };
      // Dashboard sales already represent the retained merchandise.
      if (s.receipt === 3217) {
        row.status = "Partial return";
        row.items = [
          ...items,
          { name: "Instant coffee 3-in-1", quantity: 1, price: 1300 },
        ];
        row.adjustments = [
          {
            minute: Math.min(s.minute + 10, day.sales.at(-1)!.minute),
            description: "Cash refund · 1 coffee returned to stock",
            amount: 1300,
          },
        ];
      }
      rows.push(row);
    }
    // Fully reversed receipts have no remaining sales in the dashboard sample.
    if (i === 1) {
      rows.push(
        {
          receipt: 3199,
          date: day.date,
          minute: 1280,
          method: "Cash",
          net: 0,
          status: "Voided",
          items: [{ name: "Bottled water 500 ml", quantity: 10, price: 1500 }],
          adjustments: [
            {
              minute: 1282,
              amount: 15000,
              description: "Void · Wrong quantity entered",
            },
          ],
        },
        {
          receipt: 3198,
          date: day.date,
          minute: 1265,
          method: "Cash",
          net: 0,
          status: "Returned",
          items: [{ name: "Instant coffee 3-in-1", quantity: 3, price: 1300 }],
          adjustments: [
            {
              minute: 1270,
              amount: 1300,
              description: "Cash refund · 1 coffee returned to stock",
            },
            {
              minute: 1275,
              amount: 2600,
              description: "Cash refund · 2 damaged coffees, no restock",
            },
          ],
        },
      );
    }
  }
  return rows.sort(
    (a, b) =>
      b.date.localeCompare(a.date) ||
      b.minute - a.minute ||
      b.receipt - a.receipt,
  );
}

export function totals(rows: Receipt[]) {
  let original = 0,
    refunds = 0,
    voids = 0,
    net = 0;
  for (const r of rows) {
    const amount = gross(r);
    original += amount;
    if (r.status === "Voided") voids += amount;
    else refunds += amount - r.net;
    net += r.net;
  }
  return { original, refunds, voids, net };
}

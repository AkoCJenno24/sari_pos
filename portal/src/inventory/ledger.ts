import { parseAmount, seedCatalog, type Product } from "../products/catalog";
import { businessDate, type Day } from "../dashboard/data";

export const reasons = [
  "Damaged",
  "Expired",
  "Missing",
  "Count correction",
] as const;
export type Reason = (typeof reasons)[number];
export const payments = ["Cash", "GCash", "Maya"] as const;
export type Payment = (typeof payments)[number];
export type Line = {
  id: string;
  quantity: string;
  unit: "Piece" | "Pack" | "Box" | "Case";
  factor: string;
  cost: string;
  total: boolean;
  price: string;
};
export type Purchase = {
  reference: string;
  supplier: string;
  payment: Payment;
  total: number;
};
export type Movement = {
  id: string;
  name: string;
  at: number;
  kind: "Opening" | "Purchase" | Reason;
  before: number;
  after: number;
  value: number | null;
  balance: number | null;
  notes?: string;
  purchase?: Purchase;
  unit?: Line["unit"];
  factor?: number;
  quantity?: number;
  oldPrice?: number;
  newPrice?: number;
};
export type Ledger = { items: Product[]; moves: Movement[] };
export type Stock = {
  product: Product;
  value: number | null;
  average: number | null;
  latest: Movement | undefined;
  pack: Movement | undefined;
};
export const isLoss = (m: Movement) =>
  m.kind === "Damaged" || m.kind === "Expired" || m.kind === "Missing";
function safe(n: number) {
  if (!Number.isSafeInteger(n))
    throw Error("This quantity or amount is too large.");
  return n;
}
export function whole(text: string, minimum = 0) {
  const n = Number(text);
  if (!/^\d+$/.test(text.trim()) || !Number.isSafeInteger(n) || n < minimum)
    throw Error("Enter a whole number of " + minimum + " or more.");
  return n;
}
function money(text: string) {
  const n = parseAmount(text);
  if (!n) throw Error("Enter a positive amount with up to two decimal places.");
  return n;
}
// Display only. Changes to stock always use the exact total value.
export function average(value: number | null, n: number) {
  return value === null || n <= 0
    ? null
    : Number((BigInt(value) + BigInt(n) / 2n) / BigInt(n));
}
function opening(p: Product, at: number): Movement {
  const after = p.remaining!;
  const value = after === 0 ? 0 : p.cost === null ? null : safe(p.cost * after);
  return {
    id: p.id,
    name: p.name,
    at,
    kind: "Opening",
    before: 0,
    after,
    value,
    balance: value,
  };
}
export function createLedger(at: number, items = seedCatalog()): Ledger {
  return {
    items,
    moves: items.filter((p) => p.remaining !== null).map((p) => opening(p, at)),
  };
}
export function withCatalog(
  state: Ledger,
  items: Product[],
  at: number,
): Ledger {
  const moves = items
    .filter(
      (p) =>
        p.remaining !== null && !state.items.some((old) => old.id === p.id),
    )
    .map((p) => opening(p, at));
  return { items, moves: [...moves, ...state.moves] };
}
export function stocks(state: Ledger): Stock[] {
  const current = new Map<string, Movement>(),
    purchases = new Map<string, Movement>(),
    packs = new Map<string, Movement>();
  for (const m of state.moves) {
    if (!current.has(m.id)) current.set(m.id, m);
    if (m.purchase && !purchases.has(m.id)) purchases.set(m.id, m);
    if (m.factor && m.factor > 1 && !packs.has(m.id)) packs.set(m.id, m);
  }
  return state.items
    .filter((p) => !p.archived)
    .map((product) => {
      const { id, remaining } = product;
      const value = current.get(id)?.balance ?? null;
      return {
        product,
        value,
        average: average(value, remaining ?? 0),
        latest: purchases.get(id),
        pack: packs.get(id),
      };
    });
}
export function newLine(row: Stock): Line {
  return {
    id: row.product.id,
    quantity: "1",
    unit: row.pack?.unit ?? "Piece",
    factor: String(row.pack?.factor ?? ""),
    cost: "",
    total: false,
    price: "",
  };
}
export function preview(row: Stock, line: Line) {
  const p = row.product;
  if (p.remaining === null || p.archived || p.id !== line.id)
    throw Error("Choose a tracked product.");
  const quantity = whole(line.quantity, 1),
    factor = line.unit === "Piece" ? 1 : whole(line.factor, 2);
  const pieces = safe(quantity * factor),
    after = safe(p.remaining + pieces);
  const cost = safe(money(line.cost) * (line.total ? 1 : quantity));
  const balance =
    after <= 0
      ? 0
      : p.remaining === 0
        ? cost
        : p.remaining < 0 || row.value === null
          ? null
          : safe(row.value + cost);
  const oldTotal = row.latest?.value ?? p.cost;
  const oldPieces = row.latest ? row.latest.after - row.latest.before : 1;
  const increased =
    oldTotal !== null &&
    BigInt(cost) * BigInt(oldPieces) > BigInt(oldTotal) * BigInt(pieces);
  const price = increased && line.price.trim() ? money(line.price) : p.price;
  return {
    quantity,
    factor,
    pieces,
    after,
    cost,
    balance,
    increased,
    price,
    latest: average(cost, pieces)!,
    average: average(balance, after),
  };
}
export function receive(
  state: Ledger,
  lines: Line[],
  supplier: string,
  payment: Payment,
  at: number,
): Ledger {
  if (!lines.length || !payments.includes(payment))
    throw Error("Add products and select a payment method.");
  const rows = stocks(state),
    updated = new Map<string, Product>();
  const purchase: Purchase = {
    reference: "PO-" + String(state.moves.length + 1).padStart(4, "0"),
    supplier: supplier.trim(),
    payment,
    total: 0,
  };
  const moves = lines.map((line): Movement => {
    const row = rows.find((r) => r.product.id === line.id);
    if (!row || updated.has(line.id))
      throw Error("Choose each product only once.");
    const p = row.product,
      v = preview(row, line);
    purchase.total = safe(purchase.total + v.cost);
    updated.set(p.id, {
      ...p,
      used: true,
      remaining: v.after,
      price: v.price,
      cost: v.latest,
    });
    return {
      id: p.id,
      name: p.name,
      kind: "Purchase",
      at,
      before: p.remaining!,
      after: v.after,
      value: v.cost,
      balance: v.balance,
      purchase,
      unit: line.unit,
      factor: v.factor,
      quantity: v.quantity,
      oldPrice: p.price,
      newPrice: v.price,
    };
  });
  return {
    items: state.items.map((p) => updated.get(p.id) ?? p),
    moves: [...moves, ...state.moves],
  };
}
export function adjust(
  state: Ledger,
  id: string,
  reason: Reason | "Opening",
  input: string,
  notes: string,
  at: number,
  threshold = "",
): Ledger {
  const row = stocks(state).find((r) => r.product.id === id);
  if (!row) throw Error("Choose an active product.");
  const p = row.product;
  let move: Movement, updated: Product;
  if (reason === "Opening") {
    if (p.remaining !== null) throw Error("Stock is already tracked.");
    updated = {
      ...p,
      remaining: whole(input),
      threshold: threshold.trim() ? whole(threshold) : null,
      used: true,
    };
    move = opening(updated, at);
  } else {
    if (p.remaining === null || !reasons.includes(reason))
      throw Error("Choose a tracked product and reason.");
    const before = p.remaining;
    const after =
      reason === "Count correction" ? whole(input) : before - whole(input, 1);
    if (after < 0) throw Error("Loss exceeds available stock.");
    if (after === before) throw Error("The count has not changed.");
    const value =
      after < before && row.value !== null
        ? -Number((BigInt(row.value) * BigInt(before - after)) / BigInt(before))
        : null;
    const balance =
      after === 0
        ? 0
        : value === null || row.value === null
          ? null
          : row.value + value;
    move = {
      id,
      name: p.name,
      kind: reason,
      at,
      before,
      after,
      value,
      balance,
      notes: notes.trim(),
    };
    updated = { ...p, remaining: after, used: true };
  }
  return {
    items: state.items.map((item) => (item.id === id ? updated : item)),
    moves: [move, ...state.moves],
  };
}
export function applyMovements(days: Day[], moves: Movement[]) {
  const byDay = new Map(days.map((d) => [d.date, d]));
  for (const move of moves) {
    const day = byDay.get(businessDate(new Date(move.at)));
    if (!day) continue;
    if (isLoss(move)) {
      if (move.value === null) day.unknownLoss = true;
      else day.losses = safe(day.losses - move.value);
    }
    if (move.purchase?.payment === "Cash")
      day.cashPurchases = safe((day.cashPurchases ?? 0) + move.value!);
  }
}

export const categories = [
  "Drinks",
  "Snacks",
  "Coffee",
  "Canned Goods",
  "Noodles",
  "Personal Care",
  "Household",
  "Rice & Cooking",
] as const;
export type Category = (typeof categories)[number] | "";
export type Product = {
  id: string;
  name: string;
  category: Category;
  price: number;
  cost: number | null;
  barcode: string;
  remaining: number | null;
  threshold: number | null;
  favorite: boolean;
  archived: boolean;
  used: boolean;
  image: File | string | null;
};
type Seed = [
  string,
  Category,
  number,
  number | null,
  number | null,
  number | null,
  string,
];
const seeds: Seed[] = [
  ["Instant coffee 3-in-1", "Coffee", 1300, 950, 2, 10, "Kape"],
  ["Bottled water 500 ml", "Drinks", 1500, 1000, 6, 15, "Agos"],
  ["Sardines 155 g", "Canned Goods", 2800, 2200, 4, 10, "Isda"],
  ["Laundry soap", "Household", 2500, 1800, 3, 8, "Linis"],
  ["Corn chips", "Snacks", 1050, 750, 28, 10, "Krispi"],
  ["Pancit canton", "Noodles", 1800, 1350, 0, 5, "Canton"],
  ["Cooking oil", "Rice & Cooking", 6500, 5200, 18, 10, "Ginto"],
  ["Shampoo sachet", "Personal Care", 800, 600, 35, 10, "Silky"],
  ["Soy sauce sachet", "Rice & Cooking", 600, 450, 5, 12, "Toyo"],
  ["Orange juice", "Drinks", 2000, 1400, 13, 8, "Zest"],
  ["Milk crackers", "Snacks", 950, 700, null, null, "Gatas"],
  ["Corned beef", "Canned Goods", 4500, 3600, 12, 8, "Beef"],
  ["Black coffee", "Coffee", 700, 450, 32, 15, "Barako"],
  ["Cola 250 ml", "Drinks", 1800, 1250, 20, 10, "Cola"],
  ["Tuna flakes", "Canned Goods", 3800, 3000, 12, 8, "Tuna"],
  ["Potato crisps", "Snacks", 2200, 1700, 18, 8, "Chips"],
  ["Fabric conditioner", "Household", 900, 650, 30, 8, "Fresh"],
  ["Beef noodles", "Noodles", 1500, 1100, 16, 10, "Beef"],
  ["Hair conditioner", "Personal Care", 900, 600, 25, 10, "Bloom"],
  ["Vinegar", "Rice & Cooking", 2700, 2100, 10, 10, "Suka"],
  ["White rice 1 kg", "Rice & Cooking", 5800, 4900, 22, 10, "Bigas"],
  ["Hot chocolate", "Drinks", 1200, 850, 17, 10, "Cacao"],
  ["Peanut brittle", "Snacks", 1000, null, null, null, "Mani"],
  ["Chicken noodles", "Noodles", 1500, 1100, 12, 8, "Chicken"],
  ["Iced tea", "Drinks", 2500, 1800, 0, 6, "Tea"],
  ["Spicy tuna", "Canned Goods", 4000, 3200, 0, 5, "Tuna"],
];
export function seedCatalog(): Product[] {
  return seeds.map(
    ([name, category, price, cost, remaining, threshold, image], i) => ({
      id: "item-" + i,
      name,
      category,
      price,
      cost,
      remaining,
      threshold,
      image,
      barcode: String(4800000001000 + i),
      favorite: [0, 2, 5, 7, 14, 18].includes(i),
      archived: i >= 24,
      used: i !== 10 && i !== 22,
    }),
  );
}
export function dashboardStock(items: Product[]) {
  return items.flatMap(({ archived, name, remaining, threshold }) =>
    !archived && remaining !== null && (threshold !== null || remaining <= 0)
      ? [{ name, remaining, threshold: threshold ?? 0 }]
      : [],
  );
}
export function stockLabel(p: Product) {
  if (p.remaining === null) return "Untracked";
  if (p.remaining <= 0) return "Out of stock";
  return p.threshold !== null && p.remaining < p.threshold
    ? "Low stock"
    : "In stock";
}
export function parseAmount(value: string) {
  const match = /^([0-9]+)(?:\.([0-9]{1,2}))?$/.exec(value.trim());
  if (!match) return null;
  const n = Number(match[1] + (match[2] ?? "").padEnd(2, "0"));
  return n > 0 && Number.isSafeInteger(n) ? n : null;
}
function count(value: string) {
  return /^\d+$/.test(value.trim()) && Number.isSafeInteger(Number(value))
    ? Number(value)
    : null;
}
export type Draft = {
  name: string;
  category: Category;
  price: string;
  cost: string;
  barcode: string;
  favorite: boolean;
  tracked: boolean;
  opening: string;
  threshold: string;
  image: Product["image"];
};
function decimal(n?: number | null) {
  return n == null
    ? ""
    : Math.floor(n / 100) + "." + String(n % 100).padStart(2, "0");
}
export function draftFor(p?: Product): Draft {
  return {
    name: p?.name ?? "",
    category: p?.category ?? "",
    price: decimal(p?.price),
    cost: decimal(p?.cost),
    barcode: p?.barcode ?? "",
    favorite: p?.favorite ?? false,
    tracked: p?.remaining != null,
    opening: String(p?.remaining ?? ""),
    threshold: String(p?.threshold ?? ""),
    image: p?.image ?? null,
  };
}
export function validate(d: Draft, items: Product[], p?: Product) {
  const errors: Partial<Record<keyof Draft, string>> = {};
  const name = d.name.trim(),
    barcode = d.barcode.trim(),
    price = parseAmount(d.price),
    cost = parseAmount(d.cost);
  const others = items.filter((item) => item.id !== p?.id);
  if (!name) errors.name = "Enter a product name.";
  else if (
    others.some((item) => item.name.toLowerCase() === name.toLowerCase())
  )
    errors.name = "This product name is already in use.";
  if (barcode && others.some((item) => item.barcode === barcode))
    errors.barcode = "This barcode is already in use.";
  if (!price)
    errors.price = "Enter a positive price with up to two decimal places.";
  if (!p && d.cost.trim() && !cost)
    errors.cost = "Enter a positive cost with up to two decimal places.";
  const tracked = p ? p.remaining !== null : d.tracked;
  const remaining = p ? p.remaining : tracked ? count(d.opening) : null;
  if (
    !p &&
    remaining !== null &&
    cost !== null &&
    !Number.isSafeInteger(remaining * cost)
  )
    errors.opening = "Opening stock value is too large.";
  const threshold = tracked ? count(d.threshold) : null;
  if (tracked && remaining === null)
    errors.opening = "Enter a whole number, including zero.";
  if (tracked && d.threshold.trim() && threshold === null)
    errors.threshold = "Enter zero or a positive whole number.";
  if (Object.keys(errors).length || price === null) return { errors };
  const product: Product = {
    id: p?.id ?? crypto.randomUUID(),
    name,
    barcode,
    price,
    cost: p ? p.cost : cost,
    category: d.category,
    image: d.image,
    remaining,
    threshold,
    favorite: d.favorite,
    archived: false,
    used: p ? p.used || p.price !== price : tracked,
  };
  return { errors, product };
}
export const sorts = {
  default: "Catalog order",
  name: "Name A–Z",
  "-name": "Name Z–A",
  price: "Price low to high",
  "-price": "Price high to low",
  remaining: "Stock low to high",
  "-remaining": "Stock high to low",
};
export type Sort = keyof typeof sorts;
export function findProducts(
  items: Product[],
  tab: string,
  query: string,
  category: string,
  sort: Sort,
) {
  const q = query.trim().toLowerCase();
  const result = items.filter(
    (p) =>
      p.archived === (tab === "Archived") &&
      (tab !== "Favorites" || p.favorite) &&
      (!category || p.category === category) &&
      [p.name, p.barcode, p.category].some((v) => v.toLowerCase().includes(q)),
  );
  if (sort === "default") return result;
  const key = sort.replace("-", "") as "name" | "price" | "remaining";
  const direction = sort.startsWith("-") ? -1 : 1;
  return result.sort((a, b) => {
    if (key === "name") return direction * a.name.localeCompare(b.name);
    const x = a[key],
      y = b[key];
    if (x === null || y === null)
      return Number(x === null) - Number(y === null);
    return direction * (x - y);
  });
}

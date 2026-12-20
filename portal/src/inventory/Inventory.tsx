import { useState } from "react";
import { toast } from "sonner";
import {
  PackagePlus,
  SlidersHorizontal,
  Boxes,
  TriangleAlert,
  PackageX,
  Wallet,
  ArrowUpDown,
  Ellipsis,
  History as Clock,
  Search,
} from "lucide-react";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import {
  Table,
  TableHeader,
  TableRow,
  TableHead,
  TableBody,
  TableCell,
} from "@/components/ui/table";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuItem,
  DropdownMenuContent,
} from "@/components/ui/dropdown-menu";
import { Picker } from "@/components/Picker";
import { Artwork } from "../products/Artwork";
import { stockLabel, categories } from "../products/catalog";
import { pesos } from "../dashboard/data";
import { stocks, type Ledger, type Stock } from "./ledger";
import { Receive, Adjust } from "./Operations";
import { History } from "./History";
import { Pager } from "./Pager";

type Sort = "Product" | "On hand" | "Avg cost" | "Stock value";
type Operation = { kind: "receive" | "adjust"; selected?: Stock };
const tones = {
  "In stock": "bg-emerald-50 text-emerald-800",
  "Low stock": "bg-amber-50 text-amber-800",
  "Out of stock": "bg-red-50 text-red-800",
  Untracked: "bg-muted text-muted-foreground",
};
function amount(value: number | null, untracked: boolean) {
  return untracked ? "—" : value === null ? "Unknown" : pesos(value);
}
export default function Inventory({
  ledger,
  commit,
}: {
  ledger: Ledger;
  commit: (next: Ledger) => void;
}) {
  const [operation, open] = useState<Operation>();
  const [history, showHistory] = useState<string | null>(null);
  const [status, setStatus] = useState(""),
    [category, setCategory] = useState(""),
    [query, setQuery] = useState("");
  const [page, setPage] = useState(1);
  const [sort, setSort] = useState<Sort | null>(null),
    [desc, setDesc] = useState(false);
  const rows = stocks(ledger);
  const tracked = rows.filter((r) => r.product.remaining !== null);
  const unknown = tracked.filter((r) => r.value === null).length;
  const value = tracked.reduce((sum, r) => sum + BigInt(r.value ?? 0), 0n);
  const cards = [
    [
      "Stock value",
      value <= BigInt(Number.MAX_SAFE_INTEGER)
        ? pesos(Number(value))
        : "Above range",
      Wallet,
      "",
      unknown ? unknown + " missing cost" : "Known costs",
    ],
    [
      "Tracked products",
      tracked.length,
      Boxes,
      "Tracked",
      rows.length - tracked.length + " untracked",
    ],
    [
      "Low stock",
      rows.filter((r) => stockLabel(r.product) === "Low stock").length,
      TriangleAlert,
      "Low stock",
      "Below threshold",
    ],
    [
      "Out of stock",
      tracked.filter((r) => r.product.remaining! <= 0).length,
      PackageX,
      "Out of stock",
      "No stock left",
    ],
  ] as const;
  const matches = rows.filter(
    ({ product: p }) =>
      (!status ||
        (status === "Tracked"
          ? p.remaining !== null
          : stockLabel(p) === status)) &&
      (!category || p.category === category) &&
      [p.name, p.barcode, p.category].some((s) =>
        s.toLowerCase().includes(query.trim().toLowerCase()),
      ),
  );
  if (sort)
    matches.sort((a, b) => {
      const sign = desc ? -1 : 1;
      if (sort === "Product")
        return sign * a.product.name.localeCompare(b.product.name);
      const key = (r: Stock) =>
        sort === "On hand"
          ? r.product.remaining
          : sort === "Avg cost"
            ? r.average
            : r.value;
      const left = key(a),
        right = key(b);
      return left === null || right === null
        ? Number(left === null) - Number(right === null)
        : sign * (left - right);
    });
  const current = Math.min(page, Math.max(1, Math.ceil(matches.length / 12)));
  function filter(next: string) {
    setStatus(next);
    setCategory("");
    setQuery("");
    setPage(1);
    showHistory(null);
  }
  function heading(title: Sort) {
    return (
      <TableHead
        className={
          (title === "Product" ? "" : "text-right ") +
          (title === "Avg cost"
            ? "hidden lg:table-cell"
            : title === "Stock value"
              ? "hidden sm:table-cell"
              : "")
        }
        aria-sort={
          sort === title ? (desc ? "descending" : "ascending") : "none"
        }
      >
        <button
          className="inline-flex items-center gap-1 py-2"
          onClick={() => {
            setDesc(title === sort && !desc);
            setSort(title);
            setPage(1);
          }}
        >
          {title}
          <ArrowUpDown className="size-3" />
        </button>
      </TableHead>
    );
  }
  function save(next: Ledger) {
    commit(next);
    open(undefined);
    toast.success(
      next.moves[0].purchase
        ? "Purchase recorded"
        : next.moves[0].kind === "Opening"
          ? "Tracking enabled"
          : "Stock adjusted",
    );
  }
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Inventory
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Monitor stock levels and review movements.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Button
            variant="outline"
            className="h-10"
            disabled={!tracked.length}
            onClick={() => open({ kind: "adjust" })}
          >
            <SlidersHorizontal />
            Adjust stock
          </Button>
          <Button
            className="h-10"
            disabled={!tracked.length}
            onClick={() => open({ kind: "receive" })}
          >
            <PackagePlus />
            Receive stock
          </Button>
        </div>
      </div>
      <div className="grid grid-cols-2 gap-3 lg:gap-5 xl:grid-cols-4">
        {cards.map(([title, number, Icon, key, hint]) => (
          <Card
            key={title}
            className={
              "gap-0 p-0 transition-shadow hover:shadow-md " +
              (key && status === key && history === null
                ? "ring-emerald-600"
                : "")
            }
          >
            <button
              className="flex h-full flex-col items-start gap-2 p-3 text-left sm:p-5"
              onClick={() => filter(status === key ? "" : key)}
            >
              <span className="flex w-full items-center justify-between gap-1 max-sm:min-h-8 max-sm:items-start text-xs font-medium text-muted-foreground sm:text-sm">
                {title}
                <Icon
                  className={
                    "size-4 shrink-0 " +
                    (key === "Low stock"
                      ? "text-amber-600"
                      : key === "Out of stock"
                        ? "text-red-600"
                        : "")
                  }
                />
              </span>
              <span className="text-lg font-semibold tracking-tight wrap-anywhere sm:text-2xl">
                {number}
              </span>
              <span
                className={
                  "mt-auto text-xs " +
                  (!key && unknown ? "text-amber-800" : "text-muted-foreground")
                }
              >
                {hint}
              </span>
            </button>
          </Card>
        ))}
      </div>
      <Tabs
        value={history === null ? "stock" : "history"}
        onValueChange={(v) => showHistory(v === "stock" ? null : "")}
      >
        <TabsList
          variant="line"
          className="h-10 w-full justify-start gap-1 border-b sm:gap-4"
        >
          <TabsTrigger className="flex-none text-xs sm:text-sm" value="stock">
            Stock overview
          </TabsTrigger>
          <TabsTrigger className="flex-none text-xs sm:text-sm" value="history">
            Movement history
          </TabsTrigger>
        </TabsList>
      </Tabs>
      {history !== null ? (
        <History ledger={ledger} initial={history} />
      ) : (
        <>
          <div className="flex flex-wrap gap-2 sm:gap-3">
            <div className="relative min-w-0 flex-[1_1_100%] lg:flex-[1_1_220px]">
              <Search className="absolute top-3 left-3 size-4 text-muted-foreground" />
              <Input
                className="h-10 bg-background pl-9"
                type="search"
                placeholder="Name, category or barcode"
                aria-label="Search inventory"
                value={query}
                onChange={(e) => {
                  setQuery(e.target.value);
                  setPage(1);
                }}
              />
            </div>
            <div className="flex w-full gap-2 sm:w-auto">
              <Picker
                label="Category"
                value={category}
                options={{
                  "": "All categories",
                  ...Object.fromEntries(categories.map((c) => [c, c])),
                }}
                change={(v) => {
                  setCategory(v);
                  setPage(1);
                }}
              />
              <Picker
                label="Stock status"
                value={status}
                options={{
                  "": "All statuses",
                  Tracked: "Tracked",
                  ...Object.fromEntries(Object.keys(tones).map((k) => [k, k])),
                }}
                change={(v) => {
                  setStatus(v);
                  setPage(1);
                }}
              />
            </div>
          </div>
          {matches.length === 0 ? (
            <Card className="items-center p-8">
              <p>No matching products.</p>
              <Button variant="outline" onClick={() => filter("")}>
                Clear filters
              </Button>
            </Card>
          ) : (
            <>
              <div className="min-w-0 overflow-hidden rounded-xl border bg-background">
                <Table>
                  <TableHeader className="bg-muted/50">
                    <TableRow>
                      {heading("Product")}
                      {heading("On hand")}
                      {heading("Avg cost")}
                      {heading("Stock value")}
                      <TableHead className="hidden text-center lg:table-cell">
                        Status
                      </TableHead>
                      <TableHead className="text-right">
                        <span className="sr-only">Actions</span>
                      </TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {matches
                      .slice((current - 1) * 12, current * 12)
                      .map((r) => {
                        const p = r.product,
                          label = stockLabel(p),
                          untracked = p.remaining === null;
                        const badge = (
                          <Badge variant="secondary" className={tones[label]}>
                            {label}
                          </Badge>
                        );
                        return (
                          <TableRow key={p.id}>
                            <TableCell className="whitespace-normal">
                              <div className="flex items-center gap-3">
                                <div className="hidden size-11 shrink-0 overflow-hidden rounded-lg sm:block">
                                  <Artwork {...p} />
                                </div>
                                <div className="grid gap-1">
                                  <button
                                    className="text-left font-medium wrap-anywhere hover:underline"
                                    title="View movements"
                                    onClick={() => showHistory(p.id)}
                                    disabled={untracked}
                                  >
                                    {p.name}
                                  </button>
                                  <span className="hidden text-xs text-muted-foreground lg:block">
                                    {p.category || "Uncategorized"}
                                  </span>
                                  <span className="lg:hidden">{badge}</span>
                                </div>
                              </div>
                            </TableCell>
                            <TableCell className="text-right">
                              <strong className="font-medium">
                                {p.remaining ?? "—"}
                              </strong>
                              {p.threshold !== null && (
                                <div className="text-xs text-muted-foreground">
                                  Min {p.threshold}
                                </div>
                              )}
                            </TableCell>
                            <TableCell className="hidden text-right lg:table-cell">
                              {amount(
                                r.average,
                                untracked || p.remaining === 0,
                              )}
                            </TableCell>
                            <TableCell className="hidden text-right sm:table-cell">
                              {amount(r.value, untracked)}
                            </TableCell>
                            <TableCell className="hidden text-center lg:table-cell">
                              {badge}
                            </TableCell>
                            <TableCell className="text-right">
                              <DropdownMenu>
                                <DropdownMenuTrigger
                                  aria-label={"Actions for " + p.name}
                                  render={
                                    <Button
                                      variant="ghost"
                                      size="icon"
                                      className="size-9"
                                    />
                                  }
                                >
                                  <Ellipsis />
                                </DropdownMenuTrigger>
                                <DropdownMenuContent
                                  align="end"
                                  className="w-52"
                                >
                                  {!untracked && (
                                    <div className="space-y-1 border-b p-2 text-xs text-muted-foreground lg:hidden">
                                      <p>Avg cost {amount(r.average, false)}</p>
                                      <p>
                                        Stock value {amount(r.value, false)}
                                      </p>
                                    </div>
                                  )}
                                  {!untracked && (
                                    <DropdownMenuItem
                                      onClick={() =>
                                        open({ kind: "receive", selected: r })
                                      }
                                    >
                                      <PackagePlus />
                                      Receive stock
                                    </DropdownMenuItem>
                                  )}
                                  <DropdownMenuItem
                                    onClick={() =>
                                      open({ kind: "adjust", selected: r })
                                    }
                                  >
                                    <SlidersHorizontal />
                                    {untracked
                                      ? "Enable tracking"
                                      : "Adjust stock"}
                                  </DropdownMenuItem>
                                  {!untracked && (
                                    <DropdownMenuItem
                                      onClick={() => showHistory(p.id)}
                                    >
                                      <Clock />
                                      Movement history
                                    </DropdownMenuItem>
                                  )}
                                </DropdownMenuContent>
                              </DropdownMenu>
                            </TableCell>
                          </TableRow>
                        );
                      })}
                  </TableBody>
                </Table>
              </div>
              <Pager page={current} count={matches.length} setPage={setPage} />
            </>
          )}
        </>
      )}
      {operation &&
        (operation.kind === "receive" ? (
          <Receive
            ledger={ledger}
            rows={rows}
            selected={operation.selected}
            save={save}
            close={() => open(undefined)}
          />
        ) : (
          <Adjust
            ledger={ledger}
            rows={rows}
            selected={operation.selected}
            save={save}
            close={() => open(undefined)}
          />
        ))}
    </>
  );
}

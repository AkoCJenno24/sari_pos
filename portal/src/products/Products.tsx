import { useState, type Dispatch, type SetStateAction } from "react";
import {
  Plus,
  Search,
  LayoutGrid,
  List,
  Star,
  Ellipsis,
  Archive,
  RotateCcw,
  Trash2,
  Pencil,
  Eye,
  ArrowUpDown,
  ChevronLeft,
  ChevronRight,
  PackageOpen,
  X,
} from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import {
  Pagination,
  PaginationContent,
  PaginationItem,
} from "@/components/ui/pagination";
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
} from "@/components/ui/dropdown-menu";
import { Picker } from "@/components/Picker";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  Tooltip,
  TooltipTrigger,
  TooltipContent,
} from "@/components/ui/tooltip";
import { Editor, Confirm } from "./Editor";
import { Artwork, CategoryTag } from "./Artwork";
import {
  categories,
  stockLabel,
  findProducts,
  sorts,
  type Product,
  type Sort,
} from "./catalog";
import { pesos } from "../dashboard/data";

function Stock({ p }: { p: Product }) {
  const label = stockLabel(p);
  const tone = {
    "In stock": "text-emerald-700",
    "Low stock": "text-amber-700",
    "Out of stock": "text-red-700",
    Untracked: "text-muted-foreground",
  }[label];
  return (
    <span
      className={"inline-flex items-center gap-1.5 text-xs font-medium " + tone}
    >
      <span className="size-1.5 shrink-0 rounded-full bg-current" />
      {p.remaining !== null && p.remaining > 0 ? p.remaining + " · " : ""}
      {label}
    </span>
  );
}
type Modal =
  | { action: "add" }
  | { action: "details" | "edit" | "archive" | "delete"; p: Product };
const pageSize = 12;
export default function Products({
  items,
  setItems,
}: {
  items: Product[];
  setItems: Dispatch<SetStateAction<Product[]>>;
}) {
  const [tab, setTab] = useState("All products");
  const [query, setQuery] = useState("");
  const [category, setCategory] = useState("");
  const [sort, setSort] = useState<Sort>("default");
  const [table, setTable] = useState(false);
  const [page, setPage] = useState(1);
  const [modal, setModal] = useState<Modal | null>(null);
  const matches = findProducts(items, tab, query, category, sort);
  const pages = Math.max(1, Math.ceil(matches.length / pageSize));
  const current = Math.min(page, pages);
  const first = (current - 1) * pageSize;
  const rows = matches.slice(first, first + pageSize);
  const active = items.filter((p) => !p.archived);
  const counts = {
    "All products": active.length,
    Favorites: active.filter((p) => p.favorite).length,
    Archived: items.length - active.length,
  };
  const close = () => setModal(null);
  function reset() {
    setCategory("");
    setQuery("");
    setTab("All products");
    setSort("default");
    setPage(1);
  }
  function replace(p: Product) {
    setItems((old) => old.map((item) => (item.id === p.id ? p : item)));
  }
  function save(p: Product) {
    if (modal?.action === "add") {
      setItems((old) => [p, ...old]);
      reset();
      toast.success("Product added");
    } else {
      replace(p);
      toast.success("Changes saved");
    }
    close();
  }
  function remove(p: Product, deleting: boolean) {
    if (deleting && p.used) {
      toast.error(
        "Products with history cannot be deleted. Archive after resolving stock.",
      );
      return;
    }
    if (!deleting && p.remaining !== null && p.remaining !== 0) {
      toast.error("Resolve the remaining stock before archiving.");
      return;
    }
    if (deleting) setItems((old) => old.filter((item) => item.id !== p.id));
    else replace({ ...p, archived: true });
    toast.success(deleting ? "Product deleted" : "Product archived");
    close();
  }
  function favorite(p: Product) {
    if (p.archived) return null;
    return (
      <Button
        variant="ghost"
        size="icon"
        aria-label={"Favorite " + p.name}
        aria-pressed={p.favorite}
        className="size-9 rounded-full bg-background/90 hover:bg-background"
        onClick={() => replace({ ...p, favorite: !p.favorite })}
      >
        <Star
          className={
            p.favorite
              ? "fill-amber-400 text-amber-500"
              : "text-muted-foreground"
          }
        />
      </Button>
    );
  }
  function actions(p: Product) {
    const blocked = p.remaining !== null && p.remaining !== 0;
    return (
      <DropdownMenu>
        <DropdownMenuTrigger
          aria-label={"Actions for " + p.name}
          render={
            <Button
              size="icon"
              variant="ghost"
              className="size-9 rounded-full bg-background/90 hover:bg-background"
            />
          }
        >
          <Ellipsis />
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end" className="w-56">
          <DropdownMenuItem onClick={() => setModal({ action: "details", p })}>
            <Eye />
            View details
          </DropdownMenuItem>
          {p.archived ? (
            <DropdownMenuItem
              onClick={() => {
                replace({ ...p, archived: false });
                toast.success("Product restored");
              }}
            >
              <RotateCcw />
              Restore
            </DropdownMenuItem>
          ) : (
            <>
              <DropdownMenuItem onClick={() => setModal({ action: "edit", p })}>
                <Pencil />
                Edit product
              </DropdownMenuItem>
              <DropdownMenuItem
                disabled={blocked}
                onClick={() => setModal({ action: "archive", p })}
              >
                <Archive />
                Archive
              </DropdownMenuItem>
              {blocked && (
                <p className="px-2 pb-2 text-xs text-muted-foreground">
                  Resolve stock before archiving.
                </p>
              )}
            </>
          )}
          <DropdownMenuSeparator />
          <DropdownMenuItem
            disabled={p.used}
            variant="destructive"
            onClick={() => setModal({ action: "delete", p })}
          >
            <Trash2 />
            Delete
          </DropdownMenuItem>
          {p.used && (
            <p className="px-2 pb-1 text-xs text-muted-foreground">
              Products with history can’t be deleted.
            </p>
          )}
        </DropdownMenuContent>
      </DropdownMenu>
    );
  }
  function heading(key: "name" | "price" | "remaining", title: string) {
    const desc = sort === "-" + key;
    return (
      <TableHead
        className={key === "remaining" ? "hidden sm:table-cell" : ""}
        aria-sort={sort === key ? "ascending" : desc ? "descending" : "none"}
      >
        <button
          className="flex items-center gap-1 py-2"
          onClick={() => {
            setSort(sort === key ? (("-" + key) as Sort) : key);
            setPage(1);
          }}
        >
          {title}
          <ArrowUpDown className="size-3" />
        </button>
      </TableHead>
    );
  }
  return (
    <>
      <div className="grid grid-cols-[1fr_auto] items-center gap-x-2 gap-y-1">
        <div className="contents">
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Products
          </h1>
          <p className="col-span-2 row-start-2 text-sm text-muted-foreground">
            Changes reset on refresh or sign-out.
          </p>
        </div>
        <Button
          className="col-start-2 row-start-1 h-11 bg-emerald-700 px-4 text-white hover:bg-emerald-800"
          onClick={() => setModal({ action: "add" })}
        >
          <Plus />
          Add product
        </Button>
      </div>
      <div className="flex flex-wrap items-center gap-2 sm:gap-3">
        <div className="relative min-w-0 flex-[1_1_176px]">
          <Search className="absolute top-3 left-3 size-4 text-muted-foreground" />
          <Input
            type="search"
            className="h-10 bg-background pl-9"
            placeholder="Name or barcode"
            aria-label="Search products"
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setPage(1);
            }}
          />
        </div>
        <div className="order-3 flex w-full gap-2 sm:order-none sm:w-auto sm:gap-3">
          <Picker
            label="Filter category"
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
            label="Sort products"
            value={sort}
            options={sorts}
            change={(v) => {
              setSort(v as Sort);
              setPage(1);
            }}
          />
        </div>
        <div className="flex rounded-lg border bg-background p-0.5">
          {[LayoutGrid, List].map((Icon, i) => {
            const label = i ? "Table view" : "Grid view";
            return (
              <Tooltip key={label}>
                <TooltipTrigger
                  delay={350}
                  render={
                    <Button
                      variant={table === !!i ? "secondary" : "ghost"}
                      size="icon"
                      className="size-8.5"
                      aria-label={label}
                      aria-pressed={table === !!i}
                      onClick={() => setTable(!!i)}
                    />
                  }
                >
                  <Icon />
                </TooltipTrigger>
                <TooltipContent>{label}</TooltipContent>
              </Tooltip>
            );
          })}
        </div>
      </div>
      <div className="flex flex-wrap items-center justify-between gap-2 border-b">
        <Tabs
          value={tab}
          onValueChange={(v) => {
            setTab(String(v));
            setPage(1);
          }}
        >
          <TabsList variant="line" className="h-10 gap-1 sm:gap-4">
            {Object.entries(counts).map(([key, n]) => (
              <TabsTrigger
                key={key}
                value={key}
                className="gap-1 px-1 text-xs sm:gap-2 sm:px-2 sm:text-sm"
              >
                {key}
                <span className="rounded-md bg-muted px-1 text-[11px] tabular-nums">
                  {n}
                </span>
              </TabsTrigger>
            ))}
          </TabsList>
        </Tabs>
        {(query || category) && (
          <Button variant="ghost" size="sm" onClick={reset}>
            <X />
            Clear filters
          </Button>
        )}
      </div>
      {!rows.length ? (
        <Card className="items-center gap-3 py-12">
          <PackageOpen className="size-9 text-muted-foreground" />
          <h2 className="font-medium">
            {query || category
              ? "No matching products"
              : tab === "Archived"
                ? "No archived products yet"
                : tab === "Favorites"
                  ? "No favorites yet"
                  : "No products yet"}
          </h2>
          <Button variant="outline" onClick={reset}>
            Show all products
          </Button>
        </Card>
      ) : table ? (
        <Card className="min-w-0 py-0">
          <Table>
            <TableHeader>
              <TableRow>
                {heading("name", "Product")}
                <TableHead className="hidden xl:table-cell">Category</TableHead>
                {heading("price", "Price")}
                {heading("remaining", "Stock")}
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {rows.map((p) => (
                <TableRow key={p.id}>
                  <TableCell>
                    <button
                      className="flex items-center gap-3 text-left"
                      onClick={() => setModal({ action: "details", p })}
                    >
                      <div className="hidden size-12 shrink-0 overflow-hidden rounded-md sm:block">
                        <Artwork {...p} />
                      </div>
                      <span className="max-w-36 whitespace-normal wrap-anywhere sm:max-w-60">
                        {p.name}
                        <span className="hidden text-xs text-muted-foreground sm:block">
                          {p.barcode}
                        </span>
                        <span className="block sm:hidden">
                          <Stock p={p} />
                        </span>
                      </span>
                    </button>
                  </TableCell>
                  <TableCell className="hidden xl:table-cell">
                    <CategoryTag category={p.category} />
                  </TableCell>
                  <TableCell className="max-sm:max-w-24 max-sm:whitespace-normal max-sm:wrap-anywhere">
                    {pesos(p.price)}
                  </TableCell>
                  <TableCell className="hidden sm:table-cell">
                    <Stock p={p} />
                  </TableCell>
                  <TableCell>
                    <div className="flex justify-end">
                      {favorite(p)}
                      {actions(p)}
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </Card>
      ) : (
        <div className="@container">
          <div className="grid gap-3 @[320px]:grid-cols-2 @[570px]:grid-cols-3 @[850px]:grid-cols-4 @[850px]:gap-5 @[1260px]:grid-cols-5">
            {rows.map((p) => (
              <Card
                key={p.id}
                className="group relative gap-0 py-0 transition-shadow hover:shadow-md focus-within:ring-2"
              >
                <div className="flex h-full min-w-0 flex-col text-left">
                  <div className="aspect-square w-full overflow-hidden">
                    <Artwork {...p} />
                  </div>
                  <div className="flex w-full flex-1 flex-col items-start gap-1.5 p-3 sm:p-4">
                    <CategoryTag category={p.category} />
                    <h2 className="mb-auto line-clamp-2 font-medium wrap-anywhere sm:text-base">
                      <button
                        className="text-left after:absolute after:inset-0"
                        onClick={() => setModal({ action: "details", p })}
                      >
                        <span className="sr-only">View </span>
                        {p.name}
                      </button>
                    </h2>
                    <span className="w-full text-lg font-semibold tracking-tight wrap-anywhere">
                      {pesos(p.price)}
                    </span>
                    <Stock p={p} />
                  </div>
                </div>
                <div className="absolute top-1.5 left-1.5 sm:top-2 sm:left-2">
                  {favorite(p)}
                </div>
                <div className="absolute top-1.5 right-1.5 sm:top-2 sm:right-2">
                  {actions(p)}
                </div>
              </Card>
            ))}
          </div>
        </div>
      )}
      {!!rows.length && (
        <div className="flex flex-wrap items-center justify-between gap-3">
          <p className="text-sm text-muted-foreground" aria-live="polite">
            Showing {first + 1}–{first + rows.length} of {matches.length}
          </p>
          <Pagination className="mx-0 w-auto">
            <PaginationContent>
              {[
                current - 1,
                ...Array.from({ length: pages }, (_, i) => i + 1).filter(
                  (n) => Math.abs(n - current) < 3,
                ),
                current + 1,
              ].map((n, i, list) => {
                const prev = i === 0,
                  next = i === list.length - 1;
                return (
                  <PaginationItem key={i}>
                    <Button
                      size="icon"
                      variant={n === current ? "outline" : "ghost"}
                      aria-current={n === current ? "page" : undefined}
                      aria-label={
                        prev
                          ? "Previous page"
                          : next
                            ? "Next page"
                            : "Page " + n
                      }
                      disabled={n < 1 || n > pages}
                      onClick={() => {
                        setPage(n);
                        window.scrollTo(0, 0);
                      }}
                    >
                      {prev ? <ChevronLeft /> : next ? <ChevronRight /> : n}
                    </Button>
                  </PaginationItem>
                );
              })}
            </PaginationContent>
          </Pagination>
        </div>
      )}
      {modal &&
        (modal.action === "delete" || modal.action === "archive" ? (
          <Confirm
            title={
              (modal.action === "delete" ? "Delete " : "Archive ") +
              modal.p.name +
              "?"
            }
            description={
              modal.action === "delete"
                ? "This removes the unused sample product for this session."
                : "You can restore this product from Archived."
            }
            action={modal.action === "delete" ? "Delete" : "Archive"}
            close={close}
            confirm={() => remove(modal.p, modal.action === "delete")}
          />
        ) : (
          <Editor
            items={items}
            product={modal.action === "add" ? undefined : modal.p}
            details={modal.action === "details"}
            close={close}
            save={save}
          />
        ))}
    </>
  );
}

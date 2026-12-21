import { NoMatches } from "@/components/NoMatches";
import { useState } from "react";
import {
  Users,
  Wallet,
  UserRoundCheck,
  HandCoins,
  Search,
  Plus,
  ChevronRight,
  Pencil,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
} from "@/components/ui/sheet";
import { toast } from "sonner";
import {
  balance,
  collected,
  collection,
  channels,
  type Account,
} from "./accounts";
import { pesos, businessDate, dateLabel } from "../dashboard/data";
import { parseAmount } from "../products/catalog";

const primary = "h-11 bg-emerald-700 text-white hover:bg-emerald-800";
const date = (at: number) => dateLabel(businessDate(new Date(at)));
const filters = ["All", "With utang", "Settled"];
type Mode = "details" | "edit" | "payment";
export default function Customers({
  accounts,
  commit,
}: {
  accounts: Account[];
  commit: (next: Account[]) => void;
}) {
  const [query, search] = useState("");
  const [opened] = useState(Date.now);
  const [filter, select] = useState("All");
  const [index, setIndex] = useState<number | null>(null);
  const [mode, setMode] = useState<Mode>("details");
  const [name, rename] = useState("");
  const [raw, enter] = useState("");
  const [method, choose] = useState<(typeof channels)[number]>("Cash");
  const current = index === null ? undefined : accounts[index];
  const due = current ? balance(current) : 0;
  const received = parseAmount(raw);
  const preview =
    received && due ? collection(due, received, method, opened) : null;
  const clean = name.trim().replace(/\s+/g, " ");
  const duplicate = accounts.some(
    (a, i) => i !== index && a.name.toLowerCase() === clean.toLowerCase(),
  );
  const rows = accounts.map((a, i) => ({ ...a, i, due: balance(a) }));
  const visible = rows.filter(
    (a) =>
      a.name.toLowerCase().includes(query.trim().toLowerCase()) &&
      (filter === "All" || (filter === "With utang" ? a.due > 0 : !a.due)),
  );
  function open(i: number, next: Mode) {
    setIndex(i);
    setMode(next);
    rename(accounts[i]?.name ?? "");
    enter("");
    choose("Cash");
  }
  function save(a: Account, message: string) {
    if (index === null) return;
    const next = [...accounts];
    next[index] = a;
    commit(next);
    setMode("details");
    toast.success(message);
  }
  const cards = [
    ["Total customers", accounts.length, Users, "bg-blue-50 text-blue-700"],
    [
      "Outstanding utang",
      pesos(rows.reduce((s, a) => s + a.due, 0)),
      Wallet,
      "bg-amber-50 text-amber-700",
    ],
    [
      "With a balance",
      rows.filter((a) => a.due).length,
      UserRoundCheck,
      "bg-violet-50 text-violet-700",
    ],
    [
      "Collected this month",
      pesos(
        collected(
          accounts,
          new Date(
            Math.max(opened, ...accounts.map((a) => a.history[0]?.at ?? 0)),
          ),
        ),
      ),
      HandCoins,
      "bg-emerald-50 text-emerald-700",
    ],
  ] as const;
  return (
    <>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
            Customers
          </h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Track utang and review collections. Changes reset on refresh.
          </p>
        </div>
        <Button
          className={primary}
          onClick={() => open(accounts.length, "edit")}
        >
          <Plus />
          Add customer
        </Button>
      </div>
      <div className="grid grid-cols-2 gap-3 xl:grid-cols-4">
        {cards.map(([label, value, Icon, color]) => (
          <div
            key={label}
            className="rounded-xl border bg-card p-3 shadow-xs sm:p-5"
          >
            <div className="flex min-h-10 items-center justify-between gap-1 text-xs font-medium text-muted-foreground sm:text-sm">
              {label}
              <span
                className={
                  "grid size-7 shrink-0 place-items-center rounded-lg " + color
                }
              >
                <Icon className="size-4" />
              </span>
            </div>
            <p className="mt-2 text-lg font-semibold tracking-tight wrap-anywhere sm:text-2xl">
              {value}
            </p>
          </div>
        ))}
      </div>
      <section className="rounded-xl border bg-card text-sm shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-3 p-3 sm:p-5">
          <div className="relative w-full sm:max-w-xs">
            <Search className="absolute top-3 left-3 size-4 text-muted-foreground" />
            <Input
              type="search"
              aria-label="Search customers"
              placeholder="Search customers"
              className="h-10 pl-9"
              value={query}
              onChange={(e) => search(e.target.value)}
            />
          </div>
          <div className="flex rounded-lg bg-muted p-1">
            {filters.map((f) => (
              <button
                key={f}
                aria-pressed={filter === f}
                onClick={() => select(f)}
                className="min-h-10 rounded-md px-2 text-xs font-medium text-muted-foreground aria-pressed:bg-background aria-pressed:text-foreground aria-pressed:shadow-sm sm:px-4 sm:text-sm"
              >
                {f}
              </button>
            ))}
          </div>
        </div>
        <div className="hidden grid-cols-[2fr_1fr_1fr_1fr_24px] gap-3 border-t bg-muted/50 px-5 py-3 text-xs font-medium text-muted-foreground lg:grid">
          <span>Customer</span>
          <span>Last activity</span>
          <span>Status</span>
          <span className="text-right">Balance</span>
        </div>
        {visible.map((a) => (
          <button
            key={a.i}
            onClick={() => open(a.i, "details")}
            className="grid w-full grid-cols-[minmax(0,1fr)_auto] items-center gap-2 border-t p-3 text-left hover:bg-muted/40 sm:px-5 lg:grid-cols-[2fr_1fr_1fr_1fr_24px] lg:gap-3 lg:py-4"
          >
            <span className="flex min-w-0 items-center gap-3 font-medium">
              <span className="hidden size-10 shrink-0 place-items-center rounded-full bg-emerald-50 text-xs font-semibold text-emerald-800 min-[360px]:grid">
                {a.name
                  .split(" ")
                  .slice(0, 2)
                  .map((n) => n[0])
                  .join("")
                  .toUpperCase()}
              </span>
              <span className="truncate">{a.name}</span>
            </span>
            <span className="row-start-2 text-xs text-muted-foreground lg:row-auto lg:text-sm">
              {a.history.length ? date(a.history[0].at) : "No activity"}
            </span>
            <span
              className={
                "row-start-2 w-fit justify-self-end rounded-full px-2 py-1 text-xs font-medium lg:row-auto lg:justify-self-start " +
                (a.due
                  ? "bg-amber-50 text-amber-800"
                  : "bg-emerald-50 text-emerald-800")
              }
            >
              {a.due ? "With utang" : "Settled"}
            </span>
            <span className="text-right font-semibold">{pesos(a.due)}</span>
            <ChevronRight className="hidden size-4 text-muted-foreground lg:block" />
          </button>
        ))}
        {!visible.length && (
          <NoMatches
            items="customers"
            reset={() => {
              search("");
              select("All");
            }}
          />
        )}
      </section>
      <Sheet
        open={index !== null}
        onOpenChange={(v) => {
          if (!v) setIndex(null);
        }}
      >
        <SheetContent className="overflow-y-auto p-5 tabular-nums data-[side=right]:w-full data-[side=right]:sm:max-w-md">
          <SheetHeader className="p-0 pr-8">
            <SheetTitle className="text-xl wrap-anywhere">
              {mode === "edit"
                ? current
                  ? "Edit customer"
                  : "Add customer"
                : current?.name}
            </SheetTitle>
            <SheetDescription>
              Fictional data only. Nothing is sent or saved.
            </SheetDescription>
          </SheetHeader>
          {mode === "edit" ? (
            <form
              className="grid gap-4"
              onSubmit={(e) => {
                e.preventDefault();
                if (clean && !duplicate) {
                  save(
                    { name: clean, history: current?.history ?? [] },
                    "Customer saved",
                  );
                  search("");
                  select("All");
                }
              }}
            >
              <label>
                Nickname
                <Input
                  className="mt-2 h-11"
                  autoComplete="off"
                  required
                  aria-invalid={duplicate}
                  aria-describedby={duplicate ? "nickname-error" : undefined}
                  maxLength={50}
                  value={name}
                  onChange={(e) => rename(e.target.value)}
                />
              </label>
              {duplicate && (
                <p
                  id="nickname-error"
                  role="alert"
                  className="text-destructive"
                >
                  That nickname is already in use.
                </p>
              )}
              <Button
                type="submit"
                className={primary}
                disabled={!clean || duplicate}
              >
                Save customer
              </Button>
              <Button
                type="button"
                variant="outline"
                className="h-11"
                onClick={() => (current ? setMode("details") : setIndex(null))}
              >
                Cancel
              </Button>
            </form>
          ) : (
            current && (
              <>
                <div className="rounded-xl bg-muted/60 p-4">
                  Outstanding utang
                  <p className="mt-1 text-3xl font-semibold">{pesos(due)}</p>
                </div>
                {mode === "payment" ? (
                  <form
                    className="grid gap-4"
                    onSubmit={(e) => {
                      e.preventDefault();
                      if (preview)
                        save(
                          {
                            ...current,
                            history: [
                              { ...preview, at: Date.now() },
                              ...current.history,
                            ],
                          },
                          "Sample payment recorded",
                        );
                    }}
                  >
                    <h3 className="text-lg font-semibold">Record payment</h3>
                    <div className="grid grid-cols-3 gap-2">
                      {channels.map((m) => (
                        <Button
                          key={m}
                          variant="outline"
                          type="button"
                          aria-pressed={method === m}
                          className="h-11 aria-pressed:border-emerald-700 aria-pressed:bg-emerald-50 aria-pressed:text-emerald-800 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200"
                          onClick={() => choose(m)}
                        >
                          {m}
                        </Button>
                      ))}
                    </div>
                    <label>
                      Amount received (₱)
                      <Input
                        className="mt-2 h-12"
                        inputMode="decimal"
                        required
                        aria-invalid={!!raw && !received}
                        aria-describedby={
                          raw && !received ? "payment-error" : undefined
                        }
                        placeholder="0.00"
                        value={raw}
                        onChange={(e) => enter(e.target.value)}
                      />
                    </label>
                    {raw && !received && (
                      <p
                        id="payment-error"
                        role="alert"
                        className="text-destructive"
                      >
                        Enter a positive amount with up to two decimal places.
                      </p>
                    )}
                    <Button
                      type="button"
                      variant="outline"
                      className="h-11"
                      onClick={() => enter((due / 100).toFixed(2))}
                    >
                      Exact amount
                    </Button>
                    {preview && (
                      <div className="grid gap-2 rounded-lg border p-4">
                        <p>
                          Applied to utang{" "}
                          <strong className="float-right">
                            {pesos(preview.amount)}
                          </strong>
                        </p>
                        <p>
                          Remaining balance{" "}
                          <strong className="float-right">
                            {pesos(due - preview.amount)}
                          </strong>
                        </p>
                        {!!preview.extra && (
                          <p className="text-amber-800">
                            {method === "Cash" ? "Change" : "Refund owed"}{" "}
                            <strong>{pesos(preview.extra)}</strong>
                          </p>
                        )}
                      </div>
                    )}
                    <Button
                      type="submit"
                      disabled={!preview}
                      className={primary}
                    >
                      Confirm payment
                    </Button>
                    <Button
                      type="button"
                      variant="outline"
                      className="h-11"
                      onClick={() => setMode("details")}
                    >
                      Cancel
                    </Button>
                  </form>
                ) : (
                  <>
                    <Button
                      className={primary}
                      disabled={!due}
                      onClick={() => open(index!, "payment")}
                    >
                      <HandCoins />
                      Record payment
                    </Button>
                    <Button
                      className="h-11"
                      variant="outline"
                      onClick={() => open(index!, "edit")}
                    >
                      <Pencil />
                      Edit customer
                    </Button>
                    <h3 className="font-semibold">Utang & payment history</h3>
                    {!current.history.length && (
                      <p className="text-muted-foreground">No activity yet.</p>
                    )}
                    {current.history.map((e, i) => (
                      <div key={i} className="border-t pt-3">
                        <div className="flex justify-between gap-2">
                          <span>
                            {e.method
                              ? e.method + " payment"
                              : "Opening balance"}
                          </span>
                          <strong
                            className={e.method ? "text-emerald-700" : ""}
                          >
                            {e.method ? "−" : "+"}
                            {pesos(e.amount)}
                          </strong>
                        </div>
                        <span className="text-xs text-muted-foreground">
                          {date(e.at)}
                        </span>
                        {!!e.extra && (
                          <p className="mt-2">
                            {e.method === "Cash"
                              ? "Change"
                              : e.refunded
                                ? "Refund settled"
                                : "Refund owed"}{" "}
                            {pesos(e.extra)}
                          </p>
                        )}
                        {!!e.extra && e.method !== "Cash" && !e.refunded && (
                          <Button
                            variant="outline"
                            className="mt-2 h-11"
                            onClick={() =>
                              save(
                                {
                                  ...current,
                                  history: current.history.map((x) =>
                                    x === e ? { ...x, refunded: true } : x,
                                  ),
                                },
                                "Sample refund settled",
                              )
                            }
                          >
                            Mark refund settled
                          </Button>
                        )}
                      </div>
                    ))}
                  </>
                )}
              </>
            )
          )}
        </SheetContent>
      </Sheet>
    </>
  );
}

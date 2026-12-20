import { useState } from "react";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
} from "@/components/ui/sheet";
import {
  Table,
  TableHeader,
  TableRow,
  TableHead,
  TableBody,
  TableCell,
} from "@/components/ui/table";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Picker } from "@/components/Picker";
import { businessDate, pesos } from "../dashboard/data";
import { reasons, type Ledger, type Movement } from "./ledger";
import { Pager } from "./Pager";
const stamp = new Intl.DateTimeFormat("en-PH", {
  timeZone: "Asia/Manila",
  dateStyle: "medium",
  timeStyle: "short",
});
function value(n: number | null) {
  return n === null ? "Unknown" : pesos(n);
}
function delta(m: Movement) {
  return (m.after > m.before ? "+" : "") + (m.after - m.before);
}
function Details({ move: m, close }: { move: Movement; close: () => void }) {
  const po = m.purchase;
  const fields: Record<string, string | number> = {
    Before: m.before,
    Change: delta(m),
    After: m.after,
    "Value change": value(m.value),
    "Stock value after": value(m.balance),
  };
  if (po)
    Object.assign(fields, {
      Purchase: po.reference,
      Supplier: po.supplier || "Not specified",
      Payment: po.payment,
      Units: m.quantity + " × " + m.unit + " (" + m.factor + " pcs each)",
      "Purchase total": pesos(po.total),
      "Selling price": pesos(m.oldPrice!) + " → " + pesos(m.newPrice!),
      "Drawer change": pesos(po.payment === "Cash" ? -po.total : 0),
    });
  if (m.notes) fields.Notes = m.notes;
  return (
    <Sheet
      open
      onOpenChange={(open) => {
        if (!open) close();
      }}
    >
      <SheetContent className="w-full! overflow-y-auto">
        <SheetHeader>
          <SheetTitle className="wrap-anywhere">{m.name}</SheetTitle>
          <SheetDescription>
            {m.kind} · {stamp.format(m.at)} PHT
          </SheetDescription>
        </SheetHeader>
        <dl className="divide-y px-5">
          {Object.entries(fields).map(([k, v]) => (
            <div key={k} className="flex justify-between gap-4 py-3">
              <dt className="shrink-0 text-muted-foreground">{k}</dt>
              <dd className="text-right font-medium wrap-anywhere">{v}</dd>
            </div>
          ))}
        </dl>
      </SheetContent>
    </Sheet>
  );
}
export function History({
  ledger,
  initial,
}: {
  ledger: Ledger;
  initial: string;
}) {
  const [id, setId] = useState(initial),
    [kind, setKind] = useState(""),
    [from, setFrom] = useState(""),
    [to, setTo] = useState("");
  const [page, setPage] = useState(1);
  const [selected, select] = useState<Movement>();
  const rows = ledger.moves.filter((m) => {
    const day = businessDate(new Date(m.at));
    return (
      (!id || id === m.id) &&
      (!kind || kind === m.kind) &&
      (!from || from <= day) &&
      (!to || to >= day)
    );
  });
  return (
    <>
      <div className="flex flex-wrap items-end gap-2 [&>button]:max-w-full [&>button]:max-sm:basis-full">
        <Picker
          label="History product"
          options={{
            "": "All products",
            ...Object.fromEntries(
              ledger.items
                .filter((p) => p.remaining !== null)
                .map((p) => [p.id, p.name + (p.archived ? " (archived)" : "")]),
            ),
          }}
          value={id}
          change={(v) => {
            setId(v);
            setPage(1);
          }}
        />
        <Picker
          label="Movement type"
          value={kind}
          options={{
            "": "All movements",
            ...Object.fromEntries(
              ["Opening", "Purchase", ...reasons].map((v) => [v, v]),
            ),
          }}
          change={(v) => {
            setKind(v);
            setPage(1);
          }}
        />
        <div className="flex max-w-full gap-2">
          {["From", "To"].map((label, i) => (
            <label
              key={label}
              className="grid min-w-0 gap-1 text-xs text-muted-foreground"
            >
              {label}
              <Input
                className="h-10 min-w-0 bg-background text-sm text-foreground"
                type="date"
                value={i ? to : from}
                onChange={(e) => {
                  (i ? setTo : setFrom)(e.target.value);
                  setPage(1);
                }}
              />
            </label>
          ))}
        </div>
        <Button
          variant="ghost"
          onClick={() => {
            setId("");
            setKind("");
            setFrom("");
            setTo("");
            setPage(1);
          }}
        >
          Reset
        </Button>
      </div>
      {from && to && from > to ? (
        <p role="alert">The end date must be on or after the start date.</p>
      ) : !rows.length ? (
        <p className="p-8 text-center text-muted-foreground">
          No movements match these filters.
        </p>
      ) : (
        <>
          <div className="min-w-0 overflow-hidden rounded-xl border bg-background">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead className="hidden xl:table-cell">
                    Date (PHT)
                  </TableHead>
                  <TableHead>Product</TableHead>
                  <TableHead className="hidden lg:table-cell">
                    Movement
                  </TableHead>
                  <TableHead className="text-right">Change</TableHead>
                  <TableHead className="text-right">Balance</TableHead>
                  <TableHead className="hidden text-right lg:table-cell">
                    Value change
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {rows.slice((page - 1) * 12, page * 12).map((m, i) => (
                  <TableRow
                    key={i}
                    onClick={() => select(m)}
                    className="cursor-pointer"
                  >
                    <TableCell className="hidden xl:table-cell">
                      {stamp.format(m.at)}
                    </TableCell>
                    <TableCell className="whitespace-normal">
                      <button
                        className="text-left font-medium wrap-anywhere hover:underline"
                        onClick={() => select(m)}
                      >
                        {m.name}
                      </button>
                      <p className="text-xs text-muted-foreground xl:hidden">
                        {stamp.format(m.at)}
                      </p>
                      <p className="text-xs lg:hidden">
                        {m.kind} · {value(m.value)}
                      </p>
                    </TableCell>
                    <TableCell className="hidden lg:table-cell">
                      <Badge variant="secondary">{m.kind}</Badge>
                    </TableCell>
                    <TableCell
                      className={
                        "text-right font-medium " +
                        (m.after < m.before
                          ? "text-red-700"
                          : "text-emerald-700")
                      }
                    >
                      {delta(m)}
                    </TableCell>
                    <TableCell className="text-right">{m.after}</TableCell>
                    <TableCell className="hidden text-right lg:table-cell">
                      {value(m.value)}
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </div>
          <Pager count={rows.length} page={page} setPage={setPage} />
        </>
      )}
      {selected && <Details move={selected} close={() => select(undefined)} />}
    </>
  );
}

import { useState, useRef, type ReactNode } from "react";
import { Trash2, TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Picker } from "@/components/Picker";
import {
  Combobox,
  ComboboxInput,
  ComboboxContent,
  ComboboxItem,
  ComboboxList,
  ComboboxEmpty,
} from "@/components/ui/combobox";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
  SheetFooter,
} from "@/components/ui/sheet";
import { Confirm } from "../products/Editor";
import { pesos } from "../dashboard/data";
import {
  adjust,
  receive,
  preview,
  newLine,
  reasons,
  payments,
  type Payment,
  type Reason,
  type Stock,
  type Ledger,
  type Line,
} from "./ledger";

type Props = {
  ledger: Ledger;
  rows: Stock[];
  selected?: Stock;
  save: (next: Ledger) => void;
  close: () => void;
};
const amount = (n: number | null) => (n === null ? "Unknown" : pesos(n));
function ProductSearch({
  rows,
  select,
}: {
  rows: Stock[];
  select: (row: Stock) => void;
}) {
  return (
    <Combobox<Stock>
      items={rows}
      value={null}
      itemToStringLabel={(r) => r.product.name}
      filter={(r, q) =>
        [r.product.name, r.product.barcode].some((v) =>
          v.toLowerCase().includes(q.trim().toLowerCase()),
        )
      }
      onValueChange={(r) => {
        if (r) select(r);
      }}
    >
      <ComboboxInput
        className="h-10"
        aria-label="Find product"
        placeholder="Search name or barcode"
      />
      <ComboboxContent>
        <ComboboxEmpty>No matching tracked products</ComboboxEmpty>
        <ComboboxList>
          {(r: Stock) => (
            <ComboboxItem key={r.product.id} value={r}>
              {r.product.name} · {r.product.remaining} on hand
            </ComboboxItem>
          )}
        </ComboboxList>
      </ComboboxContent>
    </Combobox>
  );
}
function Field({
  label,
  value,
  change,
  decimal = false,
}: {
  label: string;
  value: string;
  change: (s: string) => void;
  decimal?: boolean;
}) {
  return (
    <label className="grid min-w-0 content-end gap-1.5 text-sm font-medium">
      {label}
      <Input
        className="h-10"
        value={value}
        inputMode={decimal ? "decimal" : "numeric"}
        onChange={(e) => change(e.target.value)}
      />
    </label>
  );
}

function Operation({
  title,
  children,
  footer,
  dirty,
  close,
  wide = false,
}: {
  title: string;
  children: ReactNode;
  footer: ReactNode;
  dirty: boolean;
  close: () => void;
  wide?: boolean;
}) {
  const [discard, setDiscard] = useState(false);
  const exit = () => (dirty ? setDiscard(true) : close());
  return (
    <Sheet
      open
      onOpenChange={(o) => {
        if (!o) exit();
      }}
    >
      <SheetContent
        className={"w-full! gap-0 " + (wide ? "sm:max-w-2xl!" : "sm:max-w-md!")}
      >
        <SheetHeader className="border-b p-5">
          <SheetTitle>{title}</SheetTitle>
          <SheetDescription>
            Sample data · Changes reset on refresh or sign-out.
          </SheetDescription>
        </SheetHeader>
        <div
          key={title}
          className="min-h-0 flex-1 space-y-5 overflow-y-auto p-4 sm:p-6"
        >
          {children}
        </div>
        <SheetFooter className="flex-row flex-wrap [&>button]:h-10 items-center justify-end border-t p-4">
          <Button variant="outline" onClick={exit}>
            Cancel
          </Button>
          {footer}
        </SheetFooter>
        {discard && (
          <Confirm
            title="Discard changes?"
            description="Your unsaved inventory changes will be lost."
            action="Discard"
            confirm={close}
            close={() => setDiscard(false)}
          />
        )}
      </SheetContent>
    </Sheet>
  );
}

export function Receive({ ledger, rows, selected, save, close }: Props) {
  const [supplier, setSupplier] = useState("");
  const [method, setMethod] = useState<Payment>("Cash");
  const [lines, setLines] = useState<Line[]>(
    selected ? [newLine(selected)] : [],
  );
  const [review, setReview] = useState(false);
  const locked = useRef(false);
  const eligible = rows.filter(
    (r) =>
      r.product.remaining !== null && !lines.some((l) => l.id === r.product.id),
  );
  const details = lines.map((line) => {
    const row = rows.find((r) => r.product.id === line.id)!;
    try {
      return { line, row, result: preview(row, line) };
    } catch (error) {
      return { line, row, error: (error as Error).message };
    }
  });
  const total = details.reduce((n, d) => n + (d.result?.cost ?? 0), 0);
  const pieces = details.reduce((n, d) => n + (d.result?.pieces ?? 0), 0);
  const overflow =
    !Number.isSafeInteger(total) || !Number.isSafeInteger(pieces);
  const valid = lines.length > 0 && !overflow && details.every((d) => d.result);
  function next() {
    if (!valid || locked.current) return;
    if (!review) {
      setReview(true);
      return;
    }
    locked.current = true;
    save(receive(ledger, lines, supplier, method, Date.now()));
  }
  return (
    <Operation
      wide
      title={review ? "Review purchase" : "Receive stock"}
      close={close}
      dirty={!!(supplier || lines.length || method !== "Cash")}
      footer={
        <>
          <div className="order-first mr-auto flex w-full items-center justify-between sm:block sm:w-auto">
            <p className="text-xs text-muted-foreground">
              {lines.length} products · {valid ? pieces : "—"} pieces
            </p>
            <strong className="text-lg">{valid ? pesos(total) : "—"}</strong>
          </div>
          {review && (
            <Button
              variant="outline"
              onClick={() => {
                setLines(lines.map((l) => ({ ...l, price: "" })));
                setReview(false);
              }}
            >
              Back
            </Button>
          )}
          <Button key={String(review)} disabled={!valid} onClick={next}>
            {review ? "Confirm purchase" : "Review purchase"}
          </Button>
        </>
      }
    >
      {review ? (
        <div className="space-y-1">
          <p className="font-medium wrap-anywhere">
            {supplier.trim() || "No supplier specified"} · {method}
          </p>
          <p className="text-muted-foreground">
            {method === "Cash"
              ? "Cash drawer decreases by " + pesos(total)
              : "No cash drawer change"}
          </p>
        </div>
      ) : (
        <>
          <div className="flex flex-wrap items-end gap-3">
            <label className="grid min-w-0 flex-[1_1_14rem] gap-2 font-medium">
              Supplier (optional)
              <Input
                className="h-10"
                value={supplier}
                onChange={(e) => setSupplier(e.target.value)}
                placeholder="Supplier name"
              />
            </label>
            <div className="grid flex-1 gap-2 [&>button]:w-full">
              <Label>Payment method</Label>
              <Picker
                label="Payment method"
                value={method}
                options={Object.fromEntries(payments.map((v) => [v, v]))}
                change={(v) => setMethod(v as Payment)}
              />
            </div>
          </div>
          <div className="grid gap-2">
            <Label>Add products</Label>
            <ProductSearch
              key={lines.length}
              rows={eligible}
              select={(r) => setLines([...lines, newLine(r)])}
            />
          </div>
          {!lines.length && (
            <p className="rounded-lg border border-dashed p-6 text-center text-muted-foreground">
              Select a tracked product to start your purchase.
            </p>
          )}
        </>
      )}
      {details.map(({ line, row, result, error }) => {
        const p = row.product;
        const update = (change: Partial<Line>) =>
          setLines((old) =>
            old.map((l) => (l.id === line.id ? { ...l, ...change } : l)),
          );
        return (
          <section
            key={p.id}
            aria-label={p.name}
            className="space-y-4 rounded-xl border p-4"
          >
            <div className="flex items-center justify-between gap-2">
              <div>
                <h3 className="font-semibold wrap-anywhere">{p.name}</h3>
                <p className="text-xs text-muted-foreground">
                  {p.remaining} on hand{" "}
                  {result && "→ " + result.after + " pieces"}
                </p>
              </div>
              {review ? (
                <strong>{result && pesos(result.cost)}</strong>
              ) : (
                <Button
                  size="icon"
                  variant="ghost"
                  aria-label={"Remove " + p.name}
                  onClick={() =>
                    setLines(lines.filter((l) => l.id !== line.id))
                  }
                >
                  <Trash2 />
                </Button>
              )}
            </div>
            {review ? (
              <p>
                {line.quantity} × {line.unit}{" "}
                {line.unit !== "Piece" && "of " + line.factor} ·{" "}
                {result?.pieces} pieces
              </p>
            ) : (
              <>
                <div className="grid grid-cols-2 items-end gap-3 sm:grid-cols-3">
                  <Field
                    label="Quantity"
                    value={line.quantity}
                    change={(quantity) => update({ quantity })}
                  />
                  <div className="grid min-w-0 gap-1.5 [&>button]:w-full">
                    <Label>Unit</Label>
                    <Picker
                      label="Unit"
                      value={line.unit}
                      change={(unit) =>
                        update({
                          unit: unit as Line["unit"],
                          factor:
                            unit === row.pack?.unit
                              ? String(row.pack.factor)
                              : "",
                        })
                      }
                      options={{
                        Piece: "Piece",
                        Pack: "Pack",
                        Box: "Box",
                        Case: "Case",
                      }}
                    />
                  </div>
                  {line.unit !== "Piece" && (
                    <Field
                      label={"Pieces per " + line.unit.toLowerCase()}
                      value={line.factor}
                      change={(factor) => update({ factor })}
                    />
                  )}
                </div>
                <div className="grid grid-cols-2 items-end gap-3">
                  <div className="grid min-w-0 gap-1.5 [&>button]:w-full">
                    <Label>Cost basis</Label>
                    <Picker
                      label="Cost basis"
                      value={line.total ? "total" : "each"}
                      change={(v) => update({ total: v === "total", cost: "" })}
                      options={{
                        each: "Per " + line.unit.toLowerCase(),
                        total: "Line total",
                      }}
                    />
                  </div>
                  <Field
                    decimal
                    label="Cost (₱)"
                    value={line.cost}
                    change={(cost) => update({ cost })}
                  />
                </div>
                {result && (
                  <div className="flex justify-between">
                    <span>{result.pieces} pieces</span>
                    <strong>{pesos(result.cost)}</strong>
                  </div>
                )}
              </>
            )}
            {error && (line.cost || review) && (
              <p role="alert" className="text-destructive">
                {error}
              </p>
            )}
            {review && (result?.increased || line.price) && (
              <div className="space-y-3 rounded-lg bg-amber-50 p-3 text-amber-950">
                <h4 className="flex items-center gap-2 font-medium">
                  <TriangleAlert className="size-4" />
                  Supplier cost increased
                </h4>
                <p>
                  Previous {amount(p.cost)} · New{" "}
                  {result ? amount(result.latest) : "—"} per piece
                </p>
                <p>
                  Projected average {result ? amount(result.average) : "—"} ·
                  Selling price {pesos(p.price)}
                </p>
                <Field
                  decimal
                  label="New selling price (₱) · blank keeps current price"
                  value={line.price}
                  change={(price) => update({ price })}
                />
                <p>
                  Estimated profit per piece at new cost{" "}
                  {result ? pesos(result.price - result.latest) : "—"}
                </p>
              </div>
            )}
          </section>
        );
      })}
      {overflow && <p role="alert">This purchase is too large.</p>}
    </Operation>
  );
}

export function Adjust({ ledger, rows, selected, save, close }: Props) {
  const [row, setRow] = useState(selected);
  const opening = row?.product.remaining === null;
  const [reason, setReason] = useState<Reason | "">("");
  const [quantity, setQuantity] = useState(""),
    [notes, setNotes] = useState(""),
    [threshold, setThreshold] = useState("");
  const [error, setError] = useState("");
  const locked = useRef(false);
  function build(at: number) {
    if (!row || (!opening && !reason))
      throw Error("Choose a product and reason.");
    return adjust(
      ledger,
      row.product.id,
      opening ? "Opening" : (reason as Reason),
      quantity,
      notes,
      at,
      threshold,
    );
  }
  let move, problem;
  if (quantity && (reason || opening)) {
    try {
      move = build(0).moves[0];
    } catch (e) {
      problem = (e as Error).message;
    }
  }
  const summary = move ? (
    <div className="rounded-lg bg-muted p-4">
      <p className="font-semibold">
        {move.before} → {move.after} pieces
      </p>
      <p>New stock value {amount(move.balance)}</p>
      {!opening && reason !== "Count correction" && (
        <p>
          Inventory loss {move.value === null ? "Unknown" : pesos(-move.value)}
        </p>
      )}
    </div>
  ) : problem ? (
    <p role="alert" className="text-destructive">
      {problem}
    </p>
  ) : null;
  return (
    <Operation
      title={opening ? "Enable tracking" : "Adjust stock"}
      close={close}
      dirty={!!(quantity || notes || threshold || reason)}
      footer={
        <Button
          onClick={() => {
            if (locked.current) return;
            try {
              const next = build(Date.now());
              locked.current = true;
              save(next);
            } catch (e) {
              setError((e as Error).message);
            }
          }}
        >
          {opening ? "Enable tracking" : "Confirm adjustment"}
        </Button>
      }
    >
      {!selected && (
        <ProductSearch
          rows={rows.filter((r) => r.product.remaining !== null)}
          select={(r) => {
            setRow(r);
            setQuantity("");
            setNotes("");
            setReason("");
            setError("");
          }}
        />
      )}
      {row && (
        <>
          <div>
            <h3 className="font-semibold wrap-anywhere">{row.product.name}</h3>
            <p>
              {opening
                ? "Currently untracked"
                : row.product.remaining + " pieces on hand"}{" "}
              ·{" "}
              {row.average === null
                ? "Average unavailable"
                : pesos(row.average) + " average"}
            </p>
          </div>
          {!opening && (
            <div className="grid gap-2">
              <Label>Reason</Label>
              <Picker
                label="Reason"
                options={{
                  "": "Select reason",
                  ...Object.fromEntries(reasons.map((r) => [r, r])),
                }}
                value={reason}
                change={(v) => {
                  setReason(v as Reason);
                  setQuantity("");
                  setError("");
                }}
              />
            </div>
          )}
          <Field
            label={
              opening
                ? "Opening quantity"
                : reason === "Count correction"
                  ? "Actual counted pieces"
                  : "Pieces lost"
            }
            value={quantity}
            change={(v) => {
              setQuantity(v);
              setError("");
            }}
          />
          {opening ? (
            <Field
              label="Low-stock threshold (optional)"
              value={threshold}
              change={setThreshold}
            />
          ) : (
            <label className="grid gap-2">
              Notes (optional)
              <Textarea
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
              />
            </label>
          )}
          {summary}
        </>
      )}
      {error && !summary && (
        <p role="alert" className="text-destructive">
          {error}
        </p>
      )}
    </Operation>
  );
}

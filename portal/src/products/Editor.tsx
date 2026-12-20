import { useState, useRef } from "react";
import { ImagePlus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Input } from "@/components/ui/input";
import { Switch } from "@/components/ui/switch";
import {
  Select,
  SelectTrigger,
  SelectValue,
  SelectContent,
  SelectItem,
} from "@/components/ui/select";
import {
  Sheet,
  SheetHeader,
  SheetContent,
  SheetTitle,
  SheetDescription,
  SheetFooter,
} from "@/components/ui/sheet";
import {
  AlertDialog,
  AlertDialogHeader,
  AlertDialogContent,
  AlertDialogTitle,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogCancel,
  AlertDialogAction,
} from "@/components/ui/alert-dialog";
import {
  categories,
  draftFor,
  parseAmount,
  validate,
  stockLabel,
  type Product,
  type Draft,
} from "./catalog";
import { Artwork } from "./Artwork";
import { pesos } from "../dashboard/data";

export function Confirm({
  title,
  description,
  action,
  close,
  confirm,
}: {
  title: string;
  description: string;
  action: string;
  close: () => void;
  confirm: () => void;
}) {
  return (
    <AlertDialog
      open
      onOpenChange={(open) => {
        if (!open) close();
      }}
    >
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle className="break-words">{title}</AlertDialogTitle>
          <AlertDialogDescription>{description}</AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel>Cancel</AlertDialogCancel>
          <AlertDialogAction
            variant={action === "Archive" ? "default" : "destructive"}
            onClick={confirm}
          >
            {action}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}

type Props = {
  product?: Product;
  items: Product[];
  details: boolean;
  close: () => void;
  save: (p: Product) => void;
};
export function Editor({ product: p, items, details, close, save }: Props) {
  const [view, setView] = useState(details);
  const [draft, setDraft] = useState(() => draftFor(p));
  const [dirty, setDirty] = useState(false);
  const [discard, setDiscard] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<keyof Draft, string>>>(
    {},
  );
  const file = useRef<HTMLInputElement>(null);
  const [reading, setReading] = useState(false);
  function update(change: Partial<Draft>) {
    setDirty(true);
    setDraft({ ...draft, ...change });
    setErrors((old) =>
      Object.fromEntries(
        Object.entries(old).filter(([field]) => !(field in change)),
      ),
    );
  }
  function exit() {
    if (dirty) setDiscard(true);
    else close();
  }
  const price = parseAmount(draft.price),
    cost = parseAmount(draft.cost);
  const input = (
    key: "name" | "price" | "cost" | "barcode" | "threshold" | "opening",
    label: string,
    locked = false,
  ) => {
    const id = "product-" + key;
    return (
      <div className="grid content-start gap-2">
        <Label htmlFor={id}>{label}</Label>
        <Input
          id={id}
          readOnly={locked}
          className="h-10 read-only:bg-muted"
          inputMode={
            key === "name" || key === "barcode"
              ? "text"
              : key === "price" || key === "cost"
                ? "decimal"
                : "numeric"
          }
          value={draft[key]}
          onChange={(e) => update({ [key]: e.target.value })}
          aria-invalid={!!errors[key]}
          aria-describedby={errors[key] ? id + "-error" : undefined}
        />
        {errors[key] && (
          <p
            role="alert"
            id={id + "-error"}
            className="text-xs text-destructive"
          >
            {errors[key]}
          </p>
        )}
      </div>
    );
  };
  return (
    <Sheet
      open
      onOpenChange={(open) => {
        if (!open) exit();
      }}
    >
      <SheetContent className="w-full! gap-0 sm:max-w-md!">
        <SheetHeader className="border-b p-5">
          <SheetTitle>
            {view ? "Product details" : p ? "Edit product" : "Add product"}
          </SheetTitle>
          <SheetDescription>
            Sample changes reset on refresh or sign-out.
          </SheetDescription>
        </SheetHeader>
        <form
          className="flex min-h-0 flex-1 flex-col"
          onSubmit={(event) => {
            event.preventDefault();
            if (view || reading) return;
            const result = validate(draft, items, p);
            if (result.product) save(result.product);
            else {
              setErrors(result.errors);
              document
                .getElementById("product-" + Object.keys(result.errors)[0])
                ?.focus();
            }
          }}
        >
          <div className="flex-1 space-y-5 overflow-y-auto p-5">
            <div className="flex items-center gap-4">
              <div
                className={
                  "aspect-square shrink-0 overflow-hidden rounded-xl " +
                  (view ? "mx-auto w-44" : "w-24")
                }
              >
                <Artwork image={draft.image} category={draft.category} />
              </div>
              {!view && (
                <div className="flex flex-col items-start gap-2">
                  <input
                    className="hidden"
                    ref={file}
                    type="file"
                    accept="image/png,image/jpeg,image/webp"
                    onChange={async (e) => {
                      const img = e.target.files?.[0];
                      e.target.value = "";
                      if (!img) return;
                      setReading(true);
                      try {
                        if (
                          !["image/png", "image/jpeg", "image/webp"].includes(
                            img.type,
                          )
                        )
                          throw Error();
                        const bitmap = await createImageBitmap(img);
                        bitmap.close();
                        setDraft((old) => ({ ...old, image: img }));
                        setDirty(true);
                        setErrors((old) => ({ ...old, image: undefined }));
                      } catch {
                        setErrors((old) => ({
                          ...old,
                          image: "Choose a valid JPG, PNG or WebP image.",
                        }));
                      } finally {
                        setReading(false);
                      }
                    }}
                  />
                  <Button
                    type="button"
                    variant="outline"
                    disabled={reading}
                    onClick={() => file.current?.click()}
                  >
                    <ImagePlus />
                    {draft.image ? "Change image" : "Upload image"}
                  </Button>
                  {draft.image && (
                    <Button
                      type="button"
                      size="sm"
                      variant="ghost"
                      disabled={reading}
                      onClick={() => update({ image: null })}
                    >
                      Remove image
                    </Button>
                  )}
                  {errors.image && (
                    <span role="alert" className="text-xs text-destructive">
                      {errors.image}
                    </span>
                  )}
                </div>
              )}
            </div>
            {view && p ? (
              <>
                <h2 className="text-xl font-semibold wrap-anywhere">
                  {p.name}
                </h2>
                <dl className="divide-y">
                  {Object.entries({
                    Category: p.category || "Uncategorized",
                    Barcode: p.barcode || "—",
                    "Price per piece": pesos(p.price),
                    "Cost per piece":
                      p.cost === null ? "Unknown" : pesos(p.cost),
                    Stock: stockLabel(p),
                    "On hand": p.remaining ?? "—",
                    "Low-stock threshold": p.threshold ?? "—",
                    Favorite: p.favorite ? "Yes" : "No",
                  }).map(([k, v]) => (
                    <div key={k} className="flex justify-between gap-4 py-3">
                      <dt className="text-muted-foreground">{k}</dt>
                      <dd className="text-right font-medium wrap-anywhere">
                        {v}
                      </dd>
                    </div>
                  ))}
                </dl>
              </>
            ) : (
              <>
                {input("name", "Product name *")}
                <div className="grid grid-cols-2 gap-3">
                  {input("price", "Selling price (₱) *")}
                  {input("cost", "Unit cost (₱)", !!p)}
                </div>
                {price !== null && cost !== null && (
                  <p className="rounded-lg bg-muted px-3 py-2 text-sm">
                    Estimated profit per piece{" "}
                    <strong>{pesos(price - cost)}</strong>
                  </p>
                )}
                <div className="grid gap-2">
                  <Label htmlFor="category">Category</Label>
                  <Select
                    value={draft.category}
                    onValueChange={(value) => update({ category: value ?? "" })}
                  >
                    <SelectTrigger id="category" className="h-10! w-full">
                      <SelectValue>
                        {draft.category || "Uncategorized"}
                      </SelectValue>
                    </SelectTrigger>
                    <SelectContent>
                      {["", ...categories].map((c) => (
                        <SelectItem key={c} value={c}>
                          {c || "Uncategorized"}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
                {input("barcode", "Barcode")}
                <div className="flex justify-between">
                  <Label htmlFor="favorite">Favorite</Label>
                  <Switch
                    id="favorite"
                    checked={draft.favorite}
                    onCheckedChange={(favorite) => update({ favorite })}
                  />
                </div>
                <div className="flex justify-between border-t pt-4">
                  <Label htmlFor="track">Track stock</Label>
                  <Switch
                    id="track"
                    disabled={!!p}
                    checked={draft.tracked}
                    onCheckedChange={(tracked) => update({ tracked })}
                  />
                </div>
                {draft.tracked && (
                  <div className="grid grid-cols-2 gap-3">
                    {input(
                      "opening",
                      p ? "On hand" : "Opening quantity *",
                      !!p,
                    )}
                    {input("threshold", "Low-stock threshold")}
                  </div>
                )}
                {p && (
                  <p className="text-xs text-muted-foreground">
                    Recorded costs and stock quantities are read-only here.
                  </p>
                )}
              </>
            )}
          </div>
          <SheetFooter className="flex-row justify-end border-t p-4">
            <Button type="button" variant="outline" onClick={exit}>
              {view ? "Close details" : "Cancel"}
            </Button>
            {view ? (
              p &&
              !p.archived && (
                <Button
                  type="button"
                  key="edit"
                  onClick={(e) => {
                    e.preventDefault();
                    setView(false);
                  }}
                >
                  Edit product
                </Button>
              )
            ) : (
              <Button key="save" type="submit" disabled={reading}>
                {p ? "Save changes" : "Add product"}
              </Button>
            )}
          </SheetFooter>
        </form>
        {discard && (
          <Confirm
            title="Discard unsaved changes?"
            description="Your edits to this sample product will be lost."
            action="Discard"
            close={() => setDiscard(false)}
            confirm={close}
          />
        )}
      </SheetContent>
    </Sheet>
  );
}

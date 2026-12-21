import { useState } from "react";
import {
  Store,
  UserRound,
  Palette,
  Cloud,
  Crown,
  ShieldCheck,
  Sun,
  Moon,
  Check,
  LogOut,
  Globe,
  Clock3,
  Smartphone,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Switch } from "@/components/ui/switch";
import { toast } from "sonner";
import { pesos } from "../dashboard/data";
import { maskedEmail, type Preferences } from "./preferences";

const links = [
  ["Store profile", Store],
  ["Appearance", Palette],
  ["Owner account", UserRound],
  ["Subscription", Crown],
  ["Backup", Cloud],
  ["Security", ShieldCheck],
] as const;
const primary = "h-11 bg-emerald-700 text-white hover:bg-emerald-800";
const option =
  "h-12 aria-pressed:border-emerald-600 aria-pressed:bg-emerald-50 aria-pressed:text-emerald-900 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200";
const muted = "text-sm text-muted-foreground";
const box =
  "flex flex-wrap items-center justify-between gap-3 rounded-xl border p-4";
const descriptions = [
  "Use a fictional store name for this preview.",
  "Choose a portal theme and preview the receipt language.",
  "Check the owner signed in to this browser.",
  "Compare sample plans. No billing or account changes.",
  "Try a manual backup simulation. No data is uploaded or restored.",
  "Preview phone security options. These switches do not lock your phone or browser.",
];
function Receipt({ name, filipino }: { name: string; filipino: boolean }) {
  return (
    <aside className="min-w-0 rounded-xl bg-muted/60 p-4">
      <p className="mb-3 text-center text-xs font-medium text-muted-foreground">
        Receipt preview
      </p>
      <div
        className="mx-auto grid max-w-sm gap-3 rounded-lg border bg-card p-4 text-xs shadow-sm"
        lang={filipino ? "fil" : "en"}
      >
        <strong className="text-center text-base wrap-anywhere">{name}</strong>
        <div className="grid gap-2 border-y border-dashed py-3">
          <div className="flex justify-between gap-2">
            <span>2 × {filipino ? "Kape" : "Coffee"}</span>
            {pesos(2600)}
          </div>
          <div className="flex justify-between gap-2">
            <span>1 × {filipino ? "Sabon" : "Soap"}</span>
            {pesos(1900)}
          </div>
        </div>
        <div className="flex flex-wrap justify-between gap-1 text-sm font-semibold">
          {filipino ? "Kabuuan" : "Total"}
          <span>{pesos(4500)}</span>
        </div>
        <p className="text-center text-muted-foreground">
          {filipino ? "Salamat po!" : "Thank you!"}
        </p>
      </div>
    </aside>
  );
}
type Props = {
  store: string;
  email?: string;
  preferences: Preferences;
  update: (p: Preferences) => void;
  signOut: () => void;
  leaving: boolean;
};
export default function SettingsPage({
  store,
  email,
  preferences: p,
  update,
  signOut,
  leaving,
}: Props) {
  const [tab, select] = useState(0);
  const [draft, edit] = useState(p.name || store);
  const [premium, compare] = useState(false);
  const clean = draft.trim().replace(/\s+/g, " ");
  const dirty = draft !== (p.name || store);
  const [title, Icon] = links[tab];
  function patch(change: Partial<Preferences>) {
    update({ ...p, ...change });
  }
  return (
    <>
      <div>
        <h1 className="text-2xl font-semibold tracking-tight lg:text-3xl">
          Settings
        </h1>
        <p className="mt-1 text-sm text-muted-foreground">
          Preview changes in this tab. Refresh or sign out to reset them.
        </p>
      </div>
      <div className="grid items-start gap-4 lg:grid-cols-[210px_minmax(0,1fr)] xl:grid-cols-[250px_minmax(0,1fr)] xl:gap-6">
        <nav
          aria-label="Settings sections"
          className="grid grid-cols-2 gap-1 rounded-xl border bg-card p-2 shadow-xs sm:grid-cols-3 lg:grid-cols-1"
        >
          {links.map(([label, Symbol], i) => (
            <button
              key={label}
              className="flex min-h-11 items-center gap-1.5 rounded-lg px-2 text-left text-xs font-medium hover:bg-muted aria-pressed:bg-emerald-50 aria-pressed:text-emerald-800 sm:text-sm lg:gap-3 lg:px-3 dark:aria-pressed:bg-emerald-950 dark:aria-pressed:text-emerald-200"
              aria-pressed={tab === i}
              onClick={() => select(i)}
            >
              <Symbol className="size-4 shrink-0" />
              {label}
            </button>
          ))}
        </nav>
        <section
          aria-label="Settings details"
          className="min-w-0 rounded-xl border bg-card text-sm shadow-xs"
        >
          <div className="flex items-start gap-3 border-b p-4 sm:p-6">
            <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-emerald-50 text-emerald-800">
              <Icon className="size-5" />
            </span>
            <div>
              <h2 className="text-lg font-semibold">{title}</h2>
              <p className={muted}>{descriptions[tab]}</p>
            </div>
          </div>
          <div className="grid gap-5 p-4 sm:p-6">
            {tab < 2 && (
              <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_minmax(240px,0.9fr)]">
                {tab === 0 ? (
                  <form
                    className="grid min-w-0 gap-5"
                    onSubmit={(e) => {
                      e.preventDefault();
                      if (!clean || !dirty) return;
                      patch({ name: clean });
                      edit(clean);
                      toast.success("Store preview updated");
                    }}
                  >
                    <label className="font-medium">
                      Store name
                      <Input
                        autoComplete="off"
                        maxLength={64}
                        className="mt-2 h-11"
                        value={draft}
                        onChange={(e) => edit(e.target.value)}
                        aria-invalid={!clean}
                        aria-describedby={
                          !clean ? "store-name-error" : undefined
                        }
                      />
                    </label>
                    {!clean && (
                      <p
                        id="store-name-error"
                        role="alert"
                        className="text-destructive"
                      >
                        Enter a store name.
                      </p>
                    )}
                    <div className="divide-y rounded-xl border px-3">
                      {(
                        [
                          [Globe, "Currency", "Philippine peso (₱)"],
                          [Clock3, "Time zone", "Asia/Manila (UTC+8)"],
                        ] as const
                      ).map(([Glyph, label, value]) => (
                        <div
                          key={String(label)}
                          className="flex flex-col gap-1 py-3 min-[420px]:flex-row min-[420px]:flex-wrap min-[420px]:items-center min-[420px]:justify-between"
                        >
                          <span className="flex items-center gap-2 text-muted-foreground">
                            <Glyph className="size-4" />
                            {label}
                          </span>
                          <span className="font-medium max-[420px]:pl-6">
                            {value}
                          </span>
                        </div>
                      ))}
                    </div>
                    <div className="flex flex-wrap gap-2">
                      <Button
                        type="submit"
                        disabled={!dirty || !clean}
                        className={primary}
                      >
                        Apply preview
                      </Button>
                      <Button
                        type="button"
                        variant="outline"
                        className="h-11"
                        disabled={!dirty}
                        onClick={() => edit(p.name || store)}
                      >
                        Cancel
                      </Button>
                    </div>
                    {p.name && p.name !== store && (
                      <button
                        className="min-h-11 text-left font-medium text-emerald-700 dark:text-emerald-300"
                        type="button"
                        onClick={() => {
                          patch({ name: "" });
                          edit(store);
                        }}
                      >
                        Restore original name
                      </button>
                    )}
                  </form>
                ) : (
                  <div className="grid gap-5">
                    <fieldset>
                      <legend className="mb-2 font-medium">Portal theme</legend>
                      <div className="grid grid-cols-2 gap-2">
                        {(["Light", "Dark"] as const).map((name, i) => (
                          <Button
                            key={name}
                            className={option}
                            variant="outline"
                            aria-pressed={p.dark === !!i}
                            onClick={() => patch({ dark: !!i })}
                          >
                            {i ? <Moon /> : <Sun />}
                            {name}
                          </Button>
                        ))}
                      </div>
                    </fieldset>
                    <fieldset>
                      <legend className="mb-2 font-medium">
                        Receipt preview language
                      </legend>
                      <div className="grid grid-cols-2 gap-2">
                        {["English", "Filipino"].map((name, i) => (
                          <Button
                            key={name}
                            className={option}
                            variant="outline"
                            aria-pressed={p.filipino === !!i}
                            onClick={() => patch({ filipino: !!i })}
                          >
                            {name}
                          </Button>
                        ))}
                      </div>
                    </fieldset>
                    <p className={muted}>
                      The portal menus stay in English. The selected language
                      applies to this sample receipt.
                    </p>
                  </div>
                )}
                <Receipt
                  name={tab === 0 ? clean || "—" : p.name || store}
                  filipino={p.filipino}
                />
              </div>
            )}
            {tab === 2 && (
              <>
                <div className={box}>
                  <div className="min-w-0">
                    <p className={muted}>Owner email</p>
                    <strong className="wrap-anywhere">
                      {maskedEmail(email)}
                    </strong>
                  </div>
                  <span className="rounded-full bg-emerald-50 px-3 py-1 text-xs font-medium text-emerald-800">
                    Owner
                  </span>
                </div>
                <div className={box}>
                  <div className="min-w-0">
                    <p className={muted}>Registered store</p>
                    <strong className="wrap-anywhere">{store}</strong>
                  </div>
                </div>
                <p className={muted}>
                  Signing out ends this browser session and clears sample
                  changes. Your phone stays signed in.
                </p>
                <Button
                  variant="outline"
                  className="h-11 w-fit"
                  disabled={leaving}
                  onClick={signOut}
                >
                  <LogOut />
                  Sign out of this browser
                </Button>
              </>
            )}
            {tab === 3 && (
              <>
                <div className="grid grid-cols-2 gap-2">
                  {["Free", "Premium"].map((name, i) => (
                    <Button
                      key={name}
                      variant="outline"
                      className={option}
                      aria-pressed={premium === !!i}
                      onClick={() => compare(!!i)}
                    >
                      {name}
                    </Button>
                  ))}
                </div>
                <div className="grid gap-4 rounded-xl border p-4">
                  {[
                    "Unlimited daily sales, products and customers",
                    "Utang collections and manual recovery",
                    premium
                      ? "All available report history"
                      : "Reports for this month and last month",
                    premium
                      ? "Automatic backups and 30 daily restore points"
                      : "Latest successful manual backup",
                  ].map((text) => (
                    <div className="flex items-start gap-2" key={text}>
                      <Check className="size-4 shrink-0 text-emerald-600" />
                      {text}
                    </div>
                  ))}
                </div>
                <p className={muted}>
                  The 60-day full-access trial begins when store setup is
                  complete. Comparing plans here leaves your subscription and
                  report access unchanged.
                </p>
              </>
            )}
            {tab === 4 && (
              <>
                <div className={box}>
                  <div>
                    <p className={muted}>Last successful simulation</p>
                    <strong>
                      {p.backup
                        ? new Date(p.backup).toLocaleString("en-PH", {
                            timeZone: "Asia/Manila",
                            dateStyle: "medium",
                            timeStyle: "medium",
                          }) + " · Manila"
                        : "None this session"}
                    </strong>
                  </div>
                </div>
                <p role="status" className="rounded-lg bg-muted p-4">
                  {p.interrupted
                    ? "Simulation interrupted. Changes are pending. " +
                      (p.backup
                        ? "The previous sample backup is still shown."
                        : "No successful simulation yet.")
                    : p.backup
                      ? "Simulation complete. No store records were copied."
                      : "Try a successful or interrupted backup."}
                </p>
                <div className="flex flex-wrap gap-2">
                  <Button
                    className={primary}
                    onClick={() =>
                      patch({ backup: Date.now(), interrupted: false })
                    }
                  >
                    {p.interrupted ? "Retry simulation" : "Simulate backup"}
                  </Button>
                  <Button
                    variant="outline"
                    className="h-11"
                    onClick={() => patch({ interrupted: true })}
                  >
                    Simulate interruption
                  </Button>
                </div>
              </>
            )}
            {tab === 5 && (
              <>
                <div className={box}>
                  <div className="flex items-center gap-2">
                    <Smartphone className="size-4" />
                    App PIN preview
                  </div>
                  <Switch
                    aria-label="App PIN preview"
                    checked={p.pin}
                    onCheckedChange={(pin) =>
                      patch({ pin, biometric: pin && p.biometric })
                    }
                  />
                </div>
                <div className={box}>
                  <span>Biometric unlock preview</span>
                  <Switch
                    aria-label="Biometric unlock preview"
                    disabled={!p.pin}
                    checked={p.biometric}
                    onCheckedChange={(biometric) => patch({ biometric })}
                  />
                </div>
                <p className={muted}>
                  {p.pin
                    ? p.biometric
                      ? "On supported phones, the PIN is the fallback if biometric unlock fails."
                      : "The sample phone would ask for a PIN when locked."
                    : "Enable the PIN preview to try biometric unlock."}{" "}
                  Configure actual protection in the mobile app.
                </p>
              </>
            )}
          </div>
        </section>
      </div>
    </>
  );
}

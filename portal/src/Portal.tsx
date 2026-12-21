import {
  useState,
  useEffect,
  lazy,
  Suspense,
  useSyncExternalStore,
} from "react";
import { defaults } from "./settings/preferences";
const SettingsPage = lazy(() => import("./settings/SettingsPage"));
import {
  Store,
  LayoutDashboard,
  Package,
  Boxes,
  Users,
  ReceiptText,
  History,
  ChartNoAxesCombined,
  FileText,
  Settings,
  LogOut,
  ChevronDown,
  FlaskConical,
  X,
  UserRound,
} from "lucide-react";
import {
  SidebarProvider,
  Sidebar,
  SidebarHeader,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupLabel,
  SidebarMenu,
  SidebarMenuItem,
  SidebarMenuButton,
  SidebarInset,
  SidebarTrigger,
  useSidebar,
} from "@/components/ui/sidebar";
import { TooltipProvider } from "@/components/ui/tooltip";
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
} from "@/components/ui/dropdown-menu";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { Separator } from "@/components/ui/separator";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";

import { createLedger, withCatalog } from "./inventory/ledger";
import { seedAccounts } from "./customers/accounts";
import { seedExpenses } from "./expenses/records";
const Expenses = lazy(() => import("./expenses/Expenses"));
const Sales = lazy(() => import("./sales/Sales"));
const Reports = lazy(() => import("./reports/Reports"));
const Analytics = lazy(() => import("./analytics/Analytics"));
const Customers = lazy(() => import("./customers/Customers"));
const Inventory = lazy(() => import("./inventory/Inventory"));
import type { Period } from "./dashboard/data";
import Dashboard from "./dashboard/Dashboard";
import { Toaster } from "@/components/ui/sonner";
const Products = lazy(() => import("./products/Products"));
function subscribe(update: () => void) {
  window.addEventListener("popstate", update);
  return () => window.removeEventListener("popstate", update);
}
function route() {
  if (location.pathname.replace(/\/$/, "") === "/settings") return "Settings";
  if (location.pathname.replace(/\/$/, "") === "/analytics") return "Analytics";
  if (location.pathname.replace(/\/$/, "") === "/reports") return "Reports";
  if (location.pathname.replace(/\/$/, "") === "/sales") return "Sales";
  if (location.pathname.replace(/\/$/, "") === "/expenses") return "Expenses";
  if (location.pathname.replace(/\/$/, "") === "/customers") return "Customers";
  if (location.pathname.replace(/\/$/, "") === "/inventory") return "Inventory";
  return location.pathname.replace(/\/$/, "") === "/products"
    ? "Products"
    : "Dashboard";
}
function navigate(name: string) {
  if (name !== route()) {
    history.pushState(
      null,
      "",
      name === "Dashboard" ? "/" : "/" + name.toLowerCase(),
    );
    window.dispatchEvent(new PopStateEvent("popstate"));
  }
  window.scrollTo(0, 0);
}
const groups = [
  ["Overview", [["Dashboard", LayoutDashboard]]],
  [
    "Management",
    [
      ["Products", Package],
      ["Inventory", Boxes],
      ["Customers", Users],
      ["Expenses", ReceiptText],
    ],
  ],
  [
    "Insights",
    [
      ["Sales", History],
      ["Reports", FileText],
      ["Analytics", ChartNoAxesCombined],
    ],
  ],
] as const;

const navStyle =
  "h-11 gap-3 data-active:bg-emerald-100 data-active:text-emerald-900 dark:data-active:bg-emerald-950 dark:data-active:text-emerald-200";
function Navigation({ page }: { page: string }) {
  const { setOpenMobile, isMobile } = useSidebar();
  return (
    <Sidebar collapsible="icon">
      <SidebarHeader className="h-16 justify-center border-b">
        <div className="flex items-center gap-2.5 px-2 text-lg font-semibold tracking-tight group-data-[collapsible=icon]:px-0">
          <span className="grid size-8 shrink-0 place-items-center rounded-lg bg-emerald-600 text-white">
            <Store className="size-5" />
          </span>
          <span className="whitespace-nowrap group-data-[collapsible=icon]:hidden">
            Sari POS
          </span>
          {isMobile && (
            <button
              aria-label="Close navigation"
              className="ml-auto grid size-11 place-items-center rounded-lg hover:bg-muted"
              onClick={() => setOpenMobile(false)}
            >
              <X className="size-5" />
            </button>
          )}
        </div>
      </SidebarHeader>
      <SidebarContent
        role="navigation"
        aria-label="Portal pages"
        className="gap-1 pt-2 group-data-[collapsible=icon]:overflow-y-auto"
      >
        {groups.map(([title, items]) => (
          <SidebarGroup key={title}>
            <SidebarGroupLabel>{title}</SidebarGroupLabel>
            <SidebarMenu>
              {items.map(([name, Icon]) => {
                const active = name === page;
                return (
                  <SidebarMenuItem key={name}>
                    <SidebarMenuButton
                      tooltip={name}
                      aria-current={active ? "page" : undefined}
                      isActive={active}
                      className={navStyle}
                      onClick={() => {
                        setOpenMobile(false);
                        navigate(name);
                      }}
                    >
                      <Icon />
                      <span>{name}</span>
                    </SidebarMenuButton>
                  </SidebarMenuItem>
                );
              })}
            </SidebarMenu>
          </SidebarGroup>
        ))}
      </SidebarContent>
      <SidebarFooter className="border-t">
        <SidebarMenuButton
          tooltip="Settings"
          isActive={page === "Settings"}
          aria-current={page === "Settings" ? "page" : undefined}
          className={navStyle}
          onClick={() => {
            setOpenMobile(false);
            navigate("Settings");
          }}
        >
          <Settings />
          <span>Settings</span>
        </SidebarMenuButton>
      </SidebarFooter>
    </Sidebar>
  );
}

function PageLoading({ page }: { page: string }) {
  return (
    <div role="status" className="grid gap-4">
      <span className="text-sm text-muted-foreground">Loading {page}…</span>
      <Skeleton className="h-11 w-48" />
      <Skeleton className="h-56" />
    </div>
  );
}
type Props = {
  email?: string;
  store: string | undefined;
  signOut: () => void;
  leaving: boolean;
  logoutFailed: boolean;
};
export default function Portal({
  email,
  store,
  signOut,
  leaving,
  logoutFailed,
}: Props) {
  const [preferences, update] = useState(defaults);
  const displayName = preferences.name || store;
  useEffect(() => {
    if (!preferences.dark) return;
    const root = document.documentElement;
    root.classList.add("dark");
    return () => root.classList.remove("dark");
  }, [preferences.dark]);
  const [period, setPeriod] = useState<Period>(7);
  const [now] = useState(() => new Date());
  const [accounts, setAccounts] = useState(() => seedAccounts(now));
  const [expenses, setExpenses] = useState(() => seedExpenses(now));
  const [ledger, setLedger] = useState(() => createLedger(now.getTime()));
  const page = useSyncExternalStore(subscribe, route);
  useEffect(() => {
    const original = document.title;
    document.title = page + " · Sari POS";
    return () => {
      document.title = original;
    };
  }, [page]);
  const snapshot = Math.max(
    now.getTime(),
    ...expenses.map((e) => e.correction?.at ?? e.at),
    ledger.moves[0]?.at ?? 0,
    ...accounts.map((a) => a.history[0]?.at ?? 0),
  );
  return (
    <TooltipProvider>
      <SidebarProvider className="md:max-lg:[--sidebar-width:13rem]!">
        <a
          href="#page-content"
          className="sr-only focus:not-sr-only focus:fixed focus:top-2 focus:left-2 focus:z-50 focus:rounded-lg focus:bg-background focus:p-3"
        >
          Skip to content
        </a>
        <Navigation page={page} />
        <Toaster
          theme={preferences.dark ? "dark" : "light"}
          position="bottom-center"
        />
        <SidebarInset className="min-w-0 bg-muted/30">
          <header className="sticky top-0 z-10 flex h-16 items-center gap-2 border-b bg-background px-3 sm:gap-4 sm:px-6">
            <SidebarTrigger className="size-11 shrink-0" />
            <Separator
              orientation="vertical"
              className="self-center! data-vertical:h-5"
            />
            <span
              title={displayName}
              className="min-w-0 truncate text-sm font-medium"
            >
              {displayName ?? "Owner portal"}
            </span>
            <Badge
              variant="outline"
              className="ml-auto shrink-0 gap-1.5 border-amber-200 bg-amber-50 text-amber-900"
            >
              <FlaskConical />
              Sample data
            </Badge>
            <DropdownMenu>
              <DropdownMenuTrigger
                aria-label="Owner menu"
                className="flex min-h-11 min-w-11 shrink-0 items-center justify-center gap-2 rounded-full outline-offset-4"
              >
                <Avatar aria-hidden="true">
                  <AvatarFallback className="bg-emerald-100 text-sm font-semibold text-emerald-800">
                    <UserRound className="size-4" />
                  </AvatarFallback>
                </Avatar>
                <span className="hidden text-sm sm:block">Owner</span>
                <ChevronDown className="hidden size-4 sm:block" />
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-44">
                <DropdownMenuItem onClick={() => navigate("Settings")}>
                  <Settings />
                  Settings
                </DropdownMenuItem>
                <DropdownMenuItem disabled={leaving} onClick={signOut}>
                  <LogOut />
                  Sign out
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </header>
          <div
            id="page-content"
            tabIndex={-1}
            className="mx-auto flex w-full max-w-[1560px] flex-col gap-5 p-4 tabular-nums sm:p-6 xl:gap-6 xl:p-8"
          >
            <span role="status" className="sr-only">
              {page} page
            </span>
            {logoutFailed && (
              <p role="alert">Couldn’t sign out. Please try again.</p>
            )}
            {store === undefined ? (
              <div role="status" className="grid gap-5">
                <span className="sr-only">Loading your store…</span>
                <Skeleton className="h-10 w-40" />
                <div className="grid grid-cols-2 gap-4 xl:grid-cols-4">
                  {[1, 2, 3, 4].map((i) => (
                    <Skeleton key={i} className="h-32" />
                  ))}
                </div>
                <Skeleton className="h-80" />
              </div>
            ) : page === "Settings" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <SettingsPage
                  store={store}
                  email={email}
                  preferences={preferences}
                  update={update}
                  signOut={signOut}
                  leaving={leaving}
                />
              </Suspense>
            ) : page === "Products" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Products
                  items={ledger.items}
                  setItems={(change) => {
                    const at = Date.now();
                    setLedger((old) =>
                      withCatalog(
                        old,
                        typeof change === "function"
                          ? change(old.items)
                          : change,
                        at,
                      ),
                    );
                  }}
                />
              </Suspense>
            ) : page === "Analytics" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Analytics
                  snapshot={snapshot}
                  accounts={accounts}
                  expenses={expenses}
                  ledger={ledger}
                  period={period}
                  setPeriod={setPeriod}
                />
              </Suspense>
            ) : page === "Reports" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Reports
                  snapshot={snapshot}
                  accounts={accounts}
                  expenses={expenses}
                  ledger={ledger}
                  period={period}
                />
              </Suspense>
            ) : page === "Sales" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Sales snapshot={snapshot} period={period} />
              </Suspense>
            ) : page === "Expenses" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Expenses records={expenses} commit={setExpenses} />
              </Suspense>
            ) : page === "Customers" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Customers accounts={accounts} commit={setAccounts} />
              </Suspense>
            ) : page === "Inventory" ? (
              <Suspense fallback={<PageLoading page={page} />}>
                <Inventory ledger={ledger} commit={setLedger} />
              </Suspense>
            ) : (
              <Dashboard
                expenses={expenses}
                accounts={accounts}
                snapshot={snapshot}
                viewSales={() => navigate("Sales")}
                ledger={ledger}
                period={period}
                setPeriod={setPeriod}
              />
            )}
          </div>
        </SidebarInset>
      </SidebarProvider>
    </TooltipProvider>
  );
}

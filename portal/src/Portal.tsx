import { useState, lazy, Suspense, useSyncExternalStore } from "react";
import {
  Store,
  LayoutDashboard,
  Package,
  Boxes,
  Users,
  ReceiptText,
  ChartNoAxesCombined,
  FileText,
  Settings,
  LogOut,
  ChevronDown,
  FlaskConical,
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
      ["Reports", FileText],
      ["Analytics", ChartNoAxesCombined],
    ],
  ],
] as const;

function Navigation({ page }: { page: string }) {
  const { setOpenMobile } = useSidebar();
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
        </div>
      </SidebarHeader>
      <SidebarContent className="gap-1 pt-2">
        {groups.map(([title, items]) => (
          <SidebarGroup key={title}>
            <SidebarGroupLabel>{title}</SidebarGroupLabel>
            <SidebarMenu>
              {items.map(([name, Icon]) => {
                const enabled =
                  name === "Dashboard" ||
                  name === "Products" ||
                  name === "Inventory";
                const active = name === page;
                return (
                  <SidebarMenuItem key={name}>
                    <SidebarMenuButton
                      tooltip={enabled ? name : undefined}
                      disabled={!enabled}
                      aria-current={active ? "page" : undefined}
                      isActive={active}
                      className="h-10 gap-3 data-active:bg-emerald-100/70 data-active:text-emerald-800"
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
        <SidebarMenuButton disabled className="h-10">
          <Settings />
          <span>Settings</span>
        </SidebarMenuButton>
      </SidebarFooter>
    </Sidebar>
  );
}

type Props = {
  store: string | undefined;
  signOut: () => void;
  leaving: boolean;
  logoutFailed: boolean;
};
export default function Portal({
  store,
  signOut,
  leaving,
  logoutFailed,
}: Props) {
  const [period, setPeriod] = useState<Period>(7);
  const [now] = useState(() => new Date());
  const [ledger, setLedger] = useState(() => createLedger(now.getTime()));
  const page = useSyncExternalStore(subscribe, route);
  return (
    <TooltipProvider>
      <SidebarProvider>
        <Navigation page={page} />
        <Toaster theme="light" position="bottom-center" />
        <SidebarInset className="min-w-0 bg-muted/30">
          <header className="sticky top-0 z-10 flex h-16 items-center gap-2 border-b bg-background px-3 sm:gap-4 sm:px-6">
            <SidebarTrigger className="size-9 shrink-0" />
            <Separator
              orientation="vertical"
              className="self-center! data-vertical:h-5"
            />
            <span
              title={store}
              className="min-w-0 truncate text-sm font-medium"
            >
              {store ?? "Owner portal"}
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
                className="flex shrink-0 items-center gap-2 rounded-full outline-offset-4"
              >
                <Avatar>
                  <AvatarFallback className="bg-emerald-100 text-sm font-semibold text-emerald-800">
                    {store?.[0]?.toUpperCase() ?? "O"}
                  </AvatarFallback>
                </Avatar>
                <span className="hidden text-sm sm:block">Owner</span>
                <ChevronDown className="hidden size-4 sm:block" />
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-44">
                <DropdownMenuItem disabled={leaving} onClick={signOut}>
                  <LogOut />
                  Sign out
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </header>
          <div className="mx-auto flex w-full max-w-[1560px] flex-col gap-5 p-4 tabular-nums sm:p-6 xl:gap-6 xl:p-8">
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
            ) : page === "Products" ? (
              <Suspense fallback={<Skeleton className="h-72" />}>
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
            ) : page === "Inventory" ? (
              <Suspense fallback={<Skeleton className="h-72" />}>
                <Inventory ledger={ledger} commit={setLedger} />
              </Suspense>
            ) : (
              <Dashboard
                now={now}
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

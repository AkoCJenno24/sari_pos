import { lazy, Suspense } from "react";
import { useEffect, useState } from "react";
import { Store } from "lucide-react";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardHeader,
  CardTitle,
  CardDescription,
  CardContent,
} from "@/components/ui/card";
import { Spinner } from "@/components/ui/spinner";
import { ownerStore, supabase } from "./supabase";
const Login = lazy(() =>
  import("./Login").then(({ Login }) => ({ default: Login })),
);

const Portal = lazy(() => import("./Portal"));
function Welcome({ ownerId, email }: { ownerId: string; email?: string }) {
  const [store, setStore] = useState<string | null>();
  const [failed, setFailed] = useState(false);
  const [attempt, retry] = useState(0);
  const [leaving, setLeaving] = useState(false);
  const [logoutFailed, setLogoutFailed] = useState(false);

  useEffect(() => {
    const request = new AbortController();
    ownerStore(ownerId, request.signal)
      .then((name) => {
        if (!request.signal.aborted) setStore(name);
      })
      .catch(() => {
        if (!request.signal.aborted) setFailed(true);
      });
    return () => request.abort();
  }, [ownerId, attempt]);

  async function signOut() {
    setLeaving(true);
    try {
      const { error } = await supabase.auth.signOut({ scope: "local" });
      if (error) throw error;
    } catch {
      setLogoutFailed(true);
      setLeaving(false);
    }
  }
  if (!failed && store !== null)
    return (
      <Suspense
        fallback={
          <Spinner className="mx-auto mt-12" aria-label="Loading dashboard" />
        }
      >
        <Portal
          email={email}
          store={store}
          signOut={signOut}
          leaving={leaving}
          logoutFailed={logoutFailed}
        />
      </Suspense>
    );
  return (
    <main className="mx-auto flex min-h-svh max-w-sm items-center p-4">
      <Card>
        <CardHeader>
          <CardTitle>
            <h1 className="text-xl font-semibold tracking-tight">
              Owner portal
            </h1>
          </CardTitle>
          <CardDescription className="break-words" aria-live="polite">
            {failed
              ? "We couldn’t load your store. Check your connection and try again."
              : "Finish setting up your store in the Sari POS mobile app."}
          </CardDescription>
        </CardHeader>
        <CardContent className="grid gap-3">
          {failed && (
            <Button
              onClick={() => {
                setFailed(false);
                retry(attempt + 1);
              }}
            >
              Try again
            </Button>
          )}
          {logoutFailed && (
            <p role="alert">Couldn’t sign out. Please try again.</p>
          )}
          <Button variant="outline" disabled={leaving} onClick={signOut}>
            {leaving && <Spinner />}Sign out
          </Button>
        </CardContent>
      </Card>
    </main>
  );
}

export default function App() {
  const [owner, setOwner] = useState<{ id: string; email?: string } | null>();
  useEffect(() => {
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setOwner(
        session ? { id: session.user.id, email: session.user.email } : null,
      );
    });
    return () => subscription.unsubscribe();
  }, []);
  if (owner)
    return <Welcome key={owner.id} ownerId={owner.id} email={owner.email} />;
  return (
    <main className="flex min-h-svh items-center justify-center bg-muted/40 px-4 py-8">
      <div className="flex w-full max-w-sm flex-col gap-6">
        <div className="flex items-center justify-center gap-2.5 text-xl font-semibold tracking-tight">
          <span className="grid size-9 place-items-center rounded-xl bg-emerald-600 text-white">
            <Store className="size-5" aria-hidden="true" />
          </span>
          Sari POS
        </div>
        {owner === undefined ? (
          <Spinner className="mx-auto" aria-label="Checking your session" />
        ) : (
          <Suspense
            fallback={
              <Spinner className="mx-auto" aria-label="Loading sign in" />
            }
          >
            <Login />
          </Suspense>
        )}
      </div>
    </main>
  );
}

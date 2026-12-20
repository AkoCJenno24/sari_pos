import { createClient } from "@supabase/supabase-js";

export const supabase = createClient(
  import.meta.env.VITE_SUPABASE_URL,
  import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY,
  { auth: { detectSessionInUrl: false } },
);

export async function ownerStore(ownerId: string, signal: AbortSignal) {
  const { data, error } = await supabase
    .from("stores")
    .select("store_name,setup_completed_at")
    .eq("owner_id", ownerId)
    .order("registered_at", { ascending: true })
    .limit(1)
    .abortSignal(signal)
    .maybeSingle();
  if (error) throw error;
  return data?.setup_completed_at ? (data.store_name as string) : null;
}

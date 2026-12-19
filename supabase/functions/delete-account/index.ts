import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing Authorization" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: userData, error: userErr } = await userClient.auth.getUser();
    if (userErr || !userData.user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const userId = userData.user.id;
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // 1. Collect all backup files from store_backups AND enumerate bucket prefix
    //    so orphaned uploads from interrupted backups are also purged.
    const { data: backups, error: listDbErr } = await adminClient
      .from("store_backups")
      .select("storage_path")
      .eq("owner_id", userId);
    if (listDbErr) {
      return new Response(JSON.stringify({ error: listDbErr.message }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    const pathSet = new Set<string>();
    for (const r of backups ?? []) {
      const p = r.storage_path as string | null;
      if (p && p.startsWith(`${userId}/`)) pathSet.add(p);
    }

    const prefixesToScan = [userId];
    while (prefixesToScan.length > 0) {
      const prefix = prefixesToScan.pop()!;
      const { data: listed, error: listStorageErr } = await adminClient.storage
        .from("sari-pos-backups")
        .list(prefix, { limit: 1000 });
      if (listStorageErr) {
        return new Response(
          JSON.stringify({ error: listStorageErr.message }),
          {
            status: 500,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }
      for (const entry of listed ?? []) {
        const full = `${prefix}/${entry.name}`;
        if (entry.id === null) {
          prefixesToScan.push(full);
        } else if (full.startsWith(`${userId}/`)) {
          pathSet.add(full);
        }
      }
    }

    const paths = Array.from(pathSet);
    for (let i = 0; i < paths.length; i += 100) {
      const { error: rmErr } = await adminClient.storage
        .from("sari-pos-backups")
        .remove(paths.slice(i, i + 100));
      if (rmErr) {
        return new Response(JSON.stringify({ error: rmErr.message }), {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
    }

    // 2. Delete store records (cascades store_backups).
    const { error: deleteStoreErr } = await adminClient
      .from("stores")
      .delete()
      .eq("owner_id", userId);
    if (deleteStoreErr) {
      return new Response(JSON.stringify({ error: deleteStoreErr.message }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 3. Permanently delete the Supabase Auth user.
    const { error: deleteErr } = await adminClient.auth.admin.deleteUser(
      userId,
    );
    if (deleteErr) {
      return new Response(
        JSON.stringify({ error: deleteErr.message }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    return new Response(JSON.stringify({ deleted: true }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err instanceof Error ? err.message : "Failed" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const PACKAGE_NAME = "ph.saripos.app";
const PLAY_SCOPE = "https://www.googleapis.com/auth/androidpublisher";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonRes(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function base64UrlEncode(data: Uint8Array): string {
  let bin = "";
  for (const b of data) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

function pemToArrayBuffer(pem: string): ArrayBuffer {
  const b64 = pem
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");
  const bin = atob(b64);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes.buffer;
}

async function getGoogleAccessToken(
  clientEmail: string,
  privateKeyPem: string,
): Promise<string> {
  const nowSec = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(
    new TextEncoder().encode(JSON.stringify({ alg: "RS256", typ: "JWT" })),
  );
  const claim = base64UrlEncode(
    new TextEncoder().encode(
      JSON.stringify({
        iss: clientEmail,
        scope: PLAY_SCOPE,
        aud: "https://oauth2.googleapis.com/token",
        iat: nowSec,
        exp: nowSec + 3600,
      }),
    ),
  );
  const unsigned = `${header}.${claim}`;
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToArrayBuffer(privateKeyPem),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsigned),
  );
  const assertion = `${unsigned}.${base64UrlEncode(new Uint8Array(sig))}`;

  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  if (!tokenRes.ok) {
    throw new Error(`Google OAuth failed (${tokenRes.status})`);
  }
  const tokenJson = (await tokenRes.json()) as { access_token?: string };
  if (!tokenJson.access_token) {
    throw new Error("Missing Google access_token");
  }
  return tokenJson.access_token;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonRes({ error: "Method not allowed" }, 405);
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonRes({ error: "Missing Authorization" }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const playServiceAccountRaw =
      Deno.env.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") ?? "";

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: userData, error: userErr } = await userClient.auth.getUser();
    if (userErr || !userData.user) {
      return jsonRes({ error: "Unauthorized" }, 401);
    }

    const body = (await req.json()) as {
      storeId?: string;
      productId?: string;
      purchaseToken?: string;
    };
    const storeId = (body.storeId ?? "").trim();
    const productId = (body.productId ?? "").trim();
    const purchaseToken = (body.purchaseToken ?? "").trim();
    if (!storeId || !productId || !purchaseToken) {
      return jsonRes({ error: "Missing storeId, productId, or purchaseToken" }, 400);
    }

    if (!playServiceAccountRaw) {
      return jsonRes(
        {
          error:
            "Google Play billing verification is not configured on the server yet.",
        },
        503,
      );
    }

    const userId = userData.user.id;
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // Verify caller owns this store before contacting Google Play.
    const { data: storeRow, error: storeErr } = await adminClient
      .from("stores")
      .select("id, owner_id, trial_starts_at, trial_ends_at, paid_expires_at")
      .eq("id", storeId)
      .eq("owner_id", userId)
      .maybeSingle();
    if (storeErr || !storeRow) {
      return jsonRes({ error: "Store not found or unauthorized" }, 403);
    }

    const sa = JSON.parse(playServiceAccountRaw) as {
      client_email?: string;
      private_key?: string;
    };
    if (!sa.client_email || !sa.private_key) {
      return jsonRes({ error: "Invalid Google Play service account config" }, 500);
    }

    const accessToken = await getGoogleAccessToken(
      sa.client_email,
      sa.private_key,
    );
    const playUrl =
      `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/` +
      `${encodeURIComponent(PACKAGE_NAME)}/purchases/subscriptionsv2/tokens/` +
      `${encodeURIComponent(purchaseToken)}`;
    const playRes = await fetch(playUrl, {
      headers: { Authorization: `Bearer ${accessToken}` },
    });
    if (!playRes.ok) {
      return jsonRes(
        { error: `Google Play verification rejected (${playRes.status})` },
        playRes.status === 404 ? 404 : 400,
      );
    }

    const playData = (await playRes.json()) as {
      subscriptionState?: string;
      lineItems?: Array<{ productId?: string; expiryTime?: string }>;
    };
    const items = playData.lineItems ?? [];
    let maxExpiryIso: string | null = null;
    let maxExpiryMs = 0;
    for (const item of items) {
      if (item.productId && item.productId !== productId) continue;
      if (!item.expiryTime) continue;
      const ms = Date.parse(item.expiryTime);
      if (!Number.isNaN(ms) && ms > maxExpiryMs) {
        maxExpiryMs = ms;
        maxExpiryIso = item.expiryTime;
      }
    }

    const validStates = new Set([
      "SUBSCRIPTION_STATE_ACTIVE",
      "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
      "SUBSCRIPTION_STATE_CANCELED",
    ]);
    if (
      !maxExpiryIso ||
      maxExpiryMs <= Date.now() ||
      !validStates.has(playData.subscriptionState ?? "")
    ) {
      return jsonRes({ error: "Subscription is not active" }, 400);
    }

    const { error: updateErr } = await adminClient
      .from("stores")
      .update({
        paid_expires_at: maxExpiryIso,
        updated_at: new Date().toISOString(),
      })
      .eq("id", storeId)
      .eq("owner_id", userId);
    if (updateErr) {
      return jsonRes({ error: updateErr.message }, 500);
    }

    return jsonRes({
      verified: true,
      paid_expires_at: maxExpiryIso,
      trial_starts_at: storeRow.trial_starts_at,
      trial_ends_at: storeRow.trial_ends_at,
    });
  } catch (err) {
    return jsonRes(
      { error: err instanceof Error ? err.message : "Verification failed" },
      500,
    );
  }
});

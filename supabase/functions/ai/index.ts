// Edge Function "ai": intermediario seguro hacia Anthropic.
// La API key vive SOLO acá (secret ANTHROPIC_API_KEY), nunca en el navegador.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  const json = (b: unknown, s = 200) =>
    new Response(JSON.stringify(b), { status: s, headers: { ...cors, "content-type": "application/json" } });

  const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

  // 1) ¿Quién es?
  const token = (req.headers.get("Authorization") || "").replace("Bearer ", "");
  const { data: { user }, error } = await sb.auth.getUser(token);
  if (error || !user) return json({ error: "No autorizado. Iniciá sesión." }, 401);

  // 2) ¿Tiene la IA habilitada? (lista de mails permitidos)
  const allowed = (Deno.env.get("ALLOWED_EMAILS") || "").toLowerCase().split(",").map((s) => s.trim()).filter(Boolean);
  if (!allowed.includes((user.email || "").toLowerCase())) {
    return json({ error: "Tu cuenta no tiene la IA habilitada." }, 403);
  }

  // 3) Límite diario por usuario (cuida tu gasto)
  const day = new Date().toISOString().slice(0, 10);
  const limit = Number(Deno.env.get("DAILY_LIMIT") || 60);
  const { data: row } = await sb.from("ai_usage").select("n").eq("user_id", user.id).eq("day", day).maybeSingle();
  const n = row?.n || 0;
  if (n >= limit) return json({ error: "Llegaste al límite diario de IA. Mañana se renueva." }, 429);
  await sb.from("ai_usage").upsert({ user_id: user.id, day, n: n + 1 });

  // 4) Reenviar a Anthropic con parámetros acotados
  let b: any;
  try { b = await req.json(); } catch { return json({ error: "Pedido inválido" }, 400); }
  if (!Array.isArray(b.messages) || b.messages.length === 0 || b.messages.length > 14) {
    return json({ error: "Pedido inválido" }, 400);
  }
  const r = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-api-key": Deno.env.get("ANTHROPIC_API_KEY")!,
      "anthropic-version": "2023-06-01",
    },
    body: JSON.stringify({
      model: "claude-sonnet-5-5",
      max_tokens: Math.min(Number(b.max_tokens) || 1000, 2500),
      system: String(b.system || "").slice(0, 8000),
      messages: b.messages,
    }),
  });
  return new Response(await r.text(), { status: r.status, headers: { ...cors, "content-type": "application/json" } });
});

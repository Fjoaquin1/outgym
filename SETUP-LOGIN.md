# Activar login con Google + base de datos + IA con tu key oculta

Todo gratis y sin tarjeta (Supabase plan Free + Google Cloud OAuth). ~20 minutos, una sola vez.

## 1. Crear el proyecto en Supabase
1. https://supabase.com → **New project** (nombre `outgym`, región cercana, guardá la contraseña de la base).
2. Menú **SQL Editor** → pegá el contenido de `supabase/schema.sql` → **Run**.

## 2. Login con Google
1. https://console.cloud.google.com → crear proyecto `outgym`.
2. **APIs y servicios → Pantalla de consentimiento de OAuth** → tipo **Externo** → completá nombre de app y tu mail.
   - Dejala en modo **Pruebas** y en **Usuarios de prueba** agregá tu mail y el de tu novia.
     Así solo ustedes dos pueden entrar y no hace falta verificar la app con Google.
3. **Credenciales → Crear credenciales → ID de cliente de OAuth → Aplicación web**.
   - **URI de redireccionamiento autorizado**: `https://TU-PROYECTO.supabase.co/auth/v1/callback`
     (el dominio exacto está en Supabase → Authentication → Providers → Google).
   - Copiá **Client ID** y **Client secret**.
4. Supabase → **Authentication → Providers → Google** → activar → pegar Client ID y Secret → Save.
5. Supabase → **Authentication → URL Configuration**:
   - **Site URL**: `https://fjoaquin1.github.io/outgym/`
   - **Redirect URLs**: agregá `https://fjoaquin1.github.io/outgym/`

## 3. La IA con tu key oculta
1. Supabase → **Edge Functions → Deploy a new function → Via Editor** → nombre exacto: `ai` →
   pegá el contenido de `supabase/functions/ai/index.ts` → **Deploy**.
2. **Edge Functions → Secrets** (o Project Settings → Edge Functions) → agregá:
   - `ANTHROPIC_API_KEY` = tu key de Anthropic (queda solo en el servidor)
   - `ALLOWED_EMAILS` = `tumail@gmail.com,mailnovia@gmail.com` (solo ellos pueden usar la IA)
   - `DAILY_LIMIT` = `60` (usos de IA por persona por día; opcional)

## 4. Pasarme dos valores
Supabase → **Project Settings → API**:
- **Project URL** (`https://xxxx.supabase.co`)
- **anon public key**

Ambos son públicos por diseño: es seguro compartirlos. **Nunca** compartas la `service_role` key ni tu key de Anthropic.
Con esos dos valores se completan en `index.html` (`const CFG`) y se publica.

## Cómo queda
- Cada persona entra con Google y ve **solo sus datos** (la base lo garantiza con reglas por usuario).
- Tu key de Anthropic no está en la página ni en el navegador de nadie.
- Si alguien sin mail permitido entra, la app funciona pero la IA responde "no habilitada".
- La primera vez que entres desde el dispositivo donde ya usabas la app, te ofrece importar tus datos actuales.

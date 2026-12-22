-- Outgym: datos por usuario. Pegar en Supabase > SQL Editor > Run.

create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.user_data enable row level security;

-- Permisos de tabla para usuarios con sesión iniciada (las policies de abajo los limitan a su propia fila).
grant select, insert, update, delete on public.user_data to authenticated;

-- Cada usuario solo puede ver y modificar SU fila.
drop policy if exists "own select" on public.user_data;
drop policy if exists "own insert" on public.user_data;
drop policy if exists "own update" on public.user_data;
drop policy if exists "own delete" on public.user_data;
create policy "own select" on public.user_data for select using (auth.uid() = user_id);
create policy "own insert" on public.user_data for insert with check (auth.uid() = user_id);
create policy "own update" on public.user_data for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own delete" on public.user_data for delete using (auth.uid() = user_id);

-- Contador diario de usos de IA (solo lo toca la función del servidor).
create table if not exists public.ai_usage (
  user_id uuid references auth.users(id) on delete cascade,
  day date not null,
  n int not null default 0,
  primary key (user_id, day)
);
alter table public.ai_usage enable row level security;  -- sin policies: nadie desde el navegador

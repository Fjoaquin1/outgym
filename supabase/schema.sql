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


-- ===== Ranking de rachas con amigos (opcional, solo si el usuario lo activa) =====
create table if not exists public.shared_stats (
  user_id uuid primary key references auth.users(id) on delete cascade,
  code text unique not null,
  name text,
  streak int not null default 0,
  week_workouts int not null default 0,
  week_goal int not null default 3,
  level int not null default 1,
  updated_at timestamptz not null default now()
);
create table if not exists public.friend_links (
  user_id uuid references auth.users(id) on delete cascade,
  friend_id uuid references auth.users(id) on delete cascade,
  primary key (user_id, friend_id)
);
alter table public.shared_stats enable row level security;
alter table public.friend_links enable row level security;
grant select, insert, update, delete on public.shared_stats to authenticated;
grant select, delete on public.friend_links to authenticated;

drop policy if exists "stats select" on public.shared_stats;
drop policy if exists "stats insert" on public.shared_stats;
drop policy if exists "stats update" on public.shared_stats;
drop policy if exists "stats delete" on public.shared_stats;
create policy "stats select" on public.shared_stats for select using (
  auth.uid() = user_id or exists (select 1 from public.friend_links f where f.user_id = auth.uid() and f.friend_id = shared_stats.user_id)
);
create policy "stats insert" on public.shared_stats for insert with check (auth.uid() = user_id);
create policy "stats update" on public.shared_stats for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "stats delete" on public.shared_stats for delete using (auth.uid() = user_id);

drop policy if exists "links select" on public.friend_links;
drop policy if exists "links delete" on public.friend_links;
create policy "links select" on public.friend_links for select using (auth.uid() = user_id);
create policy "links delete" on public.friend_links for delete using (auth.uid() = user_id or auth.uid() = friend_id);

-- Agregar amigo por código: crea el vínculo en los dos sentidos.
create or replace function public.add_friend(c text) returns void
language plpgsql security definer set search_path = public as $$
declare fid uuid;
begin
  select user_id into fid from public.shared_stats where code = upper(trim(c));
  if fid is null then raise exception 'Código inválido'; end if;
  if fid = auth.uid() then raise exception 'Ese es tu propio código'; end if;
  insert into public.friend_links (user_id, friend_id) values (auth.uid(), fid), (fid, auth.uid()) on conflict do nothing;
end $$;
revoke all on function public.add_friend(text) from public;
grant execute on function public.add_friend(text) to authenticated;

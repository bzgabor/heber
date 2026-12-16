-- Héber 8 hét alatt: eredmények tárolása
-- Futtasd le egyszer a Supabase-projekt SQL Editorában.

create table if not exists public.heber_progress (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.heber_progress enable row level security;

-- Mindenki csak a saját sorát láthatja és módosíthatja.
drop policy if exists "sajat sor olvasasa"    on public.heber_progress;
drop policy if exists "sajat sor letrehozasa" on public.heber_progress;
drop policy if exists "sajat sor modositasa"  on public.heber_progress;

create policy "sajat sor olvasasa" on public.heber_progress
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "sajat sor letrehozasa" on public.heber_progress
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "sajat sor modositasa" on public.heber_progress
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

grant select, insert, update on public.heber_progress to authenticated;

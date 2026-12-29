-- Neurohack: tabla única de documentos por usuaria, con seguridad por fila.
-- Pegar entero en Supabase → SQL Editor → New query → Run.

create table if not exists public.docs (
  user_id    uuid not null references auth.users(id) on delete cascade,
  col        text not null check (col in ('habits','days','meta','reports')),
  id         text not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, col, id)
);

alter table public.docs enable row level security;

drop policy if exists "docs: cada una ve lo suyo" on public.docs;
create policy "docs: cada una ve lo suyo" on public.docs
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

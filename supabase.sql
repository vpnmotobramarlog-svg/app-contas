-- Pode rodar mais de uma vez: não apaga contas já salvas.
create table if not exists public.contas (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  n text not null check (length(trim(n)) > 0),
  v integer not null check (v > 0),        -- valor total em centavos
  p integer not null default 1 check (p between 1 and 120),
  q integer not null default 0 check (q >= 0 and q <= p),  -- parcelas pagas
  m boolean not null default false,        -- mutada
  s boolean not null default false,        -- somar só a parcela
  ordem integer not null default 0,
  criado_em timestamptz not null default now()
);
alter table public.contas add column if not exists ordem integer not null default 0;
create index if not exists contas_user_idx on public.contas (user_id);

alter table public.contas enable row level security;
drop policy if exists "cada usuario ve e altera so o que e seu" on public.contas;
create policy "cada usuario ve e altera so o que e seu" on public.contas
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

revoke all on public.contas from anon;
grant select, insert, update, delete on public.contas to authenticated;

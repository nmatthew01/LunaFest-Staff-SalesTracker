-- Team Sales Tracker: Supabase schema
-- Run once in Supabase > SQL Editor. Column names match toRow()/fromRow() in Team_Sales_Tracker.html.
-- Safe to run in the same project as SambungWarga: no table names overlap.

create table if not exists public.sales (
  id            text primary key,
  created_at    timestamptz not null default now(),
  seller        text not null,
  product_id    text not null,
  product_name  text,
  qty           integer not null,
  list_price    numeric not null default 0,
  paid          numeric not null default 0,
  discount_pct  numeric not null default 0,
  customer_id   text,
  customer_name text default '',
  undone        boolean not null default false
);
create index if not exists sales_created_at_idx on public.sales (created_at desc);

create table if not exists public.customers (
  id            text primary key,
  name          text not null,
  discount_pct  numeric not null default 0,
  reward_source text default '',
  reward_kind   text default '',
  reward_n      integer default 0,
  updated_at    timestamptz not null default now()
);

create table if not exists public.members (
  name text primary key
);

create table if not exists public.settings (
  key        text primary key,
  value      jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Row-level security. The tracker has no login, so the anon key needs full access to these four tables.
-- Anyone who has the page (and therefore the anon key) can read and change this data.
alter table public.sales     enable row level security;
alter table public.customers enable row level security;
alter table public.members   enable row level security;
alter table public.settings  enable row level security;

drop policy if exists sales_all     on public.sales;
drop policy if exists customers_all on public.customers;
drop policy if exists members_all   on public.members;
drop policy if exists settings_all  on public.settings;

create policy sales_all     on public.sales     for all to anon, authenticated using (true) with check (true);
create policy customers_all on public.customers for all to anon, authenticated using (true) with check (true);
create policy members_all   on public.members   for all to anon, authenticated using (true) with check (true);
create policy settings_all  on public.settings  for all to anon, authenticated using (true) with check (true);

grant select, insert, update, delete on public.sales, public.customers, public.members, public.settings to anon, authenticated;

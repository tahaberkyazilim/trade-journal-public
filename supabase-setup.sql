-- Trade Journal Public — Supabase schema
-- Run in Supabase Dashboard → SQL Editor if your tables differ from this layout.

create extension if not exists "pgcrypto";

create table if not exists public.trades (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  date date,
  session text,
  market text,
  symbol text,
  direction text,
  strategy text,
  timeframe text,
  multiplier numeric,
  entry numeric,
  exit_price numeric,
  stop numeric,
  target numeric,
  size numeric,
  fees numeric default 0,
  risk numeric,
  rule_followed text,
  emotion text,
  tags text,
  screenshot text,
  entry_reason text,
  exit_reason text,
  notes text,
  image jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.trading_plans (
  user_id uuid primary key references auth.users (id) on delete cascade,
  initial_balance numeric,
  max_loss numeric,
  markets text,
  setups text,
  risk text,
  checklist text,
  no_trade text,
  updated_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  week date,
  grade text,
  worked text,
  needs_work text,
  focus text,
  created_at timestamptz not null default now()
);

create index if not exists trades_user_id_date_idx on public.trades (user_id, date desc);
create index if not exists reviews_user_id_created_idx on public.reviews (user_id, created_at desc);

alter table public.trades enable row level security;
alter table public.trading_plans enable row level security;
alter table public.reviews enable row level security;

drop policy if exists "Users manage own trades" on public.trades;
create policy "Users manage own trades"
  on public.trades for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage own plans" on public.trading_plans;
create policy "Users manage own plans"
  on public.trading_plans for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage own reviews" on public.reviews;
create policy "Users manage own reviews"
  on public.reviews for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

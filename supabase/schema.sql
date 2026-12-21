-- AUTO INCOME: базовая схема Supabase
-- Выполнять в Supabase Dashboard -> SQL Editor.
-- Доступ к данным имеют только вошедшие в систему пользователи.
-- Публичные формы заявок подключаются отдельно через Edge Function.

create extension if not exists pgcrypto;

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  client_name text not null,
  contact text not null,
  service text not null,
  details text,
  status text not null default 'new' check (status in ('new','in_progress','done','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  direction text not null check (direction in ('Ozon Design','Цифровые товары','Статьи','Создание сайтов')),
  revenue numeric(12,2) not null default 0 check (revenue >= 0),
  expenses numeric(12,2) not null default 0 check (expenses >= 0),
  sold_at date not null default current_date,
  created_at timestamptz not null default now()
);

alter table public.leads enable row level security;
alter table public.sales enable row level security;

drop policy if exists "admin reads leads" on public.leads;
create policy "admin reads leads" on public.leads
  for select to authenticated using (true);
drop policy if exists "admin manages leads" on public.leads;
create policy "admin manages leads" on public.leads
  for all to authenticated using (true) with check (true);

drop policy if exists "admin reads sales" on public.sales;
create policy "admin reads sales" on public.sales
  for select to authenticated using (true);
drop policy if exists "admin manages sales" on public.sales;
create policy "admin manages sales" on public.sales
  for all to authenticated using (true) with check (true);

-- Не включайте публичную регистрацию. Создайте только свою учётную запись
-- в Authentication -> Users (Invite user), чтобы доступ к панели был закрытым.

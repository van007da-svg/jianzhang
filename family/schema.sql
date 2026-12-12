-- 简账家庭版：Supabase SQL 初始化（可重复执行）
-- Supabase Dashboard -> SQL Editor -> New query -> 粘贴全文执行。
-- 共享家庭账号：全家设备使用同一个 Auth 邮箱/密码。严禁在客户端使用 service_role key。

create table if not exists public.family_transactions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  type text not null check (type in ('income','expense')),
  amount numeric(14,2) not null check (amount > 0),
  member text not null check (member in ('本人','配偶','孩子','家庭共同支出')),
  category text not null,
  transaction_date date not null,
  note text not null default '',
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.family_transactions add column if not exists deleted_at timestamptz;
create index if not exists family_transactions_user_date_idx
  on public.family_transactions(user_id, transaction_date desc);
create index if not exists family_transactions_user_updated_idx
  on public.family_transactions(user_id, updated_at);

create table if not exists public.family_settings (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  family_name text not null default '我们家',
  monthly_budget numeric(14,2) not null default 0 check (monthly_budget >= 0),
  currency text not null default 'CNY' check (currency = 'CNY'),
  updated_at timestamptz not null default now()
);

alter table public.family_transactions enable row level security;
alter table public.family_settings enable row level security;
drop policy if exists "family_transactions_select_own" on public.family_transactions;
create policy "family_transactions_select_own" on public.family_transactions for select to authenticated using (user_id = auth.uid());
drop policy if exists "family_transactions_insert_own" on public.family_transactions;
create policy "family_transactions_insert_own" on public.family_transactions for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "family_transactions_update_own" on public.family_transactions;
create policy "family_transactions_update_own" on public.family_transactions for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "family_transactions_delete_own" on public.family_transactions;
create policy "family_transactions_delete_own" on public.family_transactions for delete to authenticated using (user_id = auth.uid());
drop policy if exists "family_settings_select_own" on public.family_settings;
create policy "family_settings_select_own" on public.family_settings for select to authenticated using (user_id = auth.uid());
drop policy if exists "family_settings_insert_own" on public.family_settings;
create policy "family_settings_insert_own" on public.family_settings for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "family_settings_update_own" on public.family_settings;
create policy "family_settings_update_own" on public.family_settings for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.family_transactions to authenticated;
grant select, insert, update on public.family_settings to authenticated;

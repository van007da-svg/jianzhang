-- 简账家庭版：家庭码 + 家庭密码认证升级
-- 在 Supabase SQL Editor 中执行一次。不会删除现有账单记录。
create extension if not exists pgcrypto;

create table if not exists public.family_accounts (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  family_name text not null default '我们家',
  password_hash text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.family_members (
  family_id uuid not null references public.family_accounts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (family_id, user_id),
  unique (user_id)
);

alter table public.family_transactions add column if not exists family_id uuid references public.family_accounts(id);
alter table public.family_settings add column if not exists family_id uuid references public.family_accounts(id);
create unique index if not exists family_settings_family_id_uidx
  on public.family_settings(family_id) where family_id is not null;

alter table public.family_accounts enable row level security;
alter table public.family_members enable row level security;
drop policy if exists family_members_select_self on public.family_members;
create policy family_members_select_self on public.family_members
  for select to authenticated using (user_id = auth.uid());

create or replace function public.is_family_member(p_family_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.family_members
    where family_id = p_family_id and user_id = auth.uid()
  );
$$;

drop policy if exists "family_transactions_select_own" on public.family_transactions;
drop policy if exists "family_transactions_insert_own" on public.family_transactions;
drop policy if exists "family_transactions_update_own" on public.family_transactions;
drop policy if exists "family_transactions_delete_own" on public.family_transactions;
drop policy if exists family_transactions_select_family on public.family_transactions;
create policy family_transactions_select_family on public.family_transactions
  for select to authenticated using (public.is_family_member(family_id));
drop policy if exists family_transactions_insert_family on public.family_transactions;
create policy family_transactions_insert_family on public.family_transactions
  for insert to authenticated with check (user_id = auth.uid() and public.is_family_member(family_id));
drop policy if exists family_transactions_update_family on public.family_transactions;
create policy family_transactions_update_family on public.family_transactions
  for update to authenticated using (public.is_family_member(family_id))
  with check (public.is_family_member(family_id));
drop policy if exists family_transactions_delete_family on public.family_transactions;
create policy family_transactions_delete_family on public.family_transactions
  for delete to authenticated using (public.is_family_member(family_id));

drop policy if exists "family_settings_select_own" on public.family_settings;
drop policy if exists "family_settings_insert_own" on public.family_settings;
drop policy if exists "family_settings_update_own" on public.family_settings;
drop policy if exists family_settings_select_family on public.family_settings;
create policy family_settings_select_family on public.family_settings
  for select to authenticated using (public.is_family_member(family_id));
drop policy if exists family_settings_insert_family on public.family_settings;
create policy family_settings_insert_family on public.family_settings
  for insert to authenticated with check (user_id = auth.uid() and public.is_family_member(family_id));
drop policy if exists family_settings_update_family on public.family_settings;
create policy family_settings_update_family on public.family_settings
  for update to authenticated using (public.is_family_member(family_id))
  with check (public.is_family_member(family_id));

create or replace function public.create_family_account(p_family_name text, p_password text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_id uuid;
  v_code text;
begin
  if auth.uid() is null then raise exception '请先建立匿名会话'; end if;
  if length(coalesce(p_password,'')) < 8 then raise exception '家庭密码至少 8 位'; end if;
  if exists (select 1 from public.family_members where user_id = auth.uid()) then
    raise exception '当前设备已经加入一个家庭，请先退出';
  end if;
  v_code := upper(substr(encode(gen_random_bytes(8),'hex'),1,10));
  insert into public.family_accounts(code,family_name,password_hash)
  values(v_code,coalesce(nullif(trim(p_family_name),''),'我们家'),crypt(p_password,gen_salt('bf')))
  returning id into v_id;
  insert into public.family_members(family_id,user_id) values(v_id,auth.uid());
  return jsonb_build_object('family_id',v_id,'family_code',v_code);
end;
$$;

create or replace function public.join_family_account(p_code text, p_password text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_id uuid;
  v_code text;
begin
  if auth.uid() is null then raise exception '请先建立匿名会话'; end if;
  if exists (select 1 from public.family_members where user_id = auth.uid()) then
    raise exception '当前设备已经加入一个家庭';
  end if;
  select id,code into v_id,v_code from public.family_accounts
  where code = upper(trim(p_code)) and password_hash = crypt(p_password,password_hash);
  if v_id is null then raise exception '家庭码或家庭密码不正确'; end if;
  insert into public.family_members(family_id,user_id) values(v_id,auth.uid());
  return jsonb_build_object('family_id',v_id,'family_code',v_code);
end;
$$;

revoke all on function public.is_family_member(uuid) from public, anon;
revoke all on function public.create_family_account(text,text) from public, anon;
revoke all on function public.join_family_account(text,text) from public, anon;
grant execute on function public.is_family_member(uuid) to authenticated;
grant execute on function public.create_family_account(text,text) to authenticated;
grant execute on function public.join_family_account(text,text) to authenticated;
grant select on public.family_members to authenticated;
grant select,insert,update,delete on public.family_transactions to authenticated;
grant select,insert,update on public.family_settings to authenticated;

create or replace function public.get_my_family_account()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'family_id', a.id,
    'family_code', a.code,
    'family_name', a.family_name
  )
  from public.family_members m
  join public.family_accounts a on a.id = m.family_id
  where m.user_id = auth.uid()
  limit 1;
$$;
revoke all on function public.get_my_family_account() from public, anon;
grant execute on function public.get_my_family_account() to authenticated;

-- 简账家庭版：修复 family_transactions 同步时的 RLS UPDATE/UPSERT 拒绝
-- 在 Supabase Dashboard -> SQL Editor 中执行。
-- 不删除账单、不重置家庭成员、不更改家庭码或密码。

-- 1) 将旧版个人账单归入其创建者当前所属家庭，避免 family_id=NULL 的旧行
--    在 upsert 冲突转 UPDATE 时被家庭范围策略拒绝。
update public.family_transactions t
set family_id = m.family_id
from public.family_members m
where t.family_id is null
  and t.user_id = m.user_id;

-- 2) 重建账单策略。UPDATE 的 USING 同时允许原创建者更新自己的旧行，
--    但 WITH CHECK 强制更新后必须属于当前用户实际加入的家庭。
alter table public.family_transactions enable row level security;

drop policy if exists "family_transactions_select_own" on public.family_transactions;
drop policy if exists "family_transactions_insert_own" on public.family_transactions;
drop policy if exists "family_transactions_update_own" on public.family_transactions;
drop policy if exists "family_transactions_delete_own" on public.family_transactions;
drop policy if exists family_transactions_select_family on public.family_transactions;
drop policy if exists family_transactions_insert_family on public.family_transactions;
drop policy if exists family_transactions_update_family on public.family_transactions;
drop policy if exists family_transactions_delete_family on public.family_transactions;

create policy family_transactions_select_family
on public.family_transactions
for select to authenticated
using (public.is_family_member(family_id));

create policy family_transactions_insert_family
on public.family_transactions
for insert to authenticated
with check (
  user_id = auth.uid()
  and public.is_family_member(family_id)
);

create policy family_transactions_update_family
on public.family_transactions
for update to authenticated
using (
  user_id = auth.uid()
  or public.is_family_member(family_id)
)
with check (
  user_id = auth.uid()
  and public.is_family_member(family_id)
);

create policy family_transactions_delete_family
on public.family_transactions
for delete to authenticated
using (public.is_family_member(family_id));

grant select, insert, update, delete
on public.family_transactions to authenticated;

-- 3) 验证：当前登录用户应能查到自己的家庭成员关系。
select
  m.family_id,
  m.user_id,
  a.code as family_code,
  a.family_name
from public.family_members m
join public.family_accounts a on a.id = m.family_id
where m.user_id = auth.uid();

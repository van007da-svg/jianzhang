-- 简账家庭版稳定性补丁（在原家庭账号迁移脚本成功后执行一次）
-- 不删除账单、不修改家庭成员、不重置登录状态。
-- 修复 Supabase upsert(family_id) 与部分唯一索引不兼容的问题。
drop index if exists public.family_settings_family_id_uidx;
create unique index if not exists family_settings_family_id_uidx
  on public.family_settings(family_id);

-- 确保家庭设置表的必要列存在（兼容已初始化的项目）
alter table public.family_settings
  add column if not exists family_id uuid references public.family_accounts(id);

-- 再次确保唯一索引建立在 family_id 全列上；PostgreSQL 允许多个 NULL。
drop index if exists public.family_settings_family_id_uidx;
create unique index family_settings_family_id_uidx
  on public.family_settings(family_id);

-- 明确维持家庭成员范围内的读取/写入权限；不开放匿名访问。
grant select, insert, update on public.family_settings to authenticated;
grant select, insert, update, delete on public.family_transactions to authenticated;

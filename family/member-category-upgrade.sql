-- 简账家庭版：成员与分类自定义升级（安全增量，不删除账单）
alter table public.family_settings
  add column if not exists members jsonb not null default '["本人","配偶","孩子","家庭共同支出"]'::jsonb,
  add column if not exists categories jsonb not null default '["餐饮","日用","交通","住房","水电燃气","购物","医疗","教育","娱乐","工资","奖金","其他"]'::jsonb;

do $$
declare r record;
begin
  for r in
    select conname
    from pg_constraint
    where conrelid = 'public.family_transactions'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%member%'
  loop
    execute format('alter table public.family_transactions drop constraint %I', r.conname);
  end loop;
end $$;

alter table public.family_transactions
  add constraint family_transactions_member_not_blank
  check (length(trim(member)) > 0);

grant select, insert, update on public.family_settings to authenticated;
grant select, insert, update, delete on public.family_transactions to authenticated;

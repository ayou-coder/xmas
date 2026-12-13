-- 圣诞许愿树 Supabase 数据库配置
-- 在 Supabase 项目的 SQL Editor 中一次性运行。

create table if not exists public.wishes (
  id bigint generated always as identity primary key,
  name text not null default '匿名好友',
  emoji text not null default '🎁',
  message text not null,
  created_at timestamptz not null default now()
);

-- 允许未登录访客读、写；真正解锁由服务端判断时间。
grant select, insert on public.wishes to anon;
grant select, insert on public.wishes to authenticated;

alter table public.wishes enable row level security;

drop policy if exists "Anyone can read wishes" on public.wishes;
create policy "Anyone can read wishes"
on public.wishes for select
to anon, authenticated
using (now() >= timestamptz '2026-12-24 20:00:00+08');

drop policy if exists "Anyone can add wishes" on public.wishes;
create policy "Anyone can add wishes"
on public.wishes for insert
to anon, authenticated
with check (
  char_length(name) <= 16
  and char_length(message) between 1 and 300
  and emoji in ('🎁','🔔','🍬','⭐','💝','🕯️','🧸','🍎','❄️','🎀','🦌','🍪')
);


-- 让未解锁时也能看到“已收到几条留言”（只返回数量，不泄露内容）
create or replace function public.wish_count()
returns int
language sql
security definer
set search_path = public
as $$
  select count(*)::int from public.wishes;
$$;

grant execute on function public.wish_count() to anon, authenticated;

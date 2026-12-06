-- 车间报工系统-益昆公司 · Supabase 数据表结构
-- 使用方法：Supabase 控制台 → SQL Editor → 粘贴整段执行

-- 1. 产品工序工价基础表
create table if not exists price_base (
  id text primary key,
  name text not null,
  proc text not null,
  price numeric(10,2) not null default 0
);

-- 2. 车间工人基础表
create table if not exists worker_base (
  id text primary key,
  dept text not null,
  proc text default '',
  name text not null,
  status text not null default '在职'
);

-- 已有 worker_base 表时，补充工序字段（可重复执行）
alter table worker_base add column if not exists proc text default '';

-- 3. 报工单
create table if not exists report (
  id text primary key,
  date date not null,
  dept text,
  worker text,
  name text,
  proc text,
  plates integer default 0,
  per integer default 0,
  rest integer default 0,
  total integer default 0,
  price numeric(10,2) default 0,
  amount numeric(12,2) default 0
);

-- 常用查询索引
create index if not exists idx_report_dept_date on report (dept, date);
create index if not exists idx_report_worker on report (worker);

-- 开启行级安全（RLS）
alter table price_base enable row level security;
alter table worker_base enable row level security;
alter table report enable row level security;

-- 内部试用策略：允许 anon key 读写全部数据
-- 注意：正式环境请改为登录后按用户/角色授权，不要长期使用此策略
drop policy if exists "all_price" on price_base;
drop policy if exists "all_worker" on worker_base;
drop policy if exists "all_report" on report;

create policy "all_price"  on price_base  for all using (true) with check (true);
create policy "all_worker" on worker_base for all using (true) with check (true);
create policy "all_report" on report      for all using (true) with check (true);

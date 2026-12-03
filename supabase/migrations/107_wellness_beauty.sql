-- 107_wellness_beauty.sql — 뷰티 · 스파 (마사지 · 에스테틱 · 피부 관리)
-- 104_wellness_products.sql 다음에 실행합니다. (여러 번 실행해도 안전) 데이터는 seed_wellness_beauty.sql.
-- 뷰티도 웰니스입니다. 학습용 샘플: 가게 이름 · 가격 · 전화번호는 지어낸 값이며 의료 시술이 아닙니다.

create table if not exists public.wellness_beauty (
  id              bigint generated always as identity primary key,
  source          text not null default 'sample',
  source_id       text not null,                        -- 예: JB001
  kind            text not null,                        -- massage · esthetic · skincare
  kind_label      text not null,                        -- 마사지 · 에스테틱 · 피부 관리
  category        text not null,                        -- forest · sea · oreum · tea (가까운 웰니스 분위기)
  category_label  text not null,
  title           text not null,
  menu            text not null default '',             -- 대표 관리
  duration        text not null default '',             -- 예: 60분
  address         text not null default '',
  lat             double precision,
  lng             double precision,
  image_url       text,
  image_credit    text,
  overview        text not null default '',
  price           integer not null default 0,           -- 대표 관리 1인(원)
  rating          numeric(2,1),
  party           text[] not null default '{solo,group}',
  group_note      text not null default '',
  tags            text[] not null default '{}',
  tel             text not null default '',
  updated_at      timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists wellness_beauty_kind_idx  on public.wellness_beauty (kind);
create index if not exists wellness_beauty_party_idx on public.wellness_beauty using gin (party);

alter table public.wellness_beauty enable row level security;
revoke all on public.wellness_beauty from anon, authenticated;
grant  all on public.wellness_beauty to service_role;

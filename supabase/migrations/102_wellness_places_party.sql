-- 102_wellness_places_party.sql — 혼자/단체 표시 + 웰니스 카페 · 식당
-- 101_wellness_stays.sql 다음에 실행합니다. (여러 번 실행해도 안전)

-- 1) 혼자(solo) · 단체(group) 가운데 누구에게 맞는지 -------------------------
alter table public.wellness_programs add column if not exists party text[] not null default '{solo,group}';
alter table public.wellness_stays    add column if not exists party text[] not null default '{solo,group}';
create index if not exists wellness_programs_party_idx on public.wellness_programs using gin (party);
create index if not exists wellness_stays_party_idx    on public.wellness_stays    using gin (party);

-- 2) 웰니스 카페 · 식당 ------------------------------------------------------
create table if not exists public.wellness_places (
  id              bigint generated always as identity primary key,
  source          text not null default 'sample',
  source_id       text not null,                        -- 예: JP001
  kind            text not null,                        -- cafe · restaurant
  kind_label      text not null,                        -- 카페 · 식당
  category        text not null,                        -- forest · sea · oreum · tea (가까운 웰니스 분위기)
  category_label  text not null,
  title           text not null,
  menu            text not null default '',             -- 대표 메뉴
  address         text not null default '',
  lat             double precision,
  lng             double precision,
  image_url       text,
  image_credit    text,
  overview        text not null default '',
  avg_price       integer not null default 0,           -- 1인 평균(원)
  rating          numeric(2,1),
  party           text[] not null default '{solo,group}',
  group_note      text not null default '',             -- 예: 단체석 40석 · 예약 가능
  tags            text[] not null default '{}',
  tel             text not null default '',
  updated_at      timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists wellness_places_kind_idx  on public.wellness_places (kind);
create index if not exists wellness_places_party_idx on public.wellness_places using gin (party);

alter table public.wellness_places enable row level security;
revoke all on public.wellness_places from anon, authenticated;
grant  all on public.wellness_places to service_role;

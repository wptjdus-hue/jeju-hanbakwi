-- 101_wellness_stays.sql — 웰니스 프로그램을 운영하는 숙소
-- 100_wellness.sql 다음에 실행합니다. (여러 번 실행해도 안전)

create table if not exists public.wellness_stays (
  id               bigint generated always as identity primary key,
  source           text not null default 'sample',
  source_id        text not null,                       -- 예: JS001
  category         text not null,                       -- 대표 분류: forest · sea · oreum · tea
  category_label   text not null,
  stay_type        text not null default '',            -- 리조트 · 호텔 · 펜션 · 게스트하우스 · 리트릿 · 민박 ...
  title            text not null,
  address          text not null default '',
  lat              double precision,
  lng              double precision,
  image_url        text,
  image_credit     text,
  overview         text not null default '',
  price_per_night  integer not null default 0,          -- 1박 기준(원)
  rating           numeric(2,1),
  amenities        text[] not null default '{}',
  program_ids      text[] not null default '{}',         -- 함께 운영하는 웰니스 프로그램 (wellness_programs.source_id)
  tel              text not null default '',
  updated_at       timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists wellness_stays_category_idx on public.wellness_stays (category);

-- 보안: 다른 테이블과 같게. 우리 서버(service_role)만 읽고 씁니다.
alter table public.wellness_stays enable row level security;
revoke all on public.wellness_stays from anon, authenticated;
grant  all on public.wellness_stays to service_role;

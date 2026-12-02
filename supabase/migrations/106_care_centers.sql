-- 106_care_centers.sql — 마음 돌봄: 제주의 공공 상담센터
-- Supabase 대시보드 > SQL Editor 에서 실행합니다. (여러 번 실행해도 안전) 데이터는 seed_care_centers.sql.
--
-- 공식 자료(보건복지부 센터 현황 · 제주복지넷)에서 확인한 공공기관만 넣습니다. 민간 상담소는 넣지 않습니다.
-- 주소 · 좌표 · 누리집을 확인하지 못한 곳은 비워 둡니다(null) — 지어내지 않습니다.

create table if not exists public.care_centers (
  id          bigint generated always as identity primary key,
  source      text not null default 'official',
  source_id   text not null,                 -- 예: C001
  kind        text not null,                 -- mental 정신건강복지센터 · addiction 중독관리통합지원센터 · youth 청소년상담복지센터
  title       text not null,
  address     text,
  lat         double precision,
  lng         double precision,
  tel         text not null,
  homepage    text,
  note        text,
  updated_at  timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists care_centers_kind_idx on public.care_centers (kind);

alter table public.care_centers enable row level security;
revoke all on public.care_centers from anon, authenticated;
grant  all on public.care_centers to service_role;

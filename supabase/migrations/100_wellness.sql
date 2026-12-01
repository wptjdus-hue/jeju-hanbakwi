-- 100_wellness.sql — 내 주제(제주 웰니스 관광) 테이블
-- 001 · 002 다음에 실행합니다. (여러 번 실행해도 안전)
-- 번호를 100 으로 둔 까닭: 다음 단계(step-3 이후)에서 오는 003 · 004 와 겹치지 않게.

create table if not exists public.wellness_programs (
  id              bigint generated always as identity primary key,
  source          text not null default 'sample',      -- 어디서 온 데이터인가 (sample / wellness_api)
  source_id       text not null,                        -- 원본의 고유 번호 (예: JW001, 공공데이터 contentid)
  category        text not null,                        -- forest · sea · oreum · tea
  category_label  text not null,                        -- 숲 · 바다 · 오름 · 차·온천·스파
  title           text not null,
  program         text not null default '',             -- 프로그램 이름
  address         text not null default '',
  lat             double precision,
  lng             double precision,
  image_url       text,
  image_credit    text,                                  -- 사진 출처 · 라이선스
  overview        text not null default '',
  duration        text not null default '',             -- 예: 1.5시간, 1박
  level           text not null default '',             -- 쉬움 · 보통
  price           integer not null default 0,           -- 원
  rating          numeric(2,1),                          -- 0.0 ~ 5.0
  seasons         text[] not null default '{}',          -- 봄 · 여름 · 가을 · 겨울 · 사계절
  tel             text not null default '',
  updated_at      timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists wellness_category_idx on public.wellness_programs (category);
create index if not exists wellness_seasons_idx on public.wellness_programs using gin (seasons);

-- 보안: spots 와 같게. 우리 서버(service_role)만 읽고 씁니다.
alter table public.wellness_programs enable row level security;
revoke all on public.wellness_programs from anon, authenticated;
grant  all on public.wellness_programs to service_role;

-- 104_wellness_products.sql — 집에서 이어 가는 웰니스 제품
-- 103_wellness_needs.sql 다음에 실행합니다. (여러 번 실행해도 안전)
-- 학습용 샘플: 제품 이름은 지어낸 일반 이름이며 실제 상품 · 브랜드가 아닙니다. 의약품이 아니며 효과를 보장하지 않습니다.

create table if not exists public.wellness_products (
  id            bigint generated always as identity primary key,
  source        text not null default 'sample',
  source_id     text not null,                        -- 예: JH001
  kind          text not null,                        -- tea · aroma · bath · sleep · move · care · mind · together
  title         text not null,
  overview      text not null default '',
  how_to        text not null default '',             -- 쓰는 방법 한 줄
  benefits      text[] not null default '{}',         -- 마음 안정 · 수면 · 몸 이완 · 활력 · 기분 전환 · 관계·소속감
  intensity     text not null default 'static',       -- static 정적 · light 가벼운 동적
  social        text not null default 'solo',         -- solo 혼자 · together 함께 · both 둘 다
  price         integer not null default 0,
  rating        numeric(2,1),
  image_url     text,
  image_credit  text,
  updated_at    timestamptz not null default now(),
  unique (source, source_id)
);

create index if not exists wellness_products_kind_idx on public.wellness_products (kind);
create index if not exists wellness_products_benefits_idx on public.wellness_products using gin (benefits);

alter table public.wellness_products enable row level security;
revoke all on public.wellness_products from anon, authenticated;
grant  all on public.wellness_products to service_role;

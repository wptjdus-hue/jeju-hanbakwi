-- 112_user_saves.sql — 로그인한 사람의 찜(하트) · 장바구니를 계정에 저장 (여러 번 실행해도 안전)
-- 모양은 화면의 브라우저 저장과 같습니다: 찜 = "종류:id" 글자, 장바구니 = 제품 source_id → 수량.
-- 찜은 숙소 · 식당 · 프로그램 · 뷰티 · 관광지(카카오 장소 id 포함)처럼 여러 표를 가리켜서 외래 키 대신 글자 모양만 검사합니다.

create table if not exists public.user_favorites (
  id          bigint generated always as identity primary key,  -- 찜한 순서 (작을수록 먼저)
  user_id     uuid not null references auth.users (id) on delete cascade,
  item_key    text not null check (item_key ~ '^(program|stay|place|beauty|spot):.{1,64}$'),
  created_at  timestamptz not null default now(),
  unique (user_id, item_key)                                      -- 같은 것을 두 번 찜할 수 없음
);

create table if not exists public.user_cart (
  user_id     uuid not null references auth.users (id) on delete cascade,
  product_id  text not null check (char_length(product_id) between 1 and 64),
  qty         integer not null check (qty between 1 and 99),
  updated_at  timestamptz not null default now(),
  primary key (user_id, product_id)
);

-- 보안: RLS 를 켜고 정책을 만들지 않습니다.
-- => 웹 · 앱의 공개 키(anon)나 로그인 토큰(authenticated)으로는 이 표를 직접 읽거나 쓸 수 없습니다.
-- => 비밀 키를 가진 우리 서버만 접근하고, 서버는 모든 질의에 user_id 조건을 붙입니다.
alter table public.user_favorites enable row level security;
alter table public.user_cart      enable row level security;

revoke all on public.user_favorites, public.user_cart from anon, authenticated;
grant  all on public.user_favorites, public.user_cart to service_role;

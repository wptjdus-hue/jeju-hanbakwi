-- 108_chat_usage.sql — 챗봇 무료 사용 횟수 세기
-- 서버 키로 답한 것만 한 줄씩 적어, 기기(client_id) · IP 마다 무료 3번을 넘지 않게 합니다. (여러 번 실행해도 안전)
-- IP 는 그대로 두지 않고 해시(sha256)만 저장합니다. 질문 내용은 저장하지 않습니다.

create table if not exists public.chat_usage (
  id          bigint generated always as identity primary key,
  client_id   text not null,          -- 브라우저 · 앱이 처음 만든 무작위 id
  ip_hash     text not null,
  key_source  text not null,          -- server (무료) · user (본인 키)
  tokens      integer not null default 0,
  created_at  timestamptz not null default now()
);

create index if not exists chat_usage_client_idx on public.chat_usage (client_id);
create index if not exists chat_usage_ip_idx     on public.chat_usage (ip_hash);

alter table public.chat_usage enable row level security;
revoke all on public.chat_usage from anon, authenticated;
grant  all on public.chat_usage to service_role;

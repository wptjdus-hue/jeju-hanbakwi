-- 103_wellness_needs.sql — "나에게 필요한 쉼 찾기"에 쓰는 프로그램 성격
-- 102_wellness_places_party.sql 다음에 실행합니다. (여러 번 실행해도 안전)
--
--   intensity  몸을 얼마나 쓰는지   static 정적 · light 가벼운 동적 · active 동적
--   social     사람과 어울리는지     solo 혼자 하는 · together 함께 하는 · both 둘 다
--   benefits   무엇에 좋은지         마음 안정 · 수면 · 몸 이완 · 활력 · 기분 전환 · 관계·소속감
--
-- 마음 상태 답변은 DB 에 저장하지 않습니다. 이 칸들은 프로그램 쪽 성격만 담습니다.

alter table public.wellness_programs add column if not exists intensity text   not null default 'light';
alter table public.wellness_programs add column if not exists social    text   not null default 'both';
alter table public.wellness_programs add column if not exists benefits  text[] not null default '{}';

create index if not exists wellness_programs_intensity_idx on public.wellness_programs (intensity);

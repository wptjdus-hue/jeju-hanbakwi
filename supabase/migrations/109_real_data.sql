-- 109: 한국관광공사 실제 데이터를 담을 수 있게 칸을 고칩니다.
-- 실제 데이터에는 요금이 숫자로 없습니다 → 요금 칸이 '모름'(null)을 가질 수 있게 합니다.
--   (0 은 '무료'라는 뜻이라, 모르는 요금을 0 으로 넣으면 화면이 "무료"라고 잘못 보여 줍니다)
-- 운영 시간(hours) · 공식 누리집(homepage) 칸을 더합니다. 여러 번 실행해도 괜찮게 if not exists 로 씁니다.

alter table wellness_programs alter column price drop not null;
alter table wellness_programs alter column price drop default;
alter table wellness_programs add column if not exists hours text not null default '';
alter table wellness_programs add column if not exists homepage text;

alter table wellness_stays alter column price_per_night drop not null;
alter table wellness_stays alter column price_per_night drop default;
alter table wellness_stays add column if not exists hours text not null default '';
alter table wellness_stays add column if not exists homepage text;

alter table wellness_places alter column avg_price drop not null;
alter table wellness_places alter column avg_price drop default;
alter table wellness_places add column if not exists hours text not null default '';
alter table wellness_places add column if not exists homepage text;

alter table wellness_beauty alter column price drop not null;
alter table wellness_beauty alter column price drop default;
alter table wellness_beauty add column if not exists hours text not null default '';
alter table wellness_beauty add column if not exists homepage text;

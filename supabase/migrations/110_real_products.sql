-- 110: 실제 제주 제품(이제주몰)을 담을 수 있게 wellness_products 에 칸을 더합니다.
-- brand 판매 업체 · buy_url 공식몰 상세 주소 · checked_at 가격을 확인한 날. 여러 번 실행해도 괜찮게 if not exists 로 씁니다.

alter table wellness_products add column if not exists brand text;
alter table wellness_products add column if not exists buy_url text;
alter table wellness_products add column if not exists checked_at text;

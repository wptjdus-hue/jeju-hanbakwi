-- 111: 제품 가격을 모를 때(판매 페이지를 읽지 못한 제품) 비워 둘 수 있게 합니다. null = 가격 모름, 0 은 무료.
alter table wellness_products alter column price drop not null;

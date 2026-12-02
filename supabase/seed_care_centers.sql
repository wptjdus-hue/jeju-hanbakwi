-- seed_care_centers.sql — 마음 돌봄: 제주 공공 상담센터 (자동 생성: api/tools/make_wellness_seed.py)
-- 106_care_centers.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 공식 자료에서 확인한 실제 정보입니다. 출처 · 확인한 날은 api/data 의 json 에 있습니다.

insert into public.care_centers (source_id, kind, title, address, lat, lng, tel, homepage, note) values
  ('C001', 'mental', '제주특별자치도 광역정신건강복지센터', '제주특별자치도 제주시 아란13길 15 제주대학교병원 별관', 33.46694, 126.54539, '064-717-3000', 'http://jejumind.or.kr', '제주 전체를 맡는 센터 · 중독 상담도 함께 (제주광역중독관리통합지원센터)'),
  ('C002', 'mental', '제주시정신건강복지센터', '제주특별자치도 제주시 노형9길 9-4, 2층', 33.48305, 126.4772, '064-728-4074', null, null),
  ('C003', 'mental', '서귀포시정신건강복지센터', '제주특별자치도 서귀포시 중앙로101번길 52, 2층 (서귀포보건소)', 33.25325, 126.55521, '064-760-6553', null, null),
  ('C004', 'addiction', '제주중독관리통합지원센터', '제주특별자치도 제주시 서사로 184, 4층', 33.49676, 126.51972, '064-759-0911', 'http://jejuaddiction.org', '알코올 · 도박 · 인터넷 등 중독 상담'),
  ('C005', 'addiction', '서귀포중독관리통합지원센터', '제주특별자치도 서귀포시 중앙로101번길 52, 서귀포보건소 2층', 33.25325, 126.55521, '064-760-6552', null, '알코올 · 도박 · 인터넷 등 중독 상담'),
  ('C006', 'youth', '제주특별자치도청소년상담복지센터', null, null, null, '064-759-9951', null, '청소년과 부모 상담')
on conflict (source, source_id) do update set
  kind = excluded.kind,
  title = excluded.title,
  address = excluded.address,
  lat = excluded.lat,
  lng = excluded.lng,
  tel = excluded.tel,
  homepage = excluded.homepage,
  note = excluded.note,
  updated_at = now();

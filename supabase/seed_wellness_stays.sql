-- seed_wellness_stays.sql — 웰니스 프로그램을 운영하는 샘플 숙소 (자동 생성: api/tools/make_wellness_seed.py)
-- 102_wellness_places_party.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).

insert into public.wellness_stays (source_id, category, category_label, stay_type, title, address, lat, lng, image_url, image_credit, overview, price_per_night, rating, amenities, program_ids, party, tel) values
  ('JS001', 'forest', '숲', '숲속 스테이', '삼나무숲 웰니스 스테이', '제주특별자치도 제주시 조천읍 교래리', 33.431, 126.664, 'https://images.unsplash.com/photo-1449158743715-0a90ebb6d2d8?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '삼나무 숲 가장자리의 나무 오두막. 아침 숲 명상과 저녁 싱잉볼 휴식을 숙박객에게 함께 운영합니다.', 180000, 4.8, array['숲 산책로', '명상실', '조식(제철 채소)', '개별 테라스']::text[], array['JW001', 'JW003']::text[], array['solo']::text[], '064-000-1001'),
  ('JS002', 'sea', '바다', '리조트', '일출바다 웰니스 리조트', '제주특별자치도 서귀포시 성산읍 고성리', 33.43, 126.92, 'https://images.unsplash.com/photo-1769149255670-aa0ad6428dd6?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '바다를 내려다보는 수영장이 있는 리조트. 일출 명상과 파도 명상 프로그램을 리조트 안에서 시작합니다.', 260000, 4.7, array['오션뷰 수영장', '요가 데크', '스파', '조식']::text[], array['JW007', 'JW011']::text[], array['solo', 'group']::text[], '064-000-1002'),
  ('JS003', 'oreum', '오름', '펜션', '오름바람 힐링 펜션', '제주특별자치도 제주시 구좌읍 종달리', 33.462, 126.865, 'https://images.unsplash.com/photo-1570793005386-840846445fed?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '오름이 보이는 작은 펜션. 사장님이 새벽 오름 트레킹을 안내하고, 돌아와 따뜻한 차를 내어 줍니다.', 120000, 4.6, array['오름 트레킹 안내', '바비큐', '주차']::text[], array['JW013']::text[], array['group']::text[], '064-000-1003'),
  ('JS004', 'tea', '차·온천·스파', '티 스테이', '녹차밭 티 스테이', '제주특별자치도 서귀포시 안덕면 서광리', 33.305, 126.295, 'https://images.unsplash.com/photo-1675409145919-277c0fc2aa7d?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '큰 창으로 초록 차밭이 보이는 조용한 객실. 숙박객 전용 다도 체험이 포함되어 있습니다.', 150000, 4.9, array['다도 체험', '차밭 산책', '조식']::text[], array['JW016', 'JW017']::text[], array['solo']::text[], '064-000-1004'),
  ('JS005', 'tea', '차·온천·스파', '호텔', '사계 온천 웰니스 호텔', '제주특별자치도 서귀포시 안덕면 사계리', 33.244, 126.308, 'https://images.unsplash.com/photo-1731336479432-3eb5fdb3ab1c?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '실내 온천 수영장과 스파가 있는 호텔. 온천 후 스톤 테라피로 하루를 마무리할 수 있습니다.', 220000, 4.6, array['실내 온천', '스파', '피트니스', '레스토랑']::text[], array['JW018', 'JW020']::text[], array['solo', 'group']::text[], '064-000-1005'),
  ('JS006', 'sea', '바다', '게스트하우스', '함덕 요가 게스트하우스', '제주특별자치도 제주시 조천읍 함덕리', 33.542, 126.67, 'https://images.unsplash.com/photo-1743305565981-8e15c6ced828?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '바다가 보이는 나무 베란다가 있는 게스트하우스. 매일 해질녘 해변 요가 모임을 엽니다.', 60000, 4.7, array['바다 전망 베란다', '공용 주방', '요가 매트 대여']::text[], array['JW009', 'JW010']::text[], array['solo']::text[], '064-000-1006'),
  ('JS007', 'forest', '숲', '리트릿', '곶자왈 명상 리트릿', '제주특별자치도 서귀포시 안덕면 서광리', 33.31, 126.28, 'https://images.unsplash.com/photo-1778694276998-4cfd1f84bfe1?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '2박 3일 동안 휴대폰을 맡기고 숲 걷기 · 명상 · 건강식으로 지내는 디지털 디톡스 리트릿입니다.', 200000, 4.9, array['디지털 디톡스', '명상 수업', '건강 식단 3끼']::text[], array['JW004', 'JW001']::text[], array['solo', 'group']::text[], '064-000-1007'),
  ('JS008', 'sea', '바다', '민박', '해녀마을 돌담 민박', '제주특별자치도 제주시 구좌읍 하도리', 33.513, 126.893, 'https://images.unsplash.com/photo-1654773385632-eed60e7a8fe6?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 돌담으로 둘러싸인 옛집 민박. 마을 해녀 이야기 체험을 숙박과 함께 예약할 수 있습니다.', 90000, 4.8, array['돌담 마당', '해녀 이야기 체험', '자전거 대여']::text[], array['JW008']::text[], array['group']::text[], '064-000-1008')
on conflict (source, source_id) do update set
  category = excluded.category,
  category_label = excluded.category_label,
  stay_type = excluded.stay_type,
  title = excluded.title,
  address = excluded.address,
  lat = excluded.lat,
  lng = excluded.lng,
  image_url = excluded.image_url,
  image_credit = excluded.image_credit,
  overview = excluded.overview,
  price_per_night = excluded.price_per_night,
  rating = excluded.rating,
  amenities = excluded.amenities,
  program_ids = excluded.program_ids,
  party = excluded.party,
  tel = excluded.tel,
  updated_at = now();

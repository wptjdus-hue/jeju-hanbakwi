-- seed_wellness_places.sql — 웰니스 카페 · 식당 샘플 (자동 생성: api/tools/make_wellness_seed.py)
-- 102_wellness_places_party.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).

insert into public.wellness_places (source_id, kind, kind_label, category, category_label, title, menu, address, lat, lng, image_url, image_credit, overview, avg_price, rating, party, group_note, tags, tel) values
  ('JP001', 'cafe', '카페', 'forest', '숲', '숲속 허브티 카페', '제주 허브 블렌딩 티 · 비자 쿠키', '제주특별자치도 제주시 조천읍 교래리', 33.428, 126.656, 'https://images.unsplash.com/photo-1775744229016-0979f0c7fc7b?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '숲길 입구의 조용한 찻집. 숲 명상 뒤 몸을 데우는 무카페인 허브티를 내어 줍니다.', 8000, 4.7, array['solo']::text[], '작은 공간 · 4인 이하 권장', array['무카페인', '조용한 공간']::text[], '064-000-2001'),
  ('JP002', 'cafe', '카페', 'tea', '차·온천·스파', '녹차밭 티하우스', '말차 라테 · 녹차 아이스티 · 다식', '제주특별자치도 서귀포시 안덕면 서광리', 33.304, 126.291, 'https://images.unsplash.com/photo-1786783506828-d0f8b16e4fbd?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '차밭이 내려다보이는 넓은 티하우스. 단체 다도 체험 뒤 함께 쉬어 가기 좋습니다.', 9000, 4.6, array['solo', 'group']::text[], '단체석 40석 · 예약 가능', array['차밭 전망', '단체석']::text[], '064-000-2002'),
  ('JP003', 'cafe', '카페', 'sea', '바다', '월정 바다 비건 베이커리', '비건 당근 케이크 · 귀리 라테', '제주특별자치도 제주시 구좌읍 월정리', 33.555, 126.795, 'https://images.unsplash.com/photo-1587546728242-4325afd8a3b6?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '아침 요가 뒤 바다를 보며 쉬기 좋은 비건 베이커리. 창가 1인석이 많습니다.', 12000, 4.8, array['solo']::text[], '1인 창가석 · 단체 어려움', array['비건', '바다 전망', '1인석']::text[], '064-000-2003'),
  ('JP004', 'cafe', '카페', 'oreum', '오름', '오름 아래 콤부차 바', '수제 콤부차 · 제철 과일 요거트', '제주특별자치도 제주시 구좌읍 종달리', 33.464, 126.86, 'https://images.unsplash.com/photo-1583396216852-1e1d61137170?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '오름 트레킹 출발점 옆 작은 바. 직접 발효한 콤부차로 걷고 난 몸을 상쾌하게.', 7000, 4.5, array['solo', 'group']::text[], '야외 테이블 20석', array['발효 음료', '야외석']::text[], '064-000-2004'),
  ('JP005', 'cafe', '카페', 'sea', '바다', '감귤 착즙 주스바', '감귤 착즙 주스 · 한라봉 스무디', '제주특별자치도 서귀포시 법환동', 33.238, 126.515, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '해안 올레길 중간의 주스바. 그날 짠 제주 감귤 주스를 병에 담아 걸으며 마십니다.', 6000, 4.6, array['solo', 'group']::text[], '단체 주문 · 포장 가능', array['제철 감귤', '포장']::text[], '064-000-2005'),
  ('JP006', 'restaurant', '식당', 'sea', '바다', '함덕 제철 채소 밥상', '제철 나물 정식 · 톳 비빔밥', '제주특별자치도 제주시 조천읍 함덕리', 33.541, 126.668, 'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 텃밭 채소와 바다 해조류로 차리는 건강 밥상. 1인 정식과 단체 상차림 모두 됩니다.', 14000, 4.7, array['solo', 'group']::text[], '1인 정식 · 단체 30명 상차림', array['1인 정식', '단체 상차림', '저염']::text[], '064-000-2006'),
  ('JP007', 'restaurant', '식당', 'sea', '바다', '해녀마을 보말죽집', '보말죽 · 해초 정식', '제주특별자치도 제주시 구좌읍 하도리', 33.514, 126.89, 'https://images.unsplash.com/photo-1555078604-b2379f0e964a?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '속이 편한 보말죽과 해초 반찬. 해녀 이야기 체험 뒤 들르기 좋은 마을 식당입니다.', 13000, 4.8, array['solo', 'group']::text[], '단체 예약 시 20명까지', array['속 편한 죽', '향토 음식']::text[], '064-000-2007'),
  ('JP008', 'restaurant', '식당', 'forest', '숲', '곶자왈 자연식 상차림', '자연식 코스 · 산채 비빔밥', '제주특별자치도 서귀포시 안덕면 서광리', 33.312, 126.285, 'https://images.unsplash.com/photo-1708388066828-af75608c3b2f?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '자극적인 양념을 줄인 자연식 코스. 넓은 좌식 방이 있어 리트릿 · 단체 손님이 많이 찾습니다.', 18000, 4.6, array['group']::text[], '코스는 4인 이상 · 단체 50명', array['자연식', '단체 좌식룸']::text[], '064-000-2008'),
  ('JP009', 'restaurant', '식당', 'sea', '바다', '성산 포케 & 샐러드', '제주 광어 포케 · 퀴노아 샐러드', '제주특별자치도 서귀포시 성산읍 성산리', 33.459, 126.936, 'https://images.unsplash.com/photo-1768326119231-bf064c1b8fdf?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '일출 명상 뒤 가볍게 먹는 포케와 샐러드. 혼밥하기 좋은 바 좌석이 있습니다.', 15000, 4.5, array['solo']::text[], '바 좌석 위주 · 혼밥 환영', array['혼밥', '고단백', '가벼운 한 끼']::text[], '064-000-2009'),
  ('JP010', 'restaurant', '식당', 'forest', '숲', '남원 표고버섯 전골', '표고버섯 약선 전골 · 메밀 수제비', '제주특별자치도 서귀포시 남원읍 수망리', 33.342, 126.665, 'https://images.unsplash.com/photo-1682496178113-6275890f1fd7?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 표고와 메밀로 끓이는 따뜻한 전골. 큰 냄비로 나눠 먹어 단체 식사에 알맞습니다.', 16000, 4.7, array['group']::text[], '전골은 2인 이상 · 단체 40명', array['따뜻한 국물', '메밀', '나눠 먹기']::text[], '064-000-2010')
on conflict (source, source_id) do update set
  kind = excluded.kind,
  kind_label = excluded.kind_label,
  category = excluded.category,
  category_label = excluded.category_label,
  title = excluded.title,
  menu = excluded.menu,
  address = excluded.address,
  lat = excluded.lat,
  lng = excluded.lng,
  image_url = excluded.image_url,
  image_credit = excluded.image_credit,
  overview = excluded.overview,
  avg_price = excluded.avg_price,
  rating = excluded.rating,
  party = excluded.party,
  group_note = excluded.group_note,
  tags = excluded.tags,
  tel = excluded.tel,
  updated_at = now();

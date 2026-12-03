-- seed_wellness_beauty.sql — 뷰티 · 스파 샘플(마사지 · 에스테틱 · 피부 관리) (자동 생성: api/tools/make_wellness_seed.py)
-- 107_wellness_beauty.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).

insert into public.wellness_beauty (source_id, kind, kind_label, category, category_label, title, menu, duration, address, lat, lng, image_url, image_credit, overview, price, rating, party, group_note, tags, tel) values
  ('JB001', 'massage', '마사지', 'sea', '바다', '바당 현무암 스톤 테라피', '현무암 핫스톤 전신 마사지', '90분', '제주특별자치도 서귀포시 중문동', 33.2505, 126.4122, 'https://images.unsplash.com/photo-1600334089648-b0d9d3028eb2?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '따뜻하게 데운 현무암을 등과 어깨에 올려 굳은 몸을 천천히 풀어 줍니다. 바다를 걸은 날 저녁에 좋아요.', 120000, 4.8, array['solo', 'group']::text[], '커플룸 2실', array['핫스톤', '전신']::text[], '064-000-3001'),
  ('JB002', 'massage', '마사지', 'forest', '숲', '숲결 편백 아로마', '편백 · 삼나무 아로마 마사지', '60분', '제주특별자치도 제주시 조천읍 교래리', 33.4302, 126.6631, 'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 숲 향을 담은 편백 · 삼나무 오일로 하는 아로마 마사지. 숲길을 걸은 뒤 호흡이 깊어집니다.', 90000, 4.7, array['solo']::text[], '1인실 위주 · 조용한 공간', array['아로마', '숲 향']::text[], '064-000-3002'),
  ('JB003', 'massage', '마사지', 'oreum', '오름', '올레 발걸음 쉼터', '발 · 종아리 피로 회복 마사지', '40분', '제주특별자치도 서귀포시 서귀동', 33.2493, 126.5639, 'https://images.unsplash.com/photo-1712638932314-e2b185ca0930?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '올레길 · 오름을 오른 뒤 뭉친 발과 종아리를 풀어 주는 짧은 관리. 여럿이 나란히 받을 수 있어요.', 35000, 4.6, array['solo', 'group']::text[], '나란히 6석 · 단체 예약 가능', array['발 마사지', '짧게']::text[], '064-000-3003'),
  ('JB004', 'massage', '마사지', 'sea', '바다', '하도 해녀 바다 스파', '해수 족욕 + 등 · 어깨 마사지', '70분', '제주특별자치도 제주시 구좌읍 하도리', 33.5113, 126.8907, 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '따뜻한 바닷물 족욕으로 몸을 데운 뒤 등과 어깨를 풀어 줍니다. 해녀 마을의 느린 오후처럼.', 85000, 4.7, array['solo', 'group']::text[], '단체 10명까지', array['해수 족욕', '등 · 어깨']::text[], '064-000-3004'),
  ('JB005', 'esthetic', '에스테틱', 'tea', '차·온천·스파', '감귤 비타 에스테틱', '감귤 비타민 진정 관리', '70분', '제주특별자치도 서귀포시 남원읍 위미리', 33.2735, 126.6619, 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '햇볕과 바람에 지친 피부를 감귤 껍질 성분 팩으로 촉촉하게 진정시키는 관리.', 85000, 4.8, array['solo']::text[], '1인 관리실', array['진정', '보습']::text[], '064-000-3005'),
  ('JB006', 'esthetic', '에스테틱', 'tea', '차·온천·스파', '녹차 결 클렌징 살롱', '녹차 클렌징 · 각질 정리', '60분', '제주특별자치도 서귀포시 안덕면 서광리', 33.3059, 126.2894, 'https://images.unsplash.com/photo-1620733723572-11c53f73a416?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '차밭 옆 작은 살롱. 녹차 거품으로 부드럽게 씻어 내고 따뜻한 차 한 잔으로 마무리합니다.', 70000, 4.6, array['solo', 'group']::text[], '친구 2~3명 함께', array['클렌징', '녹차']::text[], '064-000-3006'),
  ('JB007', 'esthetic', '에스테틱', 'oreum', '오름', '송이 디톡스 스튜디오', '화산송이 팩 모공 관리', '60분', '제주특별자치도 제주시 애월읍 애월리', 33.4627, 126.3313, 'https://images.unsplash.com/photo-1600334129128-685c5582fd35?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '오름의 붉은 화산송이를 곱게 간 팩으로 모공을 정리하고, 따뜻한 돌로 얼굴 근육을 풀어 줍니다.', 75000, 4.5, array['solo']::text[], '1인 관리실', array['화산송이', '모공']::text[], '064-000-3007'),
  ('JB008', 'skincare', '피부 관리', 'sea', '바다', '용암해수 스킨랩', '용암해수 보습 관리', '80분', '제주특별자치도 제주시 구좌읍 세화리', 33.5245, 126.8573, 'https://images.unsplash.com/photo-1706795033728-9232ef548a16?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '바닷바람에 건조해진 피부를 미네랄 해수 미스트와 보습 마사지로 채워 주는 관리.', 98000, 4.7, array['solo']::text[], '1인 관리실', array['보습', '해수']::text[], '064-000-3008'),
  ('JB009', 'skincare', '피부 관리', 'forest', '숲', '동백 오일 페이셜', '동백 오일 페이셜 마사지', '50분', '제주특별자치도 제주시 노형동', 33.4846, 126.4801, 'https://images.unsplash.com/photo-1598901986949-f593ff2a31a6?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 동백 씨앗 오일로 얼굴과 목을 천천히 마사지해 긴장을 풀고 윤기를 더합니다.', 65000, 4.6, array['solo']::text[], '1인 관리실', array['페이셜', '동백']::text[], '064-000-3009'),
  ('JB010', 'skincare', '피부 관리', 'sea', '바다', '하루 커플 웰니스 스파', '커플 마사지 + 페이셜', '120분', '제주특별자치도 서귀포시 색달동', 33.2471, 126.4085, 'https://images.unsplash.com/photo-1639162906614-0603b0ae95fd?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '둘이 나란히 받는 전신 마사지와 페이셜. 바다가 보이는 휴식 공간에서 차를 마시며 마무리합니다.', 230000, 4.9, array['group']::text[], '2인 커플룸 · 4인 가족룸', array['커플', '전신 + 페이셜']::text[], '064-000-3010')
on conflict (source, source_id) do update set
  kind = excluded.kind,
  kind_label = excluded.kind_label,
  category = excluded.category,
  category_label = excluded.category_label,
  title = excluded.title,
  menu = excluded.menu,
  duration = excluded.duration,
  address = excluded.address,
  lat = excluded.lat,
  lng = excluded.lng,
  image_url = excluded.image_url,
  image_credit = excluded.image_credit,
  overview = excluded.overview,
  price = excluded.price,
  rating = excluded.rating,
  party = excluded.party,
  group_note = excluded.group_note,
  tags = excluded.tags,
  tel = excluded.tel,
  updated_at = now();

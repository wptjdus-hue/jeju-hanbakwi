-- seed_wellness.sql — 제주 웰니스 샘플 프로그램 (자동 생성: api/tools/make_wellness_seed.py)
-- 102_wellness_places_party.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).

insert into public.wellness_programs (source_id, category, category_label, title, program, address, lat, lng, image_url, image_credit, overview, duration, level, price, rating, seasons, party, tel) values
  ('JW001', 'forest', '숲', '사려니숲길 숲 명상 걷기', '안개 숲 걷기 명상', '제주특별자치도 제주시 조천읍 교래리', 33.4223, 126.6215, 'https://images.unsplash.com/photo-1673963853464-516106d51635?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '삼나무가 빽빽한 숲길을 천천히 걸으며 호흡과 발걸음에 집중하는 걷기 명상입니다.', '2시간', '쉬움', 25000, 4.8, array['봄', '여름', '가을']::text[], array['solo', 'group']::text[], '064-000-0001'),
  ('JW002', 'forest', '숲', '비자림 숲 테라피', '숲 호흡 & 스트레칭', '제주특별자치도 제주시 구좌읍 평대리', 33.49, 126.8079, 'https://images.unsplash.com/photo-1670983245322-212a4b009cb9?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '오래된 비자나무 숲 흙길을 걸으며 숲 해설과 가벼운 스트레칭을 함께 합니다.', '1.5시간', '쉬움', 20000, 4.7, array['사계절']::text[], array['solo', 'group']::text[], '064-000-0002'),
  ('JW003', 'forest', '숲', '교래 숲속 싱잉볼 휴식', '싱잉볼 사운드 배스', '제주특별자치도 제주시 조천읍 교래리', 33.43, 126.668, 'https://images.unsplash.com/photo-1662564882361-6fe6eabb8da2?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '숲 그늘 아래 매트에 누워 싱잉볼 소리에 몸을 맡기는 깊은 이완 프로그램입니다.', '1시간', '쉬움', 30000, 4.9, array['봄', '여름', '가을']::text[], array['solo']::text[], '064-000-0003'),
  ('JW004', 'forest', '숲', '곶자왈 생태 힐링 트레일', '곶자왈 숲 해설 걷기', '제주특별자치도 서귀포시 안덕면 서광리', 33.307, 126.289, 'https://images.unsplash.com/photo-1670983244756-6660257bb7b8?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '용암 위에 자란 독특한 숲, 곶자왈의 생태를 배우며 걷는 해설 프로그램입니다.', '2시간', '보통', 22000, 4.6, array['사계절']::text[], array['solo', 'group']::text[], '064-000-0004'),
  ('JW005', 'forest', '숲', '쇠소깍 계곡 물소리 명상', '물소리 듣기 명상', '제주특별자치도 서귀포시 하효동', 33.2525, 126.6236, 'https://images.unsplash.com/photo-1688598895690-2d43f8f1281e?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '맑은 계곡 물소리를 배경으로 앉아서 하는 소리 명상과 산책입니다.', '1시간', '쉬움', 18000, 4.5, array['여름', '가을']::text[], array['solo']::text[], '064-000-0005'),
  ('JW006', 'forest', '숲', '폭포 산책로 음이온 걷기', '폭포길 저녁 산책', '제주특별자치도 서귀포시 천지동', 33.2468, 126.5543, 'https://images.unsplash.com/photo-1688598895650-c03aeb683e06?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '폭포까지 이어지는 산책로를 해질녘에 천천히 걸으며 하루를 정리합니다.', '1시간', '쉬움', 15000, 4.4, array['사계절']::text[], array['solo', 'group']::text[], '064-000-0006'),
  ('JW007', 'sea', '바다', '섭지코지 파도 명상', '해안 절벽 파도 명상', '제주특별자치도 서귀포시 성산읍 고성리', 33.424, 126.93, 'https://images.unsplash.com/photo-1584345110951-7c0e3ca09b82?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '바위에 부딪히는 파도 소리에 맞춰 호흡하는 해안 명상 프로그램입니다.', '1시간', '쉬움', 20000, 4.7, array['사계절']::text[], array['solo', 'group']::text[], '064-000-0007'),
  ('JW008', 'sea', '바다', '해녀 이야기와 바다 쉼', '해녀 문화 체험', '제주특별자치도 제주시 구좌읍 하도리', 33.513, 126.889, 'https://images.unsplash.com/photo-1680002529474-30703a156474?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 해녀의 삶과 이야기를 듣고 해안 길을 함께 걷는 로컬 체험입니다.', '2시간', '쉬움', 35000, 4.9, array['봄', '여름', '가을']::text[], array['group']::text[], '064-000-0008'),
  ('JW009', 'sea', '바다', '함덕 해변 선셋 요가', '해질녘 비치 요가', '제주특별자치도 제주시 조천읍 함덕리', 33.5433, 126.6694, 'https://images.unsplash.com/photo-1760774714285-61ff516f86c5?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '노을 지는 모래사장에서 초보자도 따라 할 수 있는 요가 클래스입니다.', '1시간', '보통', 28000, 4.8, array['봄', '여름', '가을']::text[], array['solo', 'group']::text[], '064-000-0009'),
  ('JW010', 'sea', '바다', '월정리 아침 바다 요가', '선라이즈 요가', '제주특별자치도 제주시 구좌읍 월정리', 33.556, 126.796, 'https://images.unsplash.com/photo-1654000711330-caa1e07f60bb?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '에메랄드빛 바다를 바라보며 하루를 여는 아침 요가입니다.', '1시간', '보통', 28000, 4.7, array['여름']::text[], array['solo']::text[], '064-000-0010'),
  ('JW011', 'sea', '바다', '성산 일출 명상', '일출 호흡 명상', '제주특별자치도 서귀포시 성산읍 성산리', 33.458, 126.9425, 'https://images.unsplash.com/photo-1613186448181-7ba25cc0ff2a?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '바다 위로 떠오르는 해를 바라보며 하는 호흡 명상과 따뜻한 차 한 잔.', '1.5시간', '쉬움', 25000, 4.9, array['사계절']::text[], array['solo', 'group']::text[], '064-000-0011'),
  ('JW012', 'sea', '바다', '서귀포 해안 올레 걷기', '바다 올레 힐링 워크', '제주특별자치도 서귀포시 법환동', 33.237, 126.516, 'https://images.unsplash.com/photo-1680002529460-b6b5acf0aa37?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '파도가 밀려오는 해안 올레길 일부 구간을 가이드와 함께 걷습니다.', '3시간', '보통', 20000, 4.6, array['봄', '가을']::text[], array['group']::text[], '064-000-0012'),
  ('JW013', 'oreum', '오름', '용눈이오름 바람 트레킹', '오름 능선 걷기', '제주특별자치도 제주시 구좌읍 종달리', 33.458, 126.8318, 'https://images.unsplash.com/photo-1724078715426-4655c0087e8e?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '부드러운 곡선의 오름을 오르며 바람과 풍경 속에서 마음을 정리합니다.', '2시간', '보통', 20000, 4.7, array['봄', '가을']::text[], array['solo', 'group']::text[], '064-000-0013'),
  ('JW014', 'oreum', '오름', '돌담길 한라산 뷰 산책', '돌담 마을 걷기', '제주특별자치도 제주시 애월읍 납읍리', 33.43, 126.33, 'https://images.unsplash.com/photo-1681222410531-9d1b1e3012d3?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '제주 돌담이 이어진 마을길을 걸으며 멀리 한라산을 바라보는 산책입니다.', '1.5시간', '쉬움', 15000, 4.5, array['사계절']::text[], array['solo']::text[], '064-000-0014'),
  ('JW015', 'oreum', '오름', '오름 별빛 캠핑 명상', '별 보기 & 야간 명상', '제주특별자치도 서귀포시 표선면 가시리', 33.37, 126.76, 'https://images.unsplash.com/photo-1650857849342-172be0b59d54?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '오름 아래 들판에서 텐트를 치고 별을 보며 하는 야간 명상 프로그램입니다.', '1박', '보통', 89000, 4.8, array['여름', '가을']::text[], array['group']::text[], '064-000-0015'),
  ('JW016', 'tea', '차·온천·스파', '녹차밭 다도 체험', '찻잎 산책 & 다도', '제주특별자치도 서귀포시 안덕면 서광리', 33.306, 126.2894, 'https://images.unsplash.com/photo-1593335663758-4da70281a917?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '초록 차밭을 산책한 뒤 직접 차를 우리며 쉬어 가는 다도 클래스입니다.', '1.5시간', '쉬움', 32000, 4.8, array['봄', '여름']::text[], array['solo', 'group']::text[], '064-000-0016'),
  ('JW017', 'tea', '차·온천·스파', '햇차 따기 & 덖음 체험', '찻잎 따기 체험', '제주특별자치도 서귀포시 남원읍 한남리', 33.31, 126.69, 'https://images.unsplash.com/photo-1769159228485-cb31b8bde0b5?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '봄 햇차를 직접 따고 덖어 보는 계절 한정 차 체험입니다.', '2시간', '쉬움', 40000, 4.7, array['봄']::text[], array['group']::text[], '064-000-0017'),
  ('JW018', 'tea', '차·온천·스파', '탄산 온천 릴랙스', '온천 & 족욕', '제주특별자치도 서귀포시 안덕면 사계리', 33.245, 126.31, 'https://images.unsplash.com/photo-1709035132887-20ccf1a426d8?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '여행의 피로를 풀어 주는 따뜻한 온천과 족욕으로 하루를 마무리합니다.', '2시간', '쉬움', 18000, 4.6, array['가을', '겨울']::text[], array['solo', 'group']::text[], '064-000-0018'),
  ('JW019', 'tea', '차·온천·스파', '숲속 노천 스파', '프라이빗 노천탕', '제주특별자치도 서귀포시 남원읍 수망리', 33.34, 126.67, 'https://images.unsplash.com/photo-1783094724116-ff5f8362a581?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '숲으로 둘러싸인 나무 욕조에서 즐기는 프라이빗 스파입니다.', '1.5시간', '쉬움', 65000, 4.9, array['가을', '겨울']::text[], array['solo']::text[], '064-000-0019'),
  ('JW020', 'tea', '차·온천·스파', '제주 현무암 스톤 테라피', '스톤 마사지', '제주특별자치도 제주시 애월읍 애월리', 33.462, 126.326, 'https://images.unsplash.com/photo-1600334089648-b0d9d3028eb2?w=800&q=80&auto=format&fit=crop', 'Unsplash License', '따뜻하게 데운 현무암을 이용해 몸의 긴장을 풀어 주는 스톤 테라피입니다.', '1시간', '쉬움', 70000, 4.8, array['사계절']::text[], array['solo']::text[], '064-000-0020')
on conflict (source, source_id) do update set
  category = excluded.category,
  category_label = excluded.category_label,
  title = excluded.title,
  program = excluded.program,
  address = excluded.address,
  lat = excluded.lat,
  lng = excluded.lng,
  image_url = excluded.image_url,
  image_credit = excluded.image_credit,
  overview = excluded.overview,
  duration = excluded.duration,
  level = excluded.level,
  price = excluded.price,
  rating = excluded.rating,
  seasons = excluded.seasons,
  party = excluded.party,
  tel = excluded.tel,
  updated_at = now();

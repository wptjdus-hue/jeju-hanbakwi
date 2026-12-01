-- seed_wellness_products.sql — 집에서 쓰는 웰니스 제품 샘플 (자동 생성: api/tools/make_wellness_seed.py)
-- 104_wellness_products.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).

insert into public.wellness_products (source_id, kind, title, overview, how_to, benefits, intensity, social, price, rating, image_url, image_credit) values
  ('JH001', 'tea', '제주 녹차 티백 세트', '제주 차밭에서 자란 녹차를 티백으로. 오후에 한 잔 우리며 잠시 쉬어 가요.', '80℃ 물에 2분 우리기', array['마음 안정', '기분 전환']::text[], 'static', 'both', 12000, 4.6, 'https://images.unsplash.com/photo-1770447425468-c74f275ab8dc?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH002', 'tea', '잠들기 전 허브티 블렌드', '카페인 없는 허브와 감귤 껍질을 섞은 저녁용 차. 잠들기 전 따뜻하게 마셔요.', '잠들기 1시간 전, 뜨거운 물에 5분', array['수면', '마음 안정']::text[], 'static', 'solo', 14000, 4.8, 'https://images.unsplash.com/photo-1594631252845-29fc4cc8cde9?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH003', 'tea', '제주 보리 · 메밀 볶은 차', '고소한 보리와 메밀을 볶아 만든 차. 식사 뒤 속을 편하게 해 주는 데일리 차예요.', '끓는 물에 티백 1개, 3~5분', array['몸 이완']::text[], 'static', 'both', 9000, 4.5, 'https://images.unsplash.com/photo-1567922045116-2a00fae2ed03?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH004', 'aroma', '삼나무 숲 아로마 오일', '삼나무 숲길을 떠올리게 하는 나무 향 오일. 방에 한두 방울로 숲 명상 분위기를 만들어요.', '디퓨저에 2~3방울', array['마음 안정', '수면']::text[], 'static', 'solo', 18000, 4.7, 'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH005', 'aroma', '감귤 아로마 롤온', '상큼한 감귤 향을 손목에 톡. 무기력한 오후에 기분을 바꾸는 작은 습관이에요.', '손목 · 목 뒤에 가볍게', array['기분 전환', '활력']::text[], 'static', 'solo', 11000, 4.5, 'https://images.unsplash.com/photo-1605040056130-38d9faad3534?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH006', 'bath', '화산송이 족욕 · 입욕 소금', '제주 화산송이를 담은 입욕 소금. 따뜻한 물에 발을 담그고 하루의 긴장을 풀어요.', '따뜻한 물에 한 스푼, 15분 족욕', array['몸 이완', '수면']::text[], 'static', 'solo', 16000, 4.7, 'https://images.unsplash.com/photo-1550623685-2227f7bbef18?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH007', 'sleep', '수면 안대 & 필로우 미스트', '빛을 가려 주는 부드러운 안대와 베개에 뿌리는 은은한 향 미스트 세트.', '잠들기 전 베개에 2번 뿌리기', array['수면']::text[], 'static', 'solo', 22000, 4.6, 'https://images.unsplash.com/photo-1687435703153-88f6bc0cdcff?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH008', 'move', '폼롤러 · 스트레칭 밴드', '굳은 어깨와 허리를 집에서 천천히 풀어 주는 기본 도구 세트. 간단한 따라 하기 카드가 들어 있어요.', '하루 10분, 천천히 굴리기', array['몸 이완', '활력']::text[], 'light', 'solo', 29000, 4.6, 'https://images.unsplash.com/photo-1591741535585-9c4f52b3f13f?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH009', 'move', '홈 요가 매트', '거실에서 아침 요가 · 스트레칭을 시작하기 좋은 미끄럼 방지 매트.', '아침 15분 해변 요가 영상 따라 하기', array['활력', '기분 전환']::text[], 'light', 'both', 35000, 4.7, 'https://images.unsplash.com/photo-1763004871583-4183d64096b1?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH010', 'care', '동백 오일 핸드크림', '제주 동백 오일을 담은 핸드크림. 바르며 손을 천천히 마사지하는 1분 쉼.', '손바닥 · 손가락 사이를 꾹꾹 누르며', array['마음 안정', '몸 이완']::text[], 'static', 'solo', 13000, 4.5, 'https://images.unsplash.com/photo-1619451427882-6aaaded0cc61?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH011', 'mind', '마음 기록 저널', '하루 세 줄 감사 · 기분 기록. 복잡한 생각을 종이에 내려놓는 연습을 도와요.', '잠들기 전 3줄 쓰기', array['마음 안정', '기분 전환']::text[], 'static', 'solo', 15000, 4.8, 'https://images.unsplash.com/photo-1579017308347-e53e0d2fc5e9?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH012', 'mind', '제주 바다 · 숲 소리 명상 음원', '파도 · 바람 · 숲 새소리를 담은 10분 명상 음원(내려받기). 이어폰을 끼고 눈을 감아요.', '조용한 곳에서 10분 듣기', array['마음 안정', '수면']::text[], 'static', 'solo', 5000, 4.9, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH013', 'aroma', '동백 향 소이 캔들', '은은한 꽃향의 콩기름 캔들. 불을 켜 두고 휴대폰을 내려놓는 저녁 시간을 만들어요.', '저녁 30분, 휴대폰 없이 켜 두기', array['마음 안정', '수면']::text[], 'static', 'both', 19000, 4.6, 'https://images.unsplash.com/photo-1561212856-44e9bae482aa?w=800&q=80&auto=format&fit=crop', 'Unsplash License'),
  ('JH014', 'together', '함께 하는 대화 카드 게임', '가족 · 친구와 돌아가며 질문 카드를 뽑아 이야기 나누는 게임. 부담 없이 마음을 나눠요.', '2~6명, 한 판 20분', array['관계·소속감', '기분 전환']::text[], 'static', 'together', 17000, 4.7, 'https://images.unsplash.com/photo-1629760946220-5693ee4c46ac?w=800&q=80&auto=format&fit=crop', 'Unsplash License')
on conflict (source, source_id) do update set
  kind = excluded.kind,
  title = excluded.title,
  overview = excluded.overview,
  how_to = excluded.how_to,
  benefits = excluded.benefits,
  intensity = excluded.intensity,
  social = excluded.social,
  price = excluded.price,
  rating = excluded.rating,
  image_url = excluded.image_url,
  image_credit = excluded.image_credit,
  updated_at = now();

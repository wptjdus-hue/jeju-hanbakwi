# API 명세 — 제주 한 바퀴

웹(Next.js)과 앱(Flutter)이 함께 쓰는 약속입니다. 서버(FastAPI)는 이 문서대로 응답합니다.

- 로컬 주소: `http://localhost:8000` (안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`)
- 직접 눌러 보기: `http://localhost:8000/docs`
- 모든 응답은 JSON, 오류는 `{ "detail": "설명" }`
- 로그인이 필요한 주소는 `Authorization: Bearer <Supabase 액세스 토큰>` 헤더가 있어야 하고, 없거나 틀리면 `401`

## 자료 모양

### Spot (관광지)

```json
{
  "id": 1,
  "title": "성산일출봉",
  "category": "관광지",
  "area": "동부",
  "address": "제주특별자치도 서귀포시 성산읍 일출로 284-12",
  "lat": 33.4581,
  "lng": 126.9426,
  "image_url": null,
  "image_credit": null,
  "image_source_url": null,
  "overview": "긴 소개 글",
  "one_liner": "한 줄 소개",
  "theme_tags": ["오름", "바다", "사진"],
  "indoor": false
}
```

- `image_url` 은 `null` 일 수 있습니다(화면은 대체 그림을 보여 줍니다). 값이 있으면 항상 `http` 로 시작하는 완성된 주소입니다. 우리 서버에 있는 사진은 요청이 들어온 서버 주소가 앞에 붙어 옵니다(예: `http://localhost:8000/photos/S001.jpg`, 에뮬레이터에서는 `http://10.0.2.2:8000/photos/S001.jpg`).
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- `category`: 관광지 · 문화시설 · 축제 · 레포츠 · 쇼핑 · 음식점
- `area`: 제주시 · 서귀포시 · 동부 · 서부

### Itinerary (일정)

```json
[
  {
    "day": 1,
    "date": "2026-12-01",
    "weather": "비",
    "items": [
      { "time": "오전", "spot_id": 12, "title": "아쿠아플라넷 제주", "reason": "비가 와도 즐길 수 있는 실내 코스" }
    ]
  }
]
```

- `time`: 오전 · 점심 · 오후 · 저녁
- `date`, `weather` 는 `null` 일 수 있습니다.

## 주소 목록

| 방법 | 주소 | 로그인 | 설명 |
|---|---|---|---|
| GET | `/health` | - | `{ "status": "ok" }` |
| GET | `/status` | - | 무엇이 연결됐는지 (운영 확인용) |
| GET | `/meta` | - | 화면에서 쓰는 선택지 |
| GET | `/spots` | - | 관광지 목록 |
| GET | `/spots/{id}` | - | 관광지 한 곳 (없으면 404) |
| GET | `/weather` | - | 제주시·서귀포시 오늘부터 4일 날씨 |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/saves` | 필요 | 내 찜 + 장바구니 한 번에 |
| POST | `/me/saves/merge` | 필요 | 로그인 전 브라우저에 모은 찜 · 장바구니를 계정에 합치기 |
| PUT | `/me/favorites/{key}` | 필요 | 찜 추가 (`key` 예: `stay:3`) |
| DELETE | `/me/favorites/{key}` | 필요 | 찜 빼기 |
| PUT | `/me/cart/{product_id}` | 필요 | 장바구니 수량 정하기 (0 이면 빼기) |
| GET | `/wellness/meta` | - | 웰니스 주제 요약 · 선택지 · 안내 글 |
| GET | `/wellness` | - | 웰니스 체험 프로그램 목록 |
| GET | `/wellness/{id}` | - | 프로그램 하나 (숫자만, 없으면 404) |
| GET | `/wellness/stays` | - | 웰니스 숙소 목록 |
| GET | `/wellness/stays/{id}` | - | 숙소 하나 + 운영하는 프로그램 (없으면 404) |
| GET | `/wellness/places` | - | 웰니스 카페 · 식당 목록 |
| GET | `/wellness/products` | - | 집에서 이어 가는 웰니스 제품 (글자 검색 `q` · 커서 페이지네이션) |
| GET | `/admin/check` | 관리자 | 관리자 키가 맞는지 확인 |
| POST | `/admin/products` | 관리자 | 제품 만들기 |
| PUT | `/admin/products/{id}` | 관리자 | 제품 고치기 (없으면 404) |
| DELETE | `/admin/products/{id}` | 관리자 | 제품 지우기 (없으면 404) |
| POST | `/admin/ai/plan` | 관리자 | AI(Gemini)에게 시킬 일을 말하면 제품 변경안을 만들어 줌 (저장 안 함) |
| POST | `/admin/ai/apply` | 관리자 | 미리 본 AI 변경안을 한 번에 적용 |
| GET | `/wellness/beauty` | - | 뷰티 · 스파 (온천 · 스파 · 스파 숙소) |
| GET | `/wellness/beauty/live` | - | 지도에서 찾은 제주 에스테틱 · 피부관리 (카카오맵 실시간 검색, 저장 안 함) |
| POST | `/wellness/needs` | - | 나에게 필요한 쉼 찾기 (저장 안 함) |
| POST | `/wellness/course` | - | 컨디션 · 선호도로 하루 웰니스 코스 |
| GET | `/care` | - | 마음 돌봄: 긴급 상담 전화 · 제주 공공 상담센터 |
| POST | `/chat` | - (기기 id 머리글) | 귤멍 쉼 도우미 챗봇 (Gemini) |
| GET | `/chat/usage` | - (기기 id 머리글) | 챗봇 무료 사용 횟수 |

웰니스 주소의 자세한 모양은 맨 아래 [웰니스 (내 주제)](#웰니스-내-주제) 에 있습니다.

### GET /status

배포한 뒤 문제가 생기면 가장 먼저 여는 주소입니다. 키 값은 나오지 않고 "있다/없다"만 나옵니다.

```json
{ "database": "ok", "spots": 68, "ai": "ai", "login": "on", "photos": 55 }
```

- `database`: `ok` 또는 `error`(DB 주소·키가 틀렸거나 테이블이 없음). `error` 면 `spots` 는 `null`.
- `spots`: 관광지 수. `0` 이면 데이터를 아직 넣지 않은 것.
- `ai`: `ai`(AI 키가 있어 AI 로 일정을 짬) 또는 `rule`(키가 없어 규칙으로만 짬).
- `login`: `on` 또는 `off`(Supabase 설정이 비어 있음).
- `photos`: 서버에 들어 있는 사진 수.

### GET /meta

```json
{
  "themes": ["바다", "오름", "숲", "폭포", "박물관", "체험", "카페", "시장", "역사", "아이와", "사진", "드라이브"],
  "areas": ["제주시", "서귀포시", "동부", "서부"],
  "categories": ["관광지", "문화시설", "축제", "레포츠", "쇼핑", "음식점"]
}
```

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `폭포` | 이름·한 줄 소개에서 찾기 |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `page` | `1` | 쪽 번호(1부터) |
| `size` | `20` | 한 쪽 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot, ... ], "total": 42, "page": 1, "size": 20 }
```

### GET /weather

```json
{
  "rainy_today": true,
  "message": "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요.",
  "areas": [
    {
      "area": "제주시",
      "days": [
        { "date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.1, "temp_max": 12.4, "rain_prob": 80 }
      ]
    },
    { "area": "서귀포시", "days": [ ... ] }
  ]
}
```

- `icon`: `sun` · `cloud` · `rain` · `snow` · `fog`
- `days` 는 오늘부터 4일. 날씨 서비스가 응답하지 않으면 `503`.

### POST /agent/plan

요청:

```json
{ "message": "부모님과 2박 3일, 많이 걷지 않는 코스", "days": 2, "companions": "부모님", "start_date": "2026-12-01" }
```

- `message` 필수(1~500자). `days` 1~3(기본 2). `companions`, `start_date` 는 선택.

응답:

```json
{
  "mode": "ai",
  "answer": "짧은 설명 글",
  "itinerary": [ ... Itinerary ... ],
  "sources": [ Spot, ... ]
}
```

- `mode`: `ai`(AI 가 짠 일정) 또는 `rule`(AI 를 쓸 수 없을 때 규칙으로 짠 일정). 화면은 `rule` 일 때 "간단 추천" 표시를 붙입니다.
- `sources` 는 일정에 나온 관광지입니다. 일정의 `spot_id` 는 항상 `sources` 안에 있습니다.
- 하루 안의 항목은 오전 → 점심 → 오후 → 저녁 순으로 옵니다.
- 글에서 말한 관광지는 먼저 넣습니다(규칙 방식은 하루 3곳까지). 다 넣지 못하면 `answer` 에 넣지 못한 곳을 적어 줍니다.

### GET /me

```json
{ "id": "사용자 UUID", "email": "user@example.com" }
```

- 서버에 DB(Supabase)가 연결돼 있지 않으면(샘플 모드) 로그인 주소는 모두 `503` 입니다. 화면은 이때 브라우저 저장으로 계속 동작합니다.

### 찜 · 장바구니 (계정에 저장)

로그인 전에는 화면이 브라우저(localStorage)에 저장하고, 로그인하면 이 주소들로 계정에 저장합니다. 모양은 브라우저 저장과 같습니다.

- 찜 `key`: `"종류:id"` — 종류는 `program` · `stay` · `place` · `beauty` · `spot`, id 는 1~64자 (예: `stay:3`, `place:KT2862094`)
- 장바구니: `{ "제품 source_id": 수량 }` — 수량 1~99
- 한 사람당 찜 300개 · 장바구니 100줄까지. 넘으면 `400`

```json
// GET /me/saves → 200
{ "favorites": ["stay:3", "program:12"], "cart": { "JP-001": 2 } }
```

- `favorites` 는 먼저 찜한 것이 앞입니다.
- `POST /me/saves/merge` 요청 `{ "favorites": [...], "cart": { ... } }` → `200` 합친 뒤의 `{ favorites, cart }`. 찜은 합집합(계정에 있던 것이 앞), 같은 제품의 수량은 큰 쪽을 남깁니다. 같은 요청을 두 번 보내도 결과가 같습니다.
- `PUT /me/favorites/stay:3` → `204` (이미 찜했어도 204). 모양이 틀리면 `422`
- `DELETE /me/favorites/stay:3` → `204` (없어도 204)
- `PUT /me/cart/JP-001` 요청 `{ "qty": 3 }` → `200` `{ "product_id": "JP-001", "qty": 3 }`. `qty` 0 이면 장바구니에서 뺍니다.

## 웰니스 (내 주제)

주제 **"제주 웰니스 체험 프로그램, 치유 관광"** 의 주소입니다. 모두 로그인 없이 쓸 수 있습니다.

- 데이터는 학습용 **예시(더미) 데이터**에서 **한국관광공사 실제 데이터**(웰니스관광정보 · 국문 관광정보, `api/tools/fetch_real_wellness.py`)로 바꾸는 중입니다. 실제 데이터에는 요금 · 평점이 숫자로 없어 `null` 이 옵니다. 뷰티는 실제 온천 · 스파 · 스파 숙소로 바꿉니다. 제품은 공공 데이터가 없어 예시 데이터로 남습니다 (`api/data/*.json` → `supabase/seed_*.sql`, 칸 추가는 `109_real_data.sql`).
- 문장은 한국어로 오고, 화면이 다른 언어로 바꿀 수 있도록 **코드**가 함께 옵니다(`understood_codes`, `reason_code` + `reason_params`, `tip_codes`, `when_code`). 화면은 코드가 사전에 있으면 그 언어 문장을, 없으면 한국어 문장을 보여 줍니다.
- 응답의 `notice`(학습용 · 의학적 진단 아님 안내)는 화면에 꼭 보여 줍니다.

### 공통 값

| 이름 | 값 |
|---|---|
| 분류 `category` | `forest` 숲 · `sea` 바다 · `oreum` 오름 · `tea` 차·온천·스파 |
| 계절 `season` | `봄` · `여름` · `가을` · `겨울` |
| 함께 가는 사람 `party` | `solo` 혼자 · `group` 단체 |
| 움직임 `intensity` | `static` 정적 · `light` 가벼운 동적 · `active` 동적 |
| 혼자/함께 `social` | `solo` 혼자 하는 · `together` 함께 하는 · `both` 둘 다 |
| 카페/식당 `kind` | `cafe` · `restaurant` |
| 제품 `kind` | `tea` · `aroma` · `bath` · `sleep` · `move` · `care` · `mind` · `together` |
| 효과 `benefit` | `마음 안정` · `수면` · `몸 이완` · `활력` · `기분 전환` · `관계·소속감` |

### WellnessProgram (웰니스 체험 프로그램)

```json
{
  "id": 1,
  "source_id": "JW001",
  "category": "forest",
  "category_label": "숲",
  "title": "사려니숲길 숲 명상 걷기",
  "program": "안개 숲 걷기 명상",
  "address": "제주특별자치도 제주시 조천읍 교래리",
  "lat": 33.4223,
  "lng": 126.6215,
  "image_url": "https://images.unsplash.com/photo-...",
  "image_credit": "Unsplash License",
  "overview": "삼나무가 빽빽한 숲길을 천천히 걸으며 ...",
  "duration": "2시간",
  "level": "쉬움",
  "price": 25000,
  "rating": 4.8,
  "seasons": ["봄", "여름", "가을"],
  "party": ["solo", "group"],
  "intensity": "light",
  "social": "both",
  "benefits": ["마음 안정", "기분 전환"],
  "tel": "064-000-0001"
}
```

- `source_id` 는 데이터 파일의 번호입니다. 화면은 이 값으로 번역(`content.*.ts`)을 찾습니다. 실제 데이터(한국관광공사)는 `KT` + 콘텐츠 번호(예: `KT2660763`)입니다.
- `duration` 은 `"2시간"`, `"1.5시간"`, `"1박"` 같은 글자입니다. 모르면 `""`.
- `price` 는 **모르면 `null`** 입니다(실제 데이터에는 요금이 숫자로 없습니다). 화면은 `null` 이면 "요금은 현장 · 홈페이지 확인"처럼 보여 주고, `0` 일 때만 "무료"라고 합니다. `rating` 도 모르면 `null`.
- `hours`: 운영 시간 · 쉬는 날 글자(없으면 `""`). `homepage`: 공식 누리집 주소(없으면 `null`). 숙소 · 카페/식당 · 뷰티도 같은 두 칸을 가집니다.
- 실제 데이터의 `image_credit` 은 `"한국관광공사"` 로 시작합니다. 사진과 설명의 출처이므로 상세 화면에 꼭 보여 줍니다.

### WellnessStay (숙소) · WellnessPlace (카페 · 식당) · WellnessProduct (제품)

프로그램과 같은 칸(`id`, `source_id`, `category`, `category_label`, `title`, `address`, `lat`, `lng`, `image_url`, `image_credit`, `overview`, `rating`, `tel`)에 아래가 더해집니다.

- 숙소: `stay_type`(예: "숲속 스테이"), `price_per_night`(모르면 `null`), `amenities`(편의시설 글자 목록), `program_ids`(운영하는 프로그램의 `source_id`), `party`, `hours`, `homepage`
- 카페 · 식당: `kind`, `kind_label`, `menu`, `avg_price`(모르면 `null`), `party`, `group_note`(단체 안내, 없으면 `null`), `tags`, `hours`, `homepage`
- 제품: 주소 · 좌표 · 분류 · 전화 없이 `id`, `source_id`, `kind`, `title`, `overview`, `how_to`(쓰는 법), `benefits`, `intensity`, `social`, `price`, `rating`, `image_url`, `image_credit`
  - 실제 제품(이제주몰, `WELLNESS_DATA=real`)은 `brand`(판매 업체), `buy_url`(공식몰 상세 주소 — 결제는 그곳에서), `checked_at`(이름 · 가격을 확인한 날)이 더 있습니다. 샘플 제품에서는 `null`. 화면은 귤멍이 직접 확인한 판매처(`mall.ejeju.net` · `www.29cm.co.kr` · `www.foodspring.co.kr` · `www.sonongroad.com` · `kokohaa.kr` · `www.leescent.com` · `mehls.co.kr` · `sehwamill.kr` · `jeju-flower.kr` · `www.betterthansurf.com` · `smartstore.naver.com` · `happybean.naver.com` · `saengdr.com`) (제품 `price` 는 판매 페이지를 읽지 못하면 null)의 https 주소만 링크로 씁니다.

### LivePlace · LivePlaceList (지도에서 찾은 에스테틱 · 피부관리)

`GET /wellness/beauty/live` — 카카오맵(로컬 API)에서 **요청할 때마다 실시간으로** 찾아 옵니다. 카카오 약관상 검색 결과를 DB · 파일에 저장하지 않고, 서버도 캐시하지 않습니다.

```json
{ "kind": "esthetic", "page": 1, "has_more": true, "available": true,
  "items": [ { "place_id": "124268738", "name": "○○에스테틱", "category": "피부관리",
               "address": "제주특별자치도 제주시 …", "phone": "064-000-0000",
               "lat": 33.49, "lng": 126.53, "url": "http://place.map.kakao.com/124268738" } ] }
```

- 주소가 제주가 아니거나 이름 · 분류가 종류와 맞지 않는 곳, 좌표가 없는 곳은 뺍니다. `phone` · `url` 은 없으면 `null`.
- 마사지 · 체형관리는 카카오 분류가 넓어 성격이 불분명한 업소가 섞여 일부러 뺐습니다.
- 사진 · 요금 · 영업 시간은 주지 않습니다(카카오맵 `url` 에서 확인).
- 키가 없거나 카카오가 막히면 오류 대신 `available: false` 와 빈 `items` 를 돌려줍니다.

### WellnessBeauty (뷰티 · 스파)

뷰티도 웰니스입니다: 몸을 풀어 주는 온천 · 스파와 스파가 있는 숙소. 실제 데이터는 한국관광공사 TourAPI 에서 가져옵니다(`api/data/real/wellness_beauty.json`). 한국관광공사 데이터에 마사지 · 에스테틱 가게는 없어 넣지 않았습니다. 테스트용 예시 데이터는 `api/data/wellness_beauty.json`. 의료 시술이 아닙니다.

```json
{
  "id": 1, "source_id": "KT128555",
  "kind": "spa", "kind_label": "온천·스파",
  "category": "tea", "category_label": "차·온천·스파",
  "title": "제주 산방산탄산온천",
  "menu": "온천 · 사우나 · 스파", "duration": "",
  "address": "제주특별자치도 서귀포시 안덕면 ...", "lat": 33.2369, "lng": 126.3393,
  "image_url": "https://tong.visitkorea.or.kr/...", "image_credit": "한국관광공사 (Type3)",
  "overview": "...", "price": null, "rating": null,
  "party": ["solo", "group"], "group_note": "",
  "tags": ["탄산온천", "노천탕"], "tel": "064-792-8300",
  "hours": "...", "homepage": "http://tansanhot.com"
}
```

- `kind`: `spa` 온천 · 스파 · `stay` 스파 숙소. (온천 · 스파는 웰니스 프로그램의 `tea` 분류에도 나옵니다) `price` 는 대표 관리 1인 가격(원, 모르면 `null`), `duration` 은 `"60분"` 같은 글자. `hours`, `homepage` 도 있습니다.

### GET /wellness/meta

```json
{
  "topic": { "title": "제주 웰니스 체험 프로그램, 치유 관광", "question": "...", "target": "...", "scope": "...", "story": "...", "official": "https://www.data.go.kr/..." },
  "categories": [ { "id": "forest", "label": "숲" }, ... ],
  "seasons": ["봄", "여름", "가을", "겨울"],
  "parties": [ { "id": "solo", "label": "혼자" }, { "id": "group", "label": "단체" } ],
  "place_kinds": [ { "id": "cafe", "label": "카페" }, { "id": "restaurant", "label": "식당" } ],
  "intensities": [ { "id": "static", "label": "정적" }, ... ],
  "socials": [ { "id": "solo", "label": "혼자 하는" }, ... ],
  "notice": "학습용 결과물입니다(공식 안내 아님). ..."
}
```

### 목록 네 곳

| 주소 | 쿼리(모두 선택) |
|---|---|
| `GET /wellness` | `category`, `season`('사계절' 프로그램도 함께 나옴), `party`, `intensity`, `page`, `size` |
| `GET /wellness/stays` | `category`, `party`, `page`, `size` |
| `GET /wellness/places` | `kind`, `party`, `page`, `size` |
| `GET /wellness/beauty` | `kind`(`spa` 온천 · 스파 · `stay` 스파 숙소), `party`, `page`, `size` |
| `GET /wellness/beauty/live` | `kind`(`esthetic` 에스테틱 · 피부관리, 기본값이자 유일한 값), `page`(1~3, 15개씩) |

- `page` 는 1부터, `size` 는 1~50(기본 20). 응답은 관광지 목록과 같은 모양입니다: `{ "items": [ ... ], "total": 20, "page": 1, "size": 20 }`
- 정해진 값이 아닌 쿼리(예: `category=mountain`)는 `422`.

### GET /wellness/products — 제품 목록 · 검색 (커서 페이지네이션)

| 쿼리(모두 선택) | 뜻 |
|---|---|
| `kind` | `tea` · `aroma` · `bath` · `sleep` · `move` · `care` · `mind` · `together` |
| `benefit` | `마음 안정` · `수면` · `몸 이완` · `활력` · `기분 전환` · `관계·소속감` |
| `q` | 글자 검색 1~50자. 이름(`title`) · 소개(`overview`) · 업체(`brand`)에 들어 있으면 나옴 (대소문자 무시) |
| `cursor` | 앞 응답의 `next_cursor`. 처음에는 비움 |
| `limit` | 1~50 (기본 20) |

```json
{ "items": [ WellnessProduct, ... ], "next_cursor": 20, "limit": 20 }
```

- 제품을 `id` 순서로 줍니다. `cursor` 를 주면 **그 id 보다 큰 것부터** `limit` 개 (offset 이 아니라서 중간에 제품이 더해지거나 지워져도 겹치거나 빠지지 않음).
- `next_cursor` 가 `null` 이면 마지막 쪽입니다. 화면은 이 값을 그대로 `cursor` 로 넘겨 '더 보기'를 합니다.
- 다른 목록(프로그램 · 숙소 · 카페/식당 · 뷰티 · 관광지)은 아직 `page` · `size` 방식입니다.

### 관리자: 제품 고치기 (`/admin/products`)

- 관리자 주소는 `X-Admin-Token: <관리자 키>` 머리글이 있어야 합니다. 키는 서버의 `api/.env` 의 `ADMIN_TOKEN` (비밀 값, 화면 코드에 적지 않음 — 관리자가 화면에 직접 입력).
  - 머리글이 없거나 틀리면 `401` `{ "detail": "관리자 키가 맞지 않아요." }`
  - 서버에 `ADMIN_TOKEN` 이 비어 있으면 `503` `{ "detail": "관리자 기능이 꺼져 있어요. (ADMIN_TOKEN)" }`
- 읽기 · 검색은 `GET /wellness/products?q=...` 를 함께 씁니다.
- `GET /admin/check` → `{ "ok": true }` (키 확인용)
- `POST /admin/products` 요청 본문(ProductInput) → `201` + 만든 WellnessProduct

```json
{
  "kind": "tea", "title": "제주 귤피차", "overview": "", "how_to": "",
  "benefits": ["마음 안정"], "intensity": "static", "social": "solo",
  "price": 12000, "brand": null, "buy_url": null, "image_url": null
}
```

  - `title` 1~80자, `kind` · `benefits` 는 위 목록 값만, `price` 0 이상 또는 `null`(가격 모름), `buy_url` · `image_url` 은 `http(s)://` 로 시작. 틀리면 `422`.
  - `source_id` 는 서버가 `ADM-...` 로 붙입니다.
- `PUT /admin/products/{id}` 같은 본문 → 고친 WellnessProduct. 없으면 `404` `{ "detail": "제품을 찾을 수 없습니다." }`
- `DELETE /admin/products/{id}` → `204`. 없으면 `404`.
- 샘플 모드(DB 없이 도는 서버)에서는 고친 내용을 서버가 켜져 있는 동안만 기억합니다. 다시 켜면 처음 샘플로 돌아갑니다.

### 관리자: AI 에게 시키기 (`/admin/ai`)

사람이 칸을 채우는 대신, 관리자가 할 일을 글로 쓰면 AI(Gemini, 서버 키 `GEMINI_API_KEY`)가 제품 목록을 보고 변경안을 만듭니다.
**미리보기 → 적용** 두 단계라서, 관리자가 '적용'을 누르기 전에는 아무것도 바뀌지 않습니다. 두 주소 모두 `X-Admin-Token` 이 필요합니다.

`POST /admin/ai/plan` 요청: `{ "message": "제주 당근주스 15000원 추가하고, 차 종류 가격 모르는 것 정리해줘" }` (1~500자)

```json
{
  "summary": "당근주스를 새로 만들고, 가격을 모르는 차 1개에 가격을 넣어요.",
  "actions": [
    { "op": "create", "id": null, "title": "제주 당근주스", "product": ProductInput, "reason": "요청한 새 제품" },
    { "op": "update", "id": 21, "title": "제주 유기농 녹차", "product": ProductInput, "reason": "가격 모름 → 12000원" },
    { "op": "delete", "id": 30, "title": "중복된 제품", "product": null, "reason": "같은 제품이 두 번 있음" }
  ]
}
```

- `op`: `create` · `update` · `delete`. `update` 의 `product` 는 고친 뒤의 전체 값(바뀌지 않은 칸은 지금 값 그대로).
- 서버가 AI 답을 검사합니다: 없는 제품 번호, 규칙(ProductInput)에 맞지 않는 값은 버리고, 변경은 한 번에 10개까지. 할 일이 없으면 `actions: []`.
- 오류(`{ "detail": { "code": "...", "message": "..." } }`): `503` `no_server_key`(서버에 Gemini 키 없음) · `server_key_error`, `502` `ai_error`(AI 가 답하지 못함).

`POST /admin/ai/apply` 요청: `{ "actions": [ 위 plan 의 actions 그대로(관리자가 뺀 것은 빼고) ] }` (1~10개)

```json
{ "created": 1, "updated": 1, "deleted": 0, "skipped": 0 }
```

- 본문을 다시 ProductInput 규칙으로 검사합니다(틀리면 `422`). 그 사이 지워진 제품은 `skipped` 로 셉니다.

### GET /wellness/{id} · GET /wellness/stays/{id}

- `/wellness/1` → WellnessProgram. 없으면 `404` `{ "detail": "웰니스 프로그램을 찾을 수 없습니다." }`
- `/wellness/stays/1` → 숙소 + `"programs": [ WellnessProgram, ... ]`(그 숙소가 운영하는 프로그램). 없으면 `404` `{ "detail": "숙소를 찾을 수 없습니다." }`
- 프로그램 번호는 **숫자만** 받습니다. 그래서 `/wellness/stays` · `/wellness/products` 같은 글자 주소와 섞이지 않습니다.

### POST /wellness/needs — 나에게 필요한 쉼 찾기

요청(모두 1~5, 기본 3. 범위를 벗어나면 `422`):

```json
{
  "energy": 2, "tension": 4, "sleep": 2, "stress": 4,
  "mood": 2, "interest": 2, "social_energy": 2, "loneliness": 2,
  "season": "겨울"
}
```

- 몸: `energy` 에너지 · `tension` 긴장 · `sleep` 잠 / 마음: `stress` · `mood` 가라앉음 · `interest` 흥미 줄어듦 / 관계: `social_energy` 어울리고 싶은 정도 · `loneliness` 외로움. `season` 은 선택.
- 답변은 **저장하지 않습니다**.

응답:

```json
{
  "type": { "id": "body", "emoji": "♨️", "title": "몸을 풀어 줄 때예요", "description": "..." },
  "understood": ["몸의 에너지가 낮아요 → ...", ...],
  "understood_codes": ["needs.low_energy", ...],
  "gauges": [ { "label": "몸의 여유", "value": 25, "hint": "에너지 · 긴장 · 수면" }, ... ],
  "solo": [ { "reason": "'몸 이완'에 좋은 정적 프로그램이에요.", "reason_code": "pick.benefit", "reason_params": { "benefit": "몸 이완", "intensity": "static" }, "program": WellnessProgram }, ... ],
  "together": [ ...solo 와 같은 모양... ],
  "products": [ { "reason": "...", "reason_code": "product.benefit", "reason_params": { "benefit": "몸 이완" }, "product": WellnessProduct }, ... ],
  "care": null,
  "course_hint": { "energy": 2, "stress": 4, "sleep": 2, "prefer": ["tea", "forest"] },
  "notice": "이 결과는 여행 추천을 위한 자기 점검이며 의학적 진단이 아닙니다. 답변은 저장하지 않습니다."
}
```

- `gauges` 는 몸 · 마음 · 관계 세 개, `value` 는 0~100.
- `solo`(혼자 하는 쉼) · `together`(함께 하는 쉼)는 각각 3개까지, `products` 는 4개까지.
- `care` 는 `mood` · `interest` 가 모두 높을 때(하나는 5, 다른 하나는 4 이상)만 옵니다: `{ "message": "...", "contacts": ["정신건강 위기상담 1577-0199 (24시간)", "자살예방 상담전화 109 (24시간)"] }`. 화면은 이 안내를 결과 맨 위에 보여 줍니다.
- `course_hint` 는 "이 결과로 코스 만들기"에 그대로 넘기는 값입니다(`POST /wellness/course` 요청의 일부).

### POST /wellness/course — 컨디션 맞춤 하루 코스

요청(컨디션만 넣어도 됩니다):

```json
{
  "energy": 2, "stress": 4, "sleep": 2,
  "mobility": "normal",
  "prefer": ["forest"], "avoid": [],
  "season": "겨울", "party": "solo",
  "length": "half", "budget": 100000
}
```

- `energy` · `stress` · `sleep` 은 1~5(기본 3). `mobility`: `easy`(걷기 부담 적게) · `normal`.
- `length`: `half` 2곳 · `day` 3곳(기본) · `long` 4곳(1박 포함 가능). `budget` 은 1인 총예산(원), 없으면 제한 없음.

응답:

```json
{
  "understood": ["많이 지쳐 있어요 → 걷기 부담이 적은 쉼 위주로 골랐어요.", ...],
  "understood_codes": ["course.tired", ...],
  "steps": [
    { "order": 1, "slot": "낮", "move_km": 0.0, "reason": "지친 몸에 부담이 적은 쉼 프로그램이에요.", "reason_code": "reason.gentle", "reason_params": {}, "program": WellnessProgram }
  ],
  "meals": [
    { "when": "점심", "when_code": "meal.lunch", "reason": "코스 중간에 들르기 좋은 웰니스 식당이에요. ...", "reason_code": "meal.lunch", "move_km": 13.9, "place": WellnessPlace }
  ],
  "total_price": 90000,
  "price_unknown": 1,
  "total_move_km": 10.2,
  "tips": ["운영 시간 · 요금은 바뀔 수 있어요. ..."],
  "tip_codes": ["tip.official"],
  "notice": "학습용 결과물입니다(공식 안내 아님). 프로그램 · 가격 · 평점은 샘플 더미 데이터입니다."
}
```

- `slot`: `아침` · `낮` · `저녁`. `move_km` 는 앞 장소에서의 직선거리입니다.
- `total_price` 는 요금을 아는 곳만 더한 값이고, `price_unknown` 은 요금을 모르는 곳(`price: null`)의 수입니다. 1 이상이면 화면은 "요금을 모르는 곳 N곳 제외"를 함께 보여 줍니다. 예산(`budget`)을 넘는지 볼 때도 요금을 아는 곳만 셉니다.
- 평점이 없는 곳이 이유 없이 뽑히면 `reason_code` 는 `reason.fit`(오늘 컨디션에 무난한 곳) 입니다. `POST /wellness/needs` 의 같은 경우는 `pick.fit` 입니다.
- 코스에는 DB 에 있는 프로그램만 들어갑니다. `meals` 는 코스 근처의 웰니스 카페 · 식당입니다.

## 마음 돌봄 (상담 전화 · 상담센터)

마음이 힘들 때 찾을 수 있는 **공공** 상담 전화와 제주의 공공 상담센터입니다. 로그인 없이 쓸 수 있습니다.

- 센터 정보는 지어내지 않고 공식 자료(보건복지부 센터 현황, 제주복지넷)에서 확인한 것만 넣습니다. 확인한 날짜(`verified_on`)와 출처(`sources`)를 함께 돌려줍니다.
- 민간 상담소는 넣지 않습니다(광고처럼 보이거나 금방 바뀔 수 있어서).
- 화면은 `notice`(진단하지 않음 · 방문 전 전화 확인)를 꼭 보여 주고, 전화번호는 눌러서 바로 걸 수 있게(`tel:`) 만듭니다.

### GET /care

쿼리: `kind`(선택) — `mental` 정신건강복지센터 · `addiction` 중독관리통합지원센터 · `youth` 청소년상담복지센터. 정해진 값이 아니면 `422`.

```json
{
  "hotlines": [
    { "code": "emergency", "number": "119", "label": "생명이 위급할 때", "hours": "24시간" },
    { "code": "suicide", "number": "109", "label": "자살예방 상담전화", "hours": "24시간" },
    { "code": "crisis", "number": "1577-0199", "label": "정신건강 위기상담", "hours": "24시간" },
    { "code": "youth", "number": "1388", "label": "청소년 상담", "hours": null }
  ],
  "centers": [
    {
      "id": 1,
      "source_id": "C001",
      "kind": "mental",
      "title": "제주특별자치도 광역정신건강복지센터",
      "address": "제주특별자치도 제주시 아란13길 15 제주대학교병원 별관",
      "lat": 33.46694,
      "lng": 126.54539,
      "tel": "064-717-3000",
      "homepage": "http://jejumind.or.kr",
      "note": "제주 전체를 맡는 센터 · 중독 상담도 함께"
    }
  ],
  "notice": "진단을 하지 않는 안내 정보입니다. ...",
  "verified_on": "2026-12-02",
  "sources": ["https://www.mohw.go.kr/menu.es?mid=a10706040200", "..."]
}
```

- `hotlines` 는 늘 같은 순서로 4개 옵니다. 화면은 `code` 로 번역 문구를 찾고, 없으면 `label` 을 그대로 씁니다. `hours` 는 확인하지 못했으면 `null`.
- `centers` 의 `address` · `lat` · `lng` · `homepage` · `note` 는 `null` 일 수 있습니다. 좌표가 없는 센터는 지도에 그리지 않습니다.
- 정해진 순서(`id`)로 오며 쪽 나눔은 없습니다(몇 곳뿐이라서).

## 챗봇 — 귤멍 쉼 도우미 (POST /chat)

컨디션 · 기분 · 함께 가는 사람 · 예산을 말하면, **우리 DB 에 있는** 웰니스(프로그램 · 숙소 · 카페/식당 · 뷰티)만 골라 최대 3개 추천합니다. AI 는 Gemini(`GEMINI_MODEL`, 기본 `gemini-3.5-flash-lite`).

- AI 가 목록에 없는 곳을 말하면 버립니다. 같은 것은 한 번만, 최대 3개.
- **위기 표현**(죽고 싶다 · 자해 · suicide · 死にたい 등)이면 AI 를 부르지 않고 바로 공공 상담 전화를 돌려줍니다(`source: "care"`, 무료 횟수도 쓰지 않음).
- 제주 웰니스와 관계없는 질문은 짧게 정중히 거절합니다. 의학적 진단 · 치료 이야기는 하지 않습니다.
- 질문 내용은 저장하지 않습니다. 사용량 표(`chat_usage`)에는 기기 id · IP 해시 · 키 종류 · 토큰 수만 적습니다.

머리글:

| 이름 | 필수 | 뜻 |
|---|---|---|
| `X-Client-Id` | 예 | 브라우저 · 앱이 처음 만든 무작위 id (영문 · 숫자 · `-` 8~64자). 없으면 400 `no_client` |
| `X-Gemini-Key` | 아니오 | 본인 Gemini 키. 있으면 무료 횟수와 상관없이 이 키로 묻습니다. 서버는 저장 · 기록하지 않습니다 |

요청:

```json
{ "message": "어깨가 뭉치고 잠을 잘 못 자요. 혼자 조용히 쉬고 싶어요", "history": [ { "role": "user", "text": "..." }, { "role": "assistant", "text": "..." } ], "lang": "ko" }
```

- `message` 1~500자, `history` 최근 6개까지(각 600자), `lang`: `ko` · `en` · `zh` · `ja` (답하는 언어)

응답:

```json
{
  "answer": "몸과 마음을 푹 쉴 수 있도록 편안한 프로그램과 스파를 골라 보았어요.",
  "picks": [ { "kind": "program", "id": 3, "source_id": "JW003", "title": "교래 숲속 싱잉볼 휴식", "category": "forest", "reason": "...", "image_url": "...", "lat": 33.4, "lng": 126.6 } ],
  "hotlines": [],
  "source": "ai",
  "usage": { "free_limit": 3, "used": 1, "remaining": 2, "own_key": false }
}
```

- `kind`: `program`(→ `/wellness/{id}`) · `stay`(→ `/stays/{id}`) · `place` · `beauty`(→ 지도). 화면은 `source_id` 로 번역 이름을 찾습니다.
- `category`: 그곳의 웰니스 분류(`forest` · `sea` · `oreum` · `tea` …, 없으면 `null`). 화면은 추천들의 분류를 모아 "이대로 하루 코스 만들기"(`POST /wellness/course` 의 `prefer`)로 넘깁니다.

무분별한 호출 막기 (오류는 `{ "detail": { "code": "...", "message": "..." } }`):

| 상태 | code | 언제 |
|---|---|---|
| 429 | `free_limit` | 서버 키 무료 질문을 다 씀 — **같은 기기 id 또는 같은 IP** 마다 `CHAT_FREE_LIMIT`(기본 3)번. 브라우저를 지워도 IP 가 같으면 그대로 |
| 429 | `too_fast` | 같은 IP 에서 1분에 10번 넘게 (서버가 켜져 있는 동안 기억) |
| 400 | `bad_key` | 넣은 본인 키를 Gemini 가 받지 않음 |
| 503 | `no_server_key` · `server_key_error` | 서버 키가 없거나 쓸 수 없음 (본인 키를 넣으면 쓸 수 있음) |
| 502 | `ai_error` | AI 가 답하지 못함 |

### GET /chat/usage

`X-Client-Id` 머리글 → `{ "free_limit": 3, "used": 1, "remaining": 2, "own_key": false }`

# 제주 한 바퀴 — 앱 (Flutter) · 웰니스 (`my-jeju`)

제주 웰니스 체험 프로그램과 치유 관광을 찾는 앱입니다. 같은 브랜치의 웹(`web/`) 화면을 앱으로 옮겼습니다.
데이터는 모두 서버(`api/`) 주소에서 받아 옵니다. 로그인 · 찜 · AI 일정은 이 브랜치 서버에 없어서 앱에서도 뺐습니다.

## 실행 방법

```bash
flutter pub get
cp env.example.json env.json        # Windows PowerShell 은 copy 를 쓰세요
flutter run --dart-define-from-file=env.json                 # 안드로이드 에뮬레이터
flutter run -d chrome --dart-define-from-file=env.json       # 크롬
```

## 설정 값 (`env.json`)

- `API_URL`: 서버(FastAPI) 주소. 안드로이드 에뮬레이터는 `http://10.0.2.2:8000`, 크롬은 `http://localhost:8000`.
  비밀 키는 앱에 넣지 않습니다(서버의 `api/.env` 에만).

## 웹으로 배포 (Vercel)

배포 주소: https://jeju-hanbakwi-wellness-app.vercel.app (배포한 서버에 연결)

```bash
flutter build web --release --dart-define=API_URL=https://jeju-hanbakwi-wellness-api.vercel.app
npx vercel deploy build/web --prod --name jeju-hanbakwi-wellness-app
```

Vercel 에는 Flutter 가 없어서 내 PC 에서 빌드한 `build/web` 폴더를 올립니다. 서버의 CORS 규칙이 `jeju-hanbakwi-wellness-*.vercel.app` 을 이미 허용합니다.

## 검사 명령

```bash
flutter analyze   # 정적 분석
flutter test      # 단위·위젯 테스트 (가짜 서버로 화면 흐름까지)
```

## 화면 (하단 탭 5개, 넓은 화면은 왼쪽 메뉴)

| 탭 | 웹 주소 | 내용 |
|---|---|---|
| 홈 | `/` | 숨 쉬는 표지 · 관광지 줄 · 웰니스 지도 · 프로그램/숙소/카페·식당/제품 줄(혼자·함께 거르기) |
| 탐색 | `/explore` | 관광지 검색 · 테마 칩 |
| 쉼 찾기 | `/needs` | 질문 슬라이더 → 나의 쉼 유형 · 혼자/함께 추천 · 제품 → 코스로 이어 가기 |
| 웰니스 | `/wellness` | 프로그램 목록(분류 · 계절 · 함께 · 강도 거르기) → 상세 |
| 맞춤 코스 | `/course` | 조건 · 취향 → 하루 코스 타임라인 · 근처 식당/카페 |

숙소 · 카페/식당 · 제품 · 지도 화면은 홈의 "전체 보기" / "크게 보기" 로 엽니다.

## 4개 언어

화면 문구와 데이터 번역은 웹의 사전을 그대로 씁니다. 웹 사전을 고쳤으면 저장소 루트에서 다시 내보내세요.

```bash
node app/tool/export_i18n.mjs     # web/src/lib/i18n/*.ts → app/assets/i18n/*.json
```

앱에만 있는 문구는 `lib/i18n/strings.dart` 의 `_appOnly` 에 둡니다. 고른 언어는 기기에 기억해(`lib/i18n/lang_store.dart`, 웹과 같은 이름 `jeju-lang`) 앱을 껐다 켜도 그대로입니다.

## 폴더 안내 (`lib/`)

| 폴더·파일 | 하는 일 |
|---|---|
| `main.dart`, `app.dart`, `app_scope.dart` | 시작점 · 테마 · 탭 이동 통로(`ShellController`: 탐색/웰니스/코스로 조건을 들고 이동) |
| `screens/` | 화면. `home_shell.dart` 가 탭, `detail_scaffold.dart` · `filtered_list_body.dart` 가 상세 · 목록 화면의 공통 틀 |
| `controllers/` | 상태. `loader.dart`(불러오기 · 늦게 온 응답 버리기)를 바탕으로 홈 · 탐색 · 목록 · 쉼 찾기 · 코스 · 지도 |
| `widgets/` | 카드 · 칩 · 슬라이더 · 지도 · 상태 화면(불러오는 중 / 없음 / 오류) |
| `models/` | 서버 응답 모양(`spot.dart`, `wellness.dart`) |
| `api/api_client.dart` | 서버와 통하는 **유일한 문** |
| `i18n/` | 언어 사전 읽기 · 바꾸기 |
| `format.dart`, `map_points.dart` | 화면 없이 테스트하는 계산(검색 거르기, 오류 문구, 지도 핀) |
| `brand.dart`, `theme.dart`, `config.dart` | 서비스 이름 / 색 · 모서리 / 서버 주소 |

## 이걸 바꾸려면 어디를 고치나

| 바꾸고 싶은 것 | 고칠 곳 |
|---|---|
| 화면 문구 | 웹 사전(`web/src/lib/i18n/*.ts`) → 내보내기 스크립트 |
| 색 · 모서리 | `lib/theme.dart` 한 곳 |
| 탭 | `lib/app_scope.dart` 의 `AppTab` 과 `lib/screens/home_shell.dart` |
| 새 서버 주소 | ① `docs/api.md` ② `lib/models/` ③ `lib/api/api_client.dart` ④ 컨트롤러 ⑤ `test/` |

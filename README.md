# 🍊 귤멍 — 숨 고르러, 제주

> 불멍 · 물멍처럼 **귤 한 알 까 놓고 멍하니 쉬기.**
> 지금 컨디션에 맞는 숲 · 바다 · 오름의 쉼을 찾아 주는 제주 웰니스 · 치유 관광 길잡이입니다.

| 써 보기 | 주소 |
|---|---|
| 웹 | https://jeju-hanbakwi-wellness.vercel.app |
| 앱 (Flutter 웹 버전) | https://jeju-hanbakwi-wellness-app.vercel.app |
| 서버 API 문서 | https://jeju-hanbakwi-wellness-api.vercel.app/docs |

발표 · 시연 순서는 [docs/demo.md](docs/demo.md) 에 있습니다.

### 주요 기능

| 기능 | 하는 일 |
|---|---|
| 쉼 찾기 | 지금 몸과 마음 상태를 고르면 맞는 쉼(숲 · 바다 · 오름 · 차·온천·스파)을 골라 줌 |
| 웰니스 | 제주 웰니스 체험 프로그램 · 숙소 · 카페 · 뷰티를 지도와 목록으로 |
| 맞춤 코스 | 컨디션 · 좋아하는 쉼 · 예산 · 길이로 하루 코스를 짜 줌 (가까운 순서, 근처 식당 · 카페까지) |
| 귤멍 모드 | 화면의 귤 까기, 앱이 직접 만드는 제주 소리(파도 · 숲 바람 · 빗소리), **쉼 전후 기분 기록**(얼마나 가벼워졌는지 막대로) |
| 쉼 도우미 (AI 챗봇) | 고민을 말하면 귤멍 DB 에 있는 곳만 골라 추천 → **"이대로 하루 코스 만들기"** 로 맞춤 코스에 바로 연결. 무료 3번, 그다음은 내 Gemini 키 |
| 마음 돌봄 | 힘든 마음이 보이면 AI 대신 상담 전화(109 등)와 상담센터를 먼저 안내 |
| 4개 언어 | 한국어 · English · 简体中文 · 日本語 |
| 웹 + 앱 | 같은 서버를 웹(Next.js)과 앱(Flutter)이 함께 씀 |

### 화면

| | 웹 | 앱 |
|---|---|---|
| 홈 / 귤멍 모드 | <img src="docs/images/web-home.jpg" width="360"> | <img src="docs/images/app-rest.png" width="180"> |
| 쉼 도우미 | <img src="docs/images/web-chat.jpg" width="360"> | <img src="docs/images/app-chat.png" width="180"> |
| 맞춤 코스 | <img src="docs/images/web-course.jpg" width="360"> | <img src="docs/images/app-course.png" width="180"> |
| 쉼 전후 기분 기록 | <img src="docs/images/web-rest.jpg" width="360"> | (위 귤멍 모드 화면) |

### 구조

```
[web  Next.js] ─┐
                ├─→ [api  FastAPI] ───→ Supabase (PostgreSQL)
[app  Flutter] ─┘         └─→ Gemini (쉼 도우미)
```

화면은 DB 나 AI 를 직접 부르지 않고 **반드시 서버를 거칩니다.** 비밀 키는 서버(`api/.env`, Vercel 환경 변수)에만 있습니다.

---

> 아래는 이 프로젝트가 출발한 수업용 샘플 '제주 한 바퀴'의 안내입니다. (화면이 서버를 거쳐 DB 를 쓰는 구조를 처음부터 끝까지 따라 만들어 보는 교재)

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `api/` | 서버 (FastAPI) · 테스트 |
| `supabase/` | DB 테이블 정의 (SQL) |
| `docs/` | 문서 (아래 "문서" 표) |
| `dev/` | (강사용) Docker 로 띄우는 로컬 DB |

## 문서

| 문서 | 내용 |
|---|---|
| [발표 · 시연 순서](docs/demo.md) | 시연 순서, 시연 전 준비, 예상 질문 |
| [구조와 설계](docs/architecture.md) | 층 나누기, 쓰인 설계 패턴, 자료가 흐르는 길, 테스트 전략 |
| [API 명세](docs/api.md) | 서버 주소와 응답 모양 (웹·앱이 함께 쓰는 약속) |
| [화면·디자인 기준](docs/design.md) | 디자인 토큰, 화면 구성 |
| [배포 안내](docs/deploy.md) | Supabase + Vercel 무료 등급에 올리는 순서 |
| [운영과 수정](docs/operations.md) | 올린 뒤 살펴보기, 데이터 바꾸기, "이걸 바꾸려면 어디를", 사고 대응 |
| [일차별 브랜치](docs/steps.md) | `step-1` ~ `step-6` 쓰는 방법 |
| [체크리스트](docs/CHECKLIST.md) | 무엇을 확인했고 무엇이 남았는지 |
| [코드 분석 기록](docs/code-analysis-2026-11-20.md) | 고친 것, 보류·기각한 것과 이유 |
| [사진 출처](docs/photo-credits.md) | 샘플 사진의 저작자와 라이선스 |

## 일차별 브랜치

`main` 은 완성본이고, `step-1` ~ `step-6` 은 각 일차 수업이 끝났을 때의 상태입니다. 전날 다 못 끝냈으면 그날 브랜치에서 다시 시작할 수 있습니다. 쓰는 방법은 [docs/steps.md](docs/steps.md).

| 브랜치 | 그날까지 있는 것 |
|---|---|
| `step-1` | Next.js 첫 화면 한 장 |
| `step-2` | 홈·탐색·상세(임시 데이터), DB 테이블, 서버 첫 API |
| `step-3` | 외부 데이터 가공·적재, 날씨, 웹과 서버 연결 |
| `step-4` | 구글 로그인, 찜 |
| `step-5` | AI 일정, 일정 저장, 앱 홈·탐색·상세 |
| `step-6` | 앱 로그인·찜·AI 플래너 (= `main`) |

## 지키는 규칙

1. 화면(web)은 DB 를 직접 부르지 않고 **반드시 서버(api)를 거칩니다.** (지금은 임시 데이터를 쓰고, 3일차에 서버와 연결합니다)
2. **비밀 키는 `api/.env` 에만** 둡니다. `.env` 파일은 git 에 올라가지 않습니다.

## 처음 실행하기

준비물: Node.js 22 이상 · Python 3.12 이상 · Supabase 프로젝트
폴더는 `C:\work\jeju-hanbakwi` 처럼 **영문 경로**에 두세요.

### 1. DB 만들기

Supabase 대시보드 > SQL Editor 에 [`supabase/migrations/`](supabase/migrations) 의 SQL 파일을 **번호 순서대로**(001 → 002) 붙여 넣고 실행합니다. 이어서 [`supabase/seed_step2.sql`](supabase/seed_step2.sql) 을 실행하면 임시 관광지 12건이 들어갑니다. 관광지 사진은 그다음 [`105_spot_photos.sql`](supabase/migrations/105_spot_photos.sql) 로 채웁니다.

### 2. 서버 (api)

```bash
cd api
python -m venv .venv
.venv\Scripts\activate            # macOS·Linux: source .venv/bin/activate
pip install -r requirements-dev.txt
copy .env.example .env            # 그다음 .env 를 열어 값을 채웁니다
uvicorn main:app --reload
```

`http://localhost:8000/docs` 에서 주소를 직접 눌러 볼 수 있습니다. 테스트는 `pytest`.

### 3. 웹 (web)

```bash
cd web
npm install
npm run dev
```

`http://localhost:3000`

## VS Code 에서 작업하기

1. VS Code 에서 **이 저장소 폴더 하나**를 엽니다. (`파일 > 폴더 열기`) 오른쪽 아래에 뜨는 "권장 확장 설치"를 누릅니다.
2. `Ctrl+Shift+P` → `Tasks: Run Task` 에서 고릅니다.

| 작업 | 하는 일 |
|---|---|
| 서버 + 웹 함께 실행 | 터미널 두 개에 서버(8000)와 웹(3000)을 띄움 |
| 검사: 서버 테스트 / 웹 | 고친 뒤 깨진 곳이 없는지 확인 |

3. 로컬에서 확인하는 주소: 웹 `http://localhost:3000` · 서버 `http://localhost:8000/docs`

## 내 주제로 바꾸기 — 두 가지만

| 바꾸는 것 | 고치는 파일 |
|---|---|
| ① 데이터 | `api/constants.py`(테마 목록) · `web/src/lib/sample-spots.json`(임시 관광지) · `supabase/seed_step2.sql` |
| ② 브랜드 | `web/src/lib/brand.ts` · `web/src/app/globals.css`(색) |

더 많은 "이걸 바꾸려면 어디를"은 [운영과 수정](docs/operations.md)에, 올리는 방법은 [배포 안내](docs/deploy.md)에 있습니다.

## 쓰는 외부 서비스 (모두 무료 등급)

Supabase · Vercel

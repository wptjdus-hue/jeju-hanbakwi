# 다른 컴퓨터(집)에서 이어서 하기

코드는 모두 GitHub(`wptjdus-hue/jeju-hanbakwi`)에 있습니다. 작업 브랜치는 `my-jeju` 이고 `main` 과 같습니다.
GitHub 에 **없는 것**은 두 가지뿐입니다: 비밀 키 파일, 과제 제출 파일(바탕화면). 이 둘만 따로 옮기면 됩니다.

## 1. 집 컴퓨터에 설치할 것

| 프로그램 | 버전 (학원 컴퓨터 기준) | 확인 명령 |
|---|---|---|
| Git | 2.4x 이상 | `git --version` |
| Node.js | 22 이상 (학원 26) | `node -v` |
| Python | 3.12 이상 (학원 3.14) | `python --version` |
| Flutter | 3.35 (앱을 고칠 때만) | `flutter --version` |
| VS Code · Claude 앱 | 최신 | |

## 2. 코드 받기

폴더는 **영문 경로**에 둡니다.

```powershell
mkdir C:\work\jeju; cd C:\work\jeju
git clone https://github.com/wptjdus-hue/jeju-hanbakwi.git
cd jeju-hanbakwi
git switch my-jeju
```

처음 `git push` 할 때 GitHub 로그인 창이 뜨면 로그인합니다.

## 3. 비밀 키 파일 넣기 (git 에 올리지 않는 파일)

학원 컴퓨터에서 USB 로 가져온 파일을 **같은 자리**에 넣습니다.

| 파일 | 넣을 자리 | 들어 있는 것 (이름만) |
|---|---|---|
| `.env` | `api\.env` | SUPABASE_URL · SUPABASE_SERVICE_ROLE_KEY · ALLOWED_ORIGINS · GEMINI_API_KEY · TOUR_API_KEY · KAKAO_REST_API_KEY |
| `.env.local` | `web\.env.local` | NEXT_PUBLIC_API_URL |
| `env.json` | `app\env.json` | API_URL |

파일이 없으면 `*.example` 파일을 복사해 만들고, 값은 각 서비스 화면에서 다시 받습니다.
(Supabase → Project Settings → API, Gemini → aistudio.google.com 의 API 키, TourAPI · Kakao → 각 개발자 사이트)
관리자 키 `ADMIN_TOKEN` 은 배포 서버(Vercel)에만 있습니다. 로컬에서 관리자 화면을 쓰려면 `api\.env` 에 아무 값이나 한 줄 더합니다.

## 4. 설치하고 실행

```powershell
cd api; python -m venv .venv; .venv\Scripts\pip install -r requirements-dev.txt; .venv\Scripts\python -m pytest -q; cd ..
cd web; npm install; npm test; cd ..
cd app; flutter pub get; flutter test; cd ..
```

실행은 README 의 "처음 실행하기" · "VS Code 에서 작업하기" 를 따릅니다. (서버 8000, 웹 3000)

## 5. 배포 (Vercel)

배포 명령은 학원과 같습니다. 집에서 처음이면 Vercel 로그인과 프로젝트 연결을 한 번 합니다.

```powershell
npx.cmd vercel login
npx.cmd vercel link --cwd C:\work\jeju\jeju-hanbakwi\api     # jeju-hanbakwi-wellness-api 고르기
npx.cmd vercel link --cwd C:\work\jeju\jeju-hanbakwi\web     # jeju-hanbakwi-wellness 고르기
npx.cmd vercel deploy --prod --cwd C:\work\jeju\jeju-hanbakwi\api
```

배포 서버의 비밀 값(키)은 Vercel 에 그대로 있으니 다시 넣을 필요가 없습니다.

## 6. 하루를 시작하고 끝낼 때

- 시작: `git switch my-jeju` → `git pull`
- 끝: 테스트 통과 → `git add` · `git commit` → `git push`
- 학원과 집을 오갈 때마다 이것만 지키면 두 컴퓨터가 같아집니다.

## 7. Claude 에게 이어서 시키기

대화 기록은 컴퓨터를 따라오지 않습니다. 대신 저장소 문서가 기억 역할을 합니다.

- `docs/HANDOFF.md` — 인수인계: 지금 상태 · 남은 일 · 기록 (가장 먼저)
- `AGENTS.md` — 규칙 (Claude 가 자동으로 읽음)
- `docs/CHECKLIST.md` — 무엇을 확인했고 무엇이 ⏳ 인지
- 남은 일: 과제 제출용 정리(7-2 · 7-3 · 프롬프트 3), 안드로이드 실기기 확인

첫 말로 "docs/HANDOFF.md 를 읽고 남은 일을 이어서 해 줘" 라고 하면 됩니다.

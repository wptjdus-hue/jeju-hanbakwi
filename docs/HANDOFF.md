# 인수인계 — 학원 ↔ 집

다른 컴퓨터에서 작업을 이어받을 때 **이 파일을 가장 먼저** 읽습니다. 작업을 마칠 때마다 맨 아래 "기록"에 한 줄을 더하고 커밋 · 푸시합니다.
자세한 확인 결과는 `docs/CHECKLIST.md`, 새 컴퓨터 준비는 `docs/home-setup.md`.

## 지금 상태 (2026-12-09, 학원)

- 브랜치: `my-jeju` (GitHub `main` 과 같음). 작업 트리 깨끗함, 모두 푸시됨.
- 배포: 웹 https://jeju-hanbakwi-wellness.vercel.app · 앱(웹 빌드) https://jeju-hanbakwi-wellness-app.vercel.app · 서버 https://jeju-hanbakwi-wellness-api.vercel.app
- 테스트: 서버 pytest · 웹 vitest/lint/tsc/build · 앱 flutter test 모두 통과한 상태로 커밋됨.

## 끝난 것 (배포까지 확인)

| 과제 | 내용 | 확인 |
|---|---|---|
| 7-2 관리자 모드 | 웰니스 제품 만들기 · 고치기 · 지우기 · 검색 (`/admin`, 관리자 키 `X-Admin-Token`) | 배포 웹에서 사용자가 직접 확인 |
| 7-3 커서 페이지네이션 | 제품 목록 · 검색 '더 보기' (`cursor` · `next_cursor`) | 배포 웹 12→31개, 앱 웹 빌드 |
| 프롬프트 3 관리자 AI | 글로 시키면 Gemini 가 변경안 → 미리보기 → '적용' | 배포 웹 + 실제 DB 에서 만들기 · 지우기 |
| 구글 로그인 | 로그인하면 찜 · 장바구니를 계정에 저장 (웹 · 앱 웹 빌드) | 배포 확인 (CHECKLIST) |
| 개인정보처리방침 · 보안 점검 | `/privacy`, OWASP Top 10 (`docs/security-check.md`) | CHECKLIST |
| 귤멍 효과음 | 귤 까기 · 빗소리만, 숨 고르기는 소리 없음 | 배포 확인, 폰에서 귀로 듣기는 ⏳ |
| 발표 자료 | 포트폴리오 PPT · PDF · 3분 영상(`docs/portfolio/`), 영상 순서 발표 PPT 23장(학원 바탕화면 `귤멍_소개영상_발표.pptx`, 저장소에는 없음) | |

## 남은 일 (우선순위 순)

1. **과제 제출용 정리** — 7-2 · 7-3 · 프롬프트 3 를 제출 양식으로 (무엇을 · 어떻게 · 확인 화면)
2. **안드로이드 실기기/에뮬레이터** — 앱 확인, `app/env.json` 에 `SUPABASE_URL` · `SUPABASE_ANON_KEY` 넣고 구글 로그인 뒤 앱으로 돌아오기
3. (선택) Gemini 키 새로 바꾸기 — 키가 채팅 스크린샷에 한 번 보였음. AI Studio 새 키 → `api/.env` → `vercel env add GEMINI_API_KEY --environment production --force` → 서버 재배포
4. (선택) 다른 목록 5곳도 커서 방식으로 (지금은 제품 목록만)

## 꼭 지킬 것

- `AGENTS.md` 규칙: `docs/api.md` 먼저 → 서버(routers→services→repo, pytest) → 웹 · 앱. 기능 하나씩 테스트 → 실행 → 화면 확인 → 커밋 · 푸시.
- 비밀 키는 `api/.env` · `web/.env.local` · `app/env.json` 과 Vercel 에만. 커밋 · 문서 · 채팅에 적지 않기.
- 시작할 때 `git pull`, 끝날 때 `git push`. 두 컴퓨터에서 동시에 같은 파일을 고치지 않기.
- 배포는 사용자가 PowerShell 에서 `npx.cmd vercel deploy --prod --cwd <폴더>` 로 실행.

## 기록 (작업을 마칠 때 한 줄씩)

| 날짜 · 장소 | 한 일 | 다음 사람이 할 일 |
|---|---|---|
| 2026-12-09 학원 | 관리자 AI 진짜 Gemini 확인 · 배포, 영상 순서 발표 PPT, 집 준비 안내(`home-setup.md`), 이 인수인계 문서 | 남은 일 1번부터 |

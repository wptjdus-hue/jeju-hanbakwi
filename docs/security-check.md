# 보안 점검 — OWASP Top 10 기준 (프롬프트 5, 2026-12-08)

웹(Next.js) · 앱(Flutter) · 서버(FastAPI) · 배포 사이트를 OWASP Top 10(2021) 항목으로 살펴봤습니다.
✅ 이미 막혀 있음 · 🔧 이번에 고침 · ⚠️ 남은 위험(이유와 함께)

| OWASP | 무엇을 봤나 | 결과 |
|---|---|---|
| A01 접근 제어 | 토큰 없이 `/me/saves`, 키 없이 `/admin/check` | ✅ 둘 다 401 (배포 서버 실측). `/me` 는 토큰으로 확인한 `user.id` 만 쓰고 모든 질의에 `user_id` 조건, 남의 찜이 안 보이는 테스트 있음 |
| A01 접근 제어 | 다른 사이트(`evil.example.com`)에서 서버 부르기(CORS) | ✅ 거절(400). 내 웹 · 앱 주소와 localhost 만 허용 |
| A02 암호 · 비밀 값 | 비밀 키가 코드 · git 기록 · 배포 화면 번들에 있는지 | ✅ 없음. 화면 번들에는 공개(anon) 키뿐, 비밀 키는 `api/.env` 와 Vercel 환경 변수에만. 관리자 키 비교는 `hmac.compare_digest`(시간 차로 짐작 못 하게) |
| A02 전송 | https · HSTS | ✅ Vercel 이 https 와 HSTS 를 붙임. 안드로이드 평문 http 허용은 debug 빌드에만 |
| A03 인젝션 | DB 질의, 검색어 | ✅ SQL 을 직접 쓰지 않고 Supabase 함수로만. 검색어는 PostgREST 조건 글자(`, ( ) % * " \`)를 지운 뒤 사용(`clean_search`), 찜 키 · 제품 ID 는 정규식으로 모양 검사 |
| A03 XSS | 화면에 HTML 을 그대로 넣는 곳 | ✅ `dangerouslySetInnerHTML` · `innerHTML` 없음 — AI 답도 글자로만 그림 |
| A04 설계 | AI · 챗봇 비용 남용, AI 가 지어낸 장소 | ✅ 무료 질문 횟수 제한, AI 변경안은 미리보기 뒤 사람이 적용, DB 에 없는 장소는 버림 |
| A05 보안 설정 | 응답 보안 머리글 | 🔧 웹: `X-Frame-Options: DENY` · CSP `frame-ancestors 'none'` · `nosniff` · `Referrer-Policy` · `Permissions-Policy` (`web/src/lib/securityHeaders.ts`). 서버: `nosniff` · `DENY` · `no-referrer`, `/me` · `/admin` 응답은 `Cache-Control: no-store` (`api/main.py`) |
| A05 보안 설정 | 서버 `/docs` 공개 | ⚠️ 주소 목록이 보임. 교재 · 시연용으로 일부러 둠 — 모든 주소가 토큰 · 키로 막혀 있어 목록만으로는 쓸 수 없음 |
| A05 보안 설정 | 스크립트까지 막는 엄격한 CSP | ⚠️ 지도 타일 · 관광공사 사진 · Supabase 로그인 주소를 모두 적어야 해서 이번엔 클릭재킹 막기까지만 |
| A06 취약한 부품 | `npm audit` (웹) | ✅ 0건 |
| A07 인증 | 로그인 토큰 확인, 로그아웃 | ✅ 토큰은 서버가 Supabase 에 매번 확인, 틀리면 401. 관리자 키는 탭을 닫으면 잊음(sessionStorage) |
| A08 무결성 | 찜 · 장바구니 값 | ✅ 서버가 모양 · 개수 상한(찜 300 · 장바구니 100줄 · 수량 1~99) 검사, DB 에도 같은 제약 |
| A09 기록 · 감시 | 실패 기록 | ⚠️ Vercel 서버 기록만 있음(별도 경보 없음) |
| A10 SSRF | 서버가 사용자가 준 주소를 부르는지 | ✅ 없음 — 서버가 부르는 곳은 정해진 외부 API(TourAPI · Gemini · 카카오 · Supabase)뿐 |

확인: pytest 151(2개 추가) · vitest 150(2개 추가) · tsc · lint · build 통과, 로컬 빌드 응답에 머리글 5개, 지도 화면 정상.

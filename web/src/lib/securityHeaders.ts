// 모든 화면 응답에 붙이는 보안 머리글 (OWASP A05 보안 설정 오류 점검에서 빠져 있던 것).
// 스크립트를 막는 엄격한 CSP 는 지도 · 사진 · 로그인 주소를 모두 적어야 해서 빼고, 깨질 일 없는 것만 겁니다.
export const SECURITY_HEADERS = [
  // 다른 사이트가 우리 화면을 iframe 에 넣어 속여 누르게 하는 것(클릭재킹) 막기
  { key: "Content-Security-Policy", value: "frame-ancestors 'none'; object-src 'none'; base-uri 'self'" },
  { key: "X-Frame-Options", value: "DENY" },
  // 파일 종류를 브라우저가 멋대로 짐작하지 않게
  { key: "X-Content-Type-Options", value: "nosniff" },
  // 다른 사이트로 갈 때 주소 전체(검색어 등)를 넘기지 않게
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  // 쓰지 않는 기기 권한은 처음부터 끔
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
];

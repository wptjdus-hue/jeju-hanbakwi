// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  // 귤멍: 불멍 · 물멍처럼 "귤 한 알 까 놓고 멍하니 쉬기". 제주(감귤)와 쉼(웰니스)이 두 글자에 함께 들어 있습니다.
  name: "귤멍",
  tagline: "숨 고르러, 제주", // 브라우저 탭 제목 (홈): "숨 고르러, 제주 | 귤멍"
  description:
    "지금 컨디션에 맞는 숲 · 바다 · 오름의 쉼을 찾아 드려요. 제주 웰니스 체험 프로그램과 치유 관광 길잡이.",
  greeting: "숨 고르러, 제주", // 화면에는 번역 사전의 brand.greeting · brand.sub 가 보입니다
  sub: "지금 컨디션에 맞는 숲 · 바다 · 오름의 쉼을 찾아 드려요",
  // 메인 화면에 보이는 만든 사람 이름
  author: "Seoyeon",
  // 개인정보처리방침(/privacy)의 문의 이메일. 비워 두면 연락처 칸을 그리지 않습니다.
  contactEmail: "wptjdus@naver.com",
};

// 상단 메뉴·하단 탭에서 함께 쓰는 메뉴 목록. 화면에 보이는 이름은 번역 사전의 nav.{key} 입니다.
export const NAV_ITEMS = [
  { href: "/", key: "home", label: "홈", icon: "home" },
  { href: "/needs", key: "needs", label: "쉼 찾기", icon: "search" },
  // 탐색(/explore)은 홈의 검색 · 테마 칩에서 들어갑니다. 하단 탭 자리는 주제에 더 가까운 '귤멍 모드'에게.
  { href: "/rest", key: "rest", label: "귤멍", icon: "citrus" },
  { href: "/wellness", key: "wellness", label: "웰니스", icon: "leaf" },
  { href: "/course", key: "course", label: "맞춤 코스", icon: "sparkles" },
] as const;

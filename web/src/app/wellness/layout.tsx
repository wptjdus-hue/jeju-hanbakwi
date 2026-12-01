import type { Metadata } from "next";

// 화면 파일(page.tsx)이 "use client" 라서, 제목·설명은 이 layout 에서 지정합니다.
export const metadata: Metadata = {
  title: "웰니스 프로그램",
  description: "제주 숲 · 바다 · 오름 · 차밭의 웰니스 체험 프로그램과 치유 관광지를 둘러보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

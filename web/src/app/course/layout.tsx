import type { Metadata } from "next";

// 화면 파일(page.tsx)이 "use client" 라서, 제목·설명은 이 layout 에서 지정합니다.
export const metadata: Metadata = {
  title: "나만의 웰니스 코스",
  description: "오늘 컨디션과 취향을 알려 주면 제주 웰니스 체험 · 치유 관광 코스를 짜 드려요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

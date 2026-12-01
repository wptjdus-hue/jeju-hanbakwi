import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "웰니스 프로그램 상세",
  description: "제주 웰니스 체험 프로그램의 시간 · 난이도 · 가격 · 위치를 확인하세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

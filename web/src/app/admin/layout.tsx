import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "관리자 · 제품 관리",
  // 관리자 화면은 검색 엔진에 나오지 않게
  robots: { index: false, follow: false },
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

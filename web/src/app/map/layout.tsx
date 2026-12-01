import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "제주 웰니스 지도",
  description: "웰니스 프로그램 · 숙소 · 카페와 식당 · 관광지를 한 지도에서 보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

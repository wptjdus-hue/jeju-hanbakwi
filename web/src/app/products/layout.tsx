import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "집에서 이어 가는 웰니스",
  description: "여행 뒤에도 집에서 쉼을 이어 가는 차 · 향 · 입욕 · 스트레칭 도구를 효과별로 둘러보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

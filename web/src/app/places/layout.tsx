import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "웰니스 카페 · 식당",
  description: "제주에서 몸이 편한 한 끼와 쉬어 가는 차 한 잔. 혼자 · 단체에 맞춰 골라 보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

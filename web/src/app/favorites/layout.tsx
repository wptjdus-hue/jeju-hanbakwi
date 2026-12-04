import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "내 찜",
  description: "하트를 누른 숙소 · 식당 · 프로그램을 모아 봅니다. 이 기기에만 저장돼요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

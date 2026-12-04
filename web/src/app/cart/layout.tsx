import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "장바구니",
  description: "담아 둔 웰니스 제품을 모아 봅니다. 이 기기에만 저장돼요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

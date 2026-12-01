import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "웰니스 숙소",
  description: "제주에서 머물며 웰니스 프로그램을 함께 즐길 수 있는 숙소를 둘러보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

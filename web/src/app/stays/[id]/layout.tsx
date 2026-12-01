import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "웰니스 숙소 상세",
  description: "숙소 정보와 함께 운영하는 웰니스 프로그램을 확인하세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

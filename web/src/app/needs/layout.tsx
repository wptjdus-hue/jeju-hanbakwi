import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "나에게 필요한 쉼 찾기",
  description: "몸 · 마음 · 관계 상태를 1분 만에 점검하고, 혼자 하는 쉼과 함께 하는 쉼을 추천받아 보세요.",
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}

import type { Metadata, Viewport } from "next";
import "./globals.css";
import { Footer } from "@/components/Footer";
import { Header } from "@/components/Header";
import { I18nProvider } from "@/components/I18nProvider";
import { BRAND } from "@/lib/brand";

export const metadata: Metadata = {
  // 홈 탭: "숨 고르러, 제주 | 귤멍" / 다른 화면 탭: "웰니스 숙소 | 귤멍"
  title: { default: `${BRAND.tagline} | ${BRAND.name}`, template: `%s | ${BRAND.name}` },
  description: BRAND.description,
};

export const viewport: Viewport = { themeColor: "#2F6B4F" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
      <head>
        {/* Pretendard 글꼴. 불러오지 못하면 globals.css 의 시스템 글꼴로 대체됩니다. */}
        <link
          rel="stylesheet"
          href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css"
        />
      </head>
      <body className="min-h-screen antialiased">
        {/* 언어(한국어 · English · 简体中文 · 日本語)를 화면 전체가 함께 씁니다 */}
        <I18nProvider>
          <Header />
          <main className="mx-auto w-full max-w-6xl px-4 pb-10 pt-6 md:pb-12">{children}</main>
          {/* 하단 탭에 가리지 않게 하는 여백(pb-24)은 이제 맨 아래 Footer 가 가집니다 */}
          <Footer />
        </I18nProvider>
      </body>
    </html>
  );
}

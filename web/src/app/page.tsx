"use client";

// 홈: 내 주제(웰니스)가 먼저 보이도록 순서를 잡았습니다.
//   표지(숨 고르러, 제주) → 웰니스 프로그램 · 숙소 · 카페/식당 · 제품 → 지도 → 제주 관광지(검색 · 테마 · 추천)
import { useRouter } from "next/navigation";
import { HomeHero } from "@/components/HomeHero";
import { HomeSpotsRow } from "@/components/HomeSpotsRow";
import { HomeWellnessRows } from "@/components/HomeWellnessRows";
import { useI18n } from "@/components/I18nProvider";
import { MapExplorer } from "@/components/MapExplorer";
import { Reveal } from "@/components/Reveal";
import { SearchBar } from "@/components/SearchBar";
import { ThemeChips } from "@/components/ThemeChips";
import { buildQuery } from "@/lib/format";
import { THEMES } from "@/lib/spots";

export default function HomePage() {
  const router = useRouter();
  const { t } = useI18n();

  return (
    <div className="space-y-10">
      {/* 표지: 처음 들어왔을 때 "가 보고 싶다"를 만드는 자리 */}
      <HomeHero />

      {/* 내 주제: 웰니스 프로그램 · 웰니스 숙소 · 카페/식당 · 제품 (서버에서 받아 옴) */}
      <HomeWellnessRows />

      {/* 지도로 보기: 프로그램 · 숙소 · 카페/식당 · 관광지 (내릴 때 살며시 떠오름) */}
      <Reveal>
        <MapExplorer showFullLink />
      </Reveal>

      {/* 제주 관광지: 검색 · 테마 · 지금 가기 좋은 곳 (웰니스 사이사이 들르기 좋은 곳) */}
      <Reveal className="space-y-6">
        <SearchBar onSearch={(q) => router.push(`/explore${buildQuery({ q })}`)} />
        <section aria-label={t("home.themes")} className="space-y-3">
          <h2 className="text-lg font-bold">{t("home.themes")}</h2>
          <ThemeChips themes={THEMES} onSelect={(theme) => router.push(`/explore${buildQuery({ theme })}`)} />
        </section>
        <HomeSpotsRow />
      </Reveal>
    </div>
  );
}

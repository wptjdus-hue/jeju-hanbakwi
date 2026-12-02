"use client";

// 홈: 표지(숨 고르러, 제주 · 숨 쉬는 원 · 쉼 찾기 / 맞춤 코스 / 지도) → 검색 → 테마 칩 → 관광지 → 지도
//     → 웰니스 프로그램 · 숙소 · 카페/식당 · 집에서 쓰는 제품
import { useRouter } from "next/navigation";
import { HomeHero } from "@/components/HomeHero";
import { HomeSpotsRow } from "@/components/HomeSpotsRow";
import { HomeWellnessRows } from "@/components/HomeWellnessRows";
import { useI18n } from "@/components/I18nProvider";
import { MapExplorer } from "@/components/MapExplorer";
import { SearchBar } from "@/components/SearchBar";
import { ThemeChips } from "@/components/ThemeChips";
import { buildQuery } from "@/lib/format";
import { THEMES } from "@/lib/spots";

export default function HomePage() {
  const router = useRouter();
  const { t } = useI18n();

  return (
    <div className="space-y-8">
      {/* 표지: 처음 들어왔을 때 "가 보고 싶다"를 만드는 자리 */}
      <HomeHero />

      <SearchBar onSearch={(q) => router.push(`/explore${buildQuery({ q })}`)} />

      <section aria-label={t("home.themes")} className="space-y-3">
        <h2 className="text-lg font-bold">{t("home.themes")}</h2>
        <ThemeChips themes={THEMES} onSelect={(theme) => router.push(`/explore${buildQuery({ theme })}`)} />
      </section>

      {/* 지금 가기 좋은 관광지: 서버(GET /spots)에서 받아 옴 */}
      <HomeSpotsRow />

      {/* 지도로 보기: 프로그램 · 숙소 · 카페/식당 · 관광지 */}
      <MapExplorer showFullLink />

      {/* 내 주제: 웰니스 프로그램 · 웰니스 숙소 · 카페/식당 · 제품 (서버에서 받아 옴) */}
      <HomeWellnessRows />
    </div>
  );
}

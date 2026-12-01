"use client";

// 홈: 표지(숨 고르러, 제주 · 숨 쉬는 원 · 쉼 찾기 / 맞춤 코스 / 지도) → 검색 → 테마 칩 → 관광지 → 지도
//     → 웰니스 프로그램 · 숙소 · 카페/식당 · 집에서 쓰는 제품
import { useRouter } from "next/navigation";
import { HomeHero } from "@/components/HomeHero";
import { HomeWellnessRows } from "@/components/HomeWellnessRows";
import { useI18n } from "@/components/I18nProvider";
import { MapExplorer } from "@/components/MapExplorer";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { ThemeChips } from "@/components/ThemeChips";
import { buildQuery } from "@/lib/format";
import { findSpots, THEMES } from "@/lib/spots";

export default function HomePage() {
  const router = useRouter();
  const { t } = useI18n();
  // 임시 데이터의 앞쪽 6건 (3일차에 서버에서 받아 옵니다)
  const recommended = findSpots().slice(0, 6);

  return (
    <div className="space-y-8">
      {/* 표지: 처음 들어왔을 때 "가 보고 싶다"를 만드는 자리 */}
      <HomeHero />

      <SearchBar onSearch={(q) => router.push(`/explore${buildQuery({ q })}`)} />

      <section aria-label={t("home.themes")} className="space-y-3">
        <h2 className="text-lg font-bold">{t("home.themes")}</h2>
        <ThemeChips themes={THEMES} onSelect={(theme) => router.push(`/explore${buildQuery({ theme })}`)} />
      </section>

      <section aria-label={t("home.spots")} className="space-y-3">
        <h2 className="text-lg font-bold">{t("home.spots")}</h2>
        <div className="no-scrollbar -mx-4 flex snap-x gap-4 overflow-x-auto px-4 pb-2">
          {recommended.map((spot) => (
            <SpotCard key={spot.id} spot={spot} className="w-64 shrink-0 snap-start" />
          ))}
        </div>
      </section>

      {/* 지도로 보기: 프로그램 · 숙소 · 카페/식당 · 관광지 */}
      <MapExplorer showFullLink />

      {/* 내 주제: 웰니스 프로그램 · 웰니스 숙소 · 카페/식당 · 제품 (서버에서 받아 옴) */}
      <HomeWellnessRows />
    </div>
  );
}

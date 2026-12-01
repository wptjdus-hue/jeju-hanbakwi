"use client";

// 홈: 인사 + 검색바 → 웰니스 코스 입구 → 테마 칩 → 관광지 → 웰니스 프로그램 → 웰니스 숙소
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowRight, Leaf, Search } from "lucide-react";
import { HomeWellnessRows } from "@/components/HomeWellnessRows";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { ThemeChips } from "@/components/ThemeChips";
import { BRAND } from "@/lib/brand";
import { buildQuery } from "@/lib/format";
import { findSpots, THEMES } from "@/lib/spots";

export default function HomePage() {
  const router = useRouter();
  // 임시 데이터의 앞쪽 6건 (3일차에 서버에서 받아 옵니다)
  const recommended = findSpots().slice(0, 6);

  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <h1 className="text-3xl font-extrabold md:text-4xl">{BRAND.greeting}</h1>
        <p className="text-sm text-muted">만든 사람: {BRAND.author}</p>
        <SearchBar onSearch={(q) => router.push(`/explore${buildQuery({ q })}`)} />
      </section>

      {/* 내 주제: 나에게 필요한 쉼 찾기 → 맞춤 코스 */}
      <Link
        href="/needs"
        className="flex items-center gap-4 rounded-card bg-linear-to-br from-indigo-700 to-fuchsia-700 p-5 text-white transition-opacity hover:opacity-95"
      >
        <Search size={32} className="shrink-0" aria-hidden="true" />
        <span className="flex-1">
          <span className="block text-xs font-semibold text-violet-100">몸 · 마음 · 관계 1분 점검</span>
          <span className="block text-lg font-bold">지금 나에게 필요한 쉼 찾기</span>
          <span className="block text-xs text-violet-100">혼자 하는 쉼 · 함께 하는 쉼, 정적 · 동적으로 추천해 드려요</span>
        </span>
        <ArrowRight size={22} aria-hidden="true" />
      </Link>

      <Link
        href="/course"
        className="flex items-center gap-4 rounded-card bg-linear-to-br from-emerald-700 to-teal-700 p-5 text-white transition-opacity hover:opacity-95"
      >
        <Leaf size={32} className="shrink-0" aria-hidden="true" />
        <span className="flex-1">
          <span className="block text-xs font-semibold text-emerald-100">제주 웰니스 체험 프로그램, 치유 관광</span>
          <span className="block text-lg font-bold">오늘 컨디션에 맞는 웰니스 코스 만들기</span>
        </span>
        <ArrowRight size={22} aria-hidden="true" />
      </Link>

      <section aria-label="테마" className="space-y-3">
        <h2 className="text-lg font-bold">테마로 찾기</h2>
        <ThemeChips themes={THEMES} onSelect={(theme) => router.push(`/explore${buildQuery({ theme })}`)} />
      </section>

      <section aria-label="지금 가기 좋은 곳" className="space-y-3">
        <h2 className="text-lg font-bold">지금 가기 좋은 관광지</h2>
        <div className="no-scrollbar -mx-4 flex snap-x gap-4 overflow-x-auto px-4 pb-2">
          {recommended.map((spot) => (
            <SpotCard key={spot.id} spot={spot} className="w-64 shrink-0 snap-start" />
          ))}
        </div>
      </section>

      {/* 내 주제: 웰니스 프로그램 · 웰니스 숙소 (서버에서 받아 옴) */}
      <HomeWellnessRows />
    </div>
  );
}

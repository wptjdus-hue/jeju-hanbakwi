"use client";

// 웰니스 숙소 카드 한 장. 숙소 종류 · 지역 · 평점 · 1박 가격 · 운영하는 웰니스 프로그램 수를 보여 줍니다.
import Link from "next/link";
import { BedDouble, Leaf, Star } from "lucide-react";
import { shortAddress } from "@/lib/i18n";
import type { WellnessStay } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { FavoriteButton } from "./FavoriteButton";
import { SpotImage } from "./SpotImage";
import { FALLBACK_TAGS } from "./WellnessCard";

/** 숙소 이름 · 종류 · 소개 · 편의시설을 지금 언어로 (번역이 없으면 한국어) */
export function useStayText(stay: Pick<WellnessStay, "source_id" | "title" | "stay_type" | "overview" | "amenities">) {
  const { content } = useI18n();
  const c = content("stays", stay.source_id);
  return {
    title: c?.title ?? stay.title,
    type: c?.sub ?? stay.stay_type,
    overview: c?.overview ?? stay.overview,
    amenities: c?.extra?.length === stay.amenities.length ? c.extra : stay.amenities,
  };
}

export function StayCard({ stay, className = "" }: { stay: WellnessStay; className?: string }) {
  const { t, price } = useI18n();
  const text = useStayText(stay);
  return (
    <article className={`relative overflow-hidden rounded-card border border-line bg-surface card-lift ${className}`}>
      <FavoriteButton kind="stay" id={stay.id} title={text.title} />
      <Link href={`/stays/${stay.id}`} className="block">
        <SpotImage imageUrl={stay.image_url} title={text.title} tags={FALLBACK_TAGS[stay.category] ?? []} className="aspect-4/3 w-full" />
        <div className="space-y-1.5 p-4">
          <div className="flex items-center gap-2 text-xs text-muted">
            <span className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill bg-accent/10 px-2.5 py-0.5 font-semibold text-accent-dark">
              <BedDouble size={12} aria-hidden="true" />
              {text.type}
            </span>
            <span className="truncate">{shortAddress(stay.address)}</span>
            {stay.rating !== null && (
              <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
                <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {stay.rating}
              </span>
            )}
          </div>
          <h3 className="font-bold">{text.title}</h3>
          <p className="line-clamp-1 text-sm text-muted">{text.overview}</p>
          <div className="flex items-center justify-between gap-2 pt-1 text-sm">
            <span className="inline-flex items-center gap-1 whitespace-nowrap text-secondary">
              <Leaf size={13} aria-hidden="true" />
              {t("common.program_count", { n: stay.program_ids.length })}
            </span>
            <span className="whitespace-nowrap">
              <span className="font-bold">{price(stay.price_per_night)}</span>
              {stay.price_per_night !== null && <span className="text-xs text-muted"> {t("common.per_night")}</span>}
            </span>
          </div>
        </div>
      </Link>
    </article>
  );
}

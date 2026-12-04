"use client";

// 관광지 카드 한 장. 홈·탐색에서 같이 씁니다.
import Link from "next/link";
import type { Spot } from "@/lib/types";
import { useI18n } from "./I18nProvider";
import { FavoriteButton } from "./FavoriteButton";
import { SpotImage } from "./SpotImage";

export function IndoorBadge({ indoor }: { indoor: boolean }) {
  const { t } = useI18n();
  return (
    <span className="rounded-pill bg-secondary/10 px-2.5 py-0.5 text-xs font-semibold text-secondary">
      {indoor ? t("spot.indoor") : t("spot.outdoor")}
    </span>
  );
}

/** 관광지 이름 · 한 줄 소개 · 소개를 지금 언어로 (번역이 없으면 한국어) */
export function useSpotText(spot: Pick<Spot, "id" | "title" | "one_liner" | "overview">) {
  const { content } = useI18n();
  const c = content("spots", spot.id);
  return { title: c?.title ?? spot.title, oneLiner: c?.overview ?? spot.one_liner, overview: c?.overview ?? spot.overview };
}

type Props = {
  spot: Spot;
  className?: string;
};

export function SpotCard({ spot, className = "" }: Props) {
  const { label } = useI18n();
  const text = useSpotText(spot);
  return (
    <article className={`relative card-lift overflow-hidden rounded-card border border-line bg-surface ${className}`}>
      <FavoriteButton kind="spot" id={spot.id} title={text.title} />
      <Link href={`/spots/${spot.id}`} className="block">
        <SpotImage imageUrl={spot.image_url} title={text.title} tags={spot.theme_tags} className="aspect-4/3 w-full" />
        <div className="space-y-1.5 p-4">
          <div className="flex items-center gap-2 text-xs text-muted">
            <span>{label("spot.category", spot.category)}</span>
            <span aria-hidden="true">·</span>
            <span>{label("spot.area", spot.area)}</span>
            <span className="ml-auto">
              <IndoorBadge indoor={spot.indoor} />
            </span>
          </div>
          <h3 className="font-bold">{text.title}</h3>
          <p className="line-clamp-1 text-sm text-muted">{text.oneLiner}</p>
        </div>
      </Link>
    </article>
  );
}

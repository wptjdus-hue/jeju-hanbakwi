// 웰니스 숙소 카드 한 장. 숙소 종류 · 지역 · 평점 · 1박 가격 · 운영하는 웰니스 프로그램 수를 보여 줍니다.
import Link from "next/link";
import { BedDouble, Leaf, Star } from "lucide-react";
import { formatWon, type WellnessStay } from "@/lib/wellness";
import { PartyBadge } from "./PartyBadge";
import { SpotImage } from "./SpotImage";
import { FALLBACK_TAGS } from "./WellnessCard";

export function StayCard({ stay, className = "" }: { stay: WellnessStay; className?: string }) {
  return (
    <article className={`overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md ${className}`}>
      <Link href={`/stays/${stay.id}`} className="block">
        <SpotImage imageUrl={stay.image_url} title={stay.title} tags={FALLBACK_TAGS[stay.category] ?? []} className="aspect-4/3 w-full" />
        <div className="space-y-1.5 p-4">
          <div className="flex items-center gap-2 text-xs text-muted">
            <span className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill bg-amber-50 px-2.5 py-0.5 font-semibold text-amber-800">
              <BedDouble size={12} aria-hidden="true" />
              {stay.stay_type}
            </span>
            <span className="truncate">{stay.address.replace("제주특별자치도 ", "")}</span>
            {stay.rating !== null && (
              <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
                <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {stay.rating}
              </span>
            )}
          </div>
          <h3 className="font-bold">{stay.title}</h3>
          <p className="line-clamp-2 text-sm text-muted">{stay.overview}</p>
          <PartyBadge party={stay.party} />
          <div className="flex items-center justify-between gap-2 pt-1 text-sm">
            <span className="inline-flex items-center gap-1 whitespace-nowrap text-secondary">
              <Leaf size={13} aria-hidden="true" />
              프로그램 {stay.program_ids.length}개
            </span>
            <span className="whitespace-nowrap">
              <span className="font-bold">{formatWon(stay.price_per_night)}</span>
              <span className="text-xs text-muted"> / 1박</span>
            </span>
          </div>
        </div>
      </Link>
    </article>
  );
}

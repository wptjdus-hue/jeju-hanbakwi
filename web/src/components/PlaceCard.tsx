// 웰니스 카페 · 식당 카드. 상세 화면 대신 구글 지도로 바로 엽니다.
import { Coffee, MapPin, Star, Users, UtensilsCrossed } from "lucide-react";
import { formatWon, mapsLink, type WellnessPlace } from "@/lib/wellness";
import { PartyBadge } from "./PartyBadge";
import { SpotImage } from "./SpotImage";
import { FALLBACK_TAGS } from "./WellnessCard";

export function PlaceCard({ place, className = "" }: { place: WellnessPlace; className?: string }) {
  const map = mapsLink(place);
  const KindIcon = place.kind === "cafe" ? Coffee : UtensilsCrossed;
  const body = (
    <>
      <SpotImage imageUrl={place.image_url} title={place.title} tags={FALLBACK_TAGS[place.category] ?? []} className="aspect-4/3 w-full" />
      <div className="space-y-1.5 p-4">
        <div className="flex items-center gap-2 text-xs text-muted">
          <span
            className={`inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill px-2.5 py-0.5 font-semibold ${
              place.kind === "cafe" ? "bg-rose-50 text-rose-700" : "bg-lime-50 text-lime-800"
            }`}
          >
            <KindIcon size={12} aria-hidden="true" />
            {place.kind_label}
          </span>
          <span className="truncate">{place.address.replace("제주특별자치도 ", "")}</span>
          {place.rating !== null && (
            <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
              <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
              {place.rating}
            </span>
          )}
        </div>
        <h3 className="font-bold">{place.title}</h3>
        <p className="line-clamp-1 text-sm font-medium text-ink">{place.menu}</p>
        <p className="line-clamp-2 text-sm text-muted">{place.overview}</p>
        <div className="flex items-center justify-between gap-2 pt-1 text-sm">
          <PartyBadge party={place.party} />
          <span className="whitespace-nowrap">
            <span className="font-bold">{formatWon(place.avg_price)}</span>
            <span className="text-xs text-muted"> / 1인</span>
          </span>
        </div>
        {place.group_note && (
          <p className="flex items-center gap-1 text-xs text-muted">
            <Users size={12} aria-hidden="true" />
            {place.group_note}
          </p>
        )}
        {map && (
          <p className="flex items-center gap-1 pt-1 text-xs font-semibold text-secondary">
            <MapPin size={12} aria-hidden="true" />
            지도에서 보기
          </p>
        )}
      </div>
    </>
  );

  const box = `block overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md ${className}`;
  return map ? (
    <a href={map} target="_blank" rel="noreferrer" className={box} aria-label={`${place.title} 지도에서 보기`}>
      {body}
    </a>
  ) : (
    <article className={box}>{body}</article>
  );
}

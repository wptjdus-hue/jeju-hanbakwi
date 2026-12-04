"use client";

// 뷰티 · 스파 카드 (온천·스파 · 스파 숙소). 상세 화면 대신 구글 지도로 바로 엽니다 (카페 · 식당 카드와 같은 방식).
import { BedDouble, Clock, MapPin, Sparkles, Star, Waves } from "lucide-react";
import type { WellnessBeauty } from "@/lib/beauty";
import { shortAddress } from "@/lib/i18n";
import { mapsLink } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { FavoriteButton } from "./FavoriteButton";
import { SpotImage } from "./SpotImage";
import { FALLBACK_TAGS } from "./WellnessCard";

const KIND_ICON = { spa: Waves, stay: BedDouble } as const;

export function BeautyCard({ shop, className = "" }: { shop: WellnessBeauty; className?: string }) {
  const { t, price, content, duration } = useI18n();
  const c = content("beauty", shop.source_id);
  const title = c?.title ?? shop.title;
  const menu = c?.sub ?? shop.menu;
  const map = mapsLink(shop);
  const KindIcon = KIND_ICON[shop.kind] ?? Sparkles;

  const body = (
    <>
      <SpotImage imageUrl={shop.image_url} title={title} tags={FALLBACK_TAGS[shop.category] ?? []} className="aspect-4/3 w-full" />
      <div className="space-y-1.5 p-4">
        <div className="flex items-center gap-2 text-xs text-muted">
          <span className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill bg-plum/10 px-2.5 py-0.5 font-semibold text-plum">
            <KindIcon size={12} aria-hidden="true" />
            {t(`bkind.${shop.kind}`)}
          </span>
          <span className="truncate">{shortAddress(shop.address)}</span>
          {shop.rating !== null && (
            <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
              <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
              {shop.rating}
            </span>
          )}
        </div>
        <h3 className="font-bold">{title}</h3>
        <p className="line-clamp-1 text-sm text-muted">{menu}</p>
        <div className="flex items-center justify-between gap-2 pt-1 text-sm">
          {/* 실제 데이터는 관리 시간 · 요금이 없어, 시간은 빼고 요금은 '현장 확인'으로 */}
          {shop.duration ? (
            <span className="inline-flex items-center gap-1 text-muted">
              <Clock size={13} aria-hidden="true" />
              {duration(shop.duration)}
            </span>
          ) : (
            <span />
          )}
          <span className="whitespace-nowrap">
            <span className="font-bold">{price(shop.price)}</span>
            {shop.price !== null && <span className="text-xs text-muted"> {t("common.per_person")}</span>}
          </span>
        </div>
        {map && (
          <p className="flex items-center gap-1 pt-0.5 text-xs font-semibold text-secondary">
            <MapPin size={12} aria-hidden="true" />
            {t("common.map")}
          </p>
        )}
      </div>
    </>
  );

  const box = `relative overflow-hidden rounded-card border border-line bg-surface ${map ? "card-lift" : ""} ${className}`;
  return (
    <article className={box}>
      {map ? (
        <a href={map} target="_blank" rel="noreferrer" className="block" aria-label={`${title} — ${t("common.map")}`}>
          {body}
        </a>
      ) : (
        body
      )}
      <FavoriteButton kind="beauty" id={shop.source_id} title={title} />
    </article>
  );
}

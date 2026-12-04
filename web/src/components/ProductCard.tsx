"use client";

// 집에서 이어 가는 웰니스 제품 카드. 종류 · 효과 · 쓰는 방법 · 가격을 보여 줍니다. 실제 제품은 판매 업체와 공식몰 링크도 (결제는 공식몰에서)
import { ExternalLink, Home, Sparkles, Star } from "lucide-react";
import { safeMallUrl, type WellnessProduct } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { AddToCartButton } from "./AddToCartButton";
import { SpotImage } from "./SpotImage";

export function ProductCard({ product, reason, className = "" }: { product: WellnessProduct; reason?: string; className?: string }) {
  const { t, price, content } = useI18n();
  const c = content("products", product.source_id);
  const title = c?.title ?? product.title;
  const howTo = c?.sub ?? product.how_to;
  const overview = c?.overview ?? product.overview;
  const buyUrl = safeMallUrl(product.buy_url);

  return (
    <article className={`overflow-hidden rounded-card border border-line bg-surface ${className}`}>
      {buyUrl ? (
        <a href={buyUrl} target="_blank" rel="noopener noreferrer" aria-label={`${title} — ${t("products.buy")}`} className="block">
          <SpotImage imageUrl={product.image_url} title={title} tags={[]} className="aspect-4/3 w-full" />
        </a>
      ) : (
        <SpotImage imageUrl={product.image_url} title={title} tags={[]} className="aspect-4/3 w-full" />
      )}
      <div className="space-y-1.5 p-4">
        <div className="flex items-center gap-2 text-xs text-muted">
          <span className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill bg-plum/10 px-2.5 py-0.5 font-semibold text-plum">
            <Home size={12} aria-hidden="true" />
            {t(`pkind.${product.kind}`)}
          </span>
          {product.rating !== null && (
            <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
              <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
              {product.rating}
            </span>
          )}
        </div>
        <h3 className="font-bold">
          {buyUrl ? (
            <a href={buyUrl} target="_blank" rel="noopener noreferrer" className="hover:underline">
              {title}
            </a>
          ) : (
            title
          )}
        </h3>
        {product.brand && <p className="text-xs text-muted">{product.brand}</p>}
        {reason && <p className="text-sm text-plum">💜 {reason}</p>}
        <p className="line-clamp-1 text-sm text-muted">{overview}</p>
        <p className="flex items-start gap-1 text-xs text-muted">
          <Sparkles size={12} className="mt-0.5 shrink-0" aria-hidden="true" />
          <span>
            <b className="font-semibold text-ink">{t("products.how_to")}</b> · {howTo}
          </span>
        </p>
        {buyUrl && (
          <p className="flex flex-wrap items-center gap-x-2 text-xs text-muted">
            <a href={buyUrl} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1 font-semibold text-secondary underline-offset-2 hover:underline">
              {t("products.buy")}
              <ExternalLink size={12} aria-hidden="true" />
            </a>
            {product.checked_at && <span>{t("products.checked", { date: product.checked_at })}</span>}
          </p>
        )}
        <div className="flex items-center justify-between gap-2 pt-1">
          <AddToCartButton id={product.source_id} title={title} />
          <span className="font-bold">{price(product.price)}</span>
        </div>
      </div>
    </article>
  );
}

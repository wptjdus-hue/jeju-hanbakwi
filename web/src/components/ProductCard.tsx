"use client";

// 집에서 이어 가는 웰니스 제품 카드. 종류 · 효과 · 쓰는 방법 · 가격을 보여 줍니다. (학습용 샘플 · 구매 링크 없음)
import { Home, Sparkles, Star } from "lucide-react";
import type { WellnessProduct } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { SpotImage } from "./SpotImage";

export function ProductCard({ product, reason, className = "" }: { product: WellnessProduct; reason?: string; className?: string }) {
  const { t, label, price, content } = useI18n();
  const c = content("products", product.source_id);
  const title = c?.title ?? product.title;
  const howTo = c?.sub ?? product.how_to;
  const overview = c?.overview ?? product.overview;

  return (
    <article className={`overflow-hidden rounded-card border border-line bg-surface ${className}`}>
      <SpotImage imageUrl={product.image_url} title={title} tags={[]} className="aspect-4/3 w-full" />
      <div className="space-y-1.5 p-4">
        <div className="flex items-center gap-2 text-xs text-muted">
          <span className="inline-flex shrink-0 items-center gap-1 whitespace-nowrap rounded-pill bg-fuchsia-50 px-2.5 py-0.5 font-semibold text-fuchsia-800">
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
        <h3 className="font-bold">{title}</h3>
        {reason && <p className="text-sm text-fuchsia-800">💜 {reason}</p>}
        <p className="line-clamp-2 text-sm text-muted">{overview}</p>
        <ul className="flex flex-wrap gap-1" aria-label="benefits">
          {product.benefits.map((b) => (
            <li key={b} className="rounded-pill bg-sand px-2 py-0.5 text-xs text-ink">
              #{label("benefit", b)}
            </li>
          ))}
        </ul>
        <p className="flex items-start gap-1 text-xs text-muted">
          <Sparkles size={12} className="mt-0.5 shrink-0" aria-hidden="true" />
          <span>
            <b className="font-semibold text-ink">{t("products.how_to")}</b> · {howTo}
          </span>
        </p>
        <p className="pt-1 text-right font-bold">{price(product.price)}</p>
      </div>
    </article>
  );
}

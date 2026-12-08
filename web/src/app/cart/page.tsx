"use client";

// 장바구니: 담아 둔 제품을 수량과 함께 모아 보여 줍니다. 결제는 없고, 담은 것은 이 기기에만 있습니다.
// 담은 제품의 이름 · 가격은 서버에서 제품 목록을 받아 맞춰 봅니다.
import { useEffect, useState } from "react";
import Link from "next/link";
import { Minus, Plus, Trash2 } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { SpotImage } from "@/components/SpotImage";
import { Empty, Loading } from "@/components/States";
import { useCart } from "@/hooks/useCart";
import { errorMessage, listProducts } from "@/lib/api";
import { MAX_QTY, cartTotal } from "@/lib/cart";
import { safeMallUrl, type WellnessProduct } from "@/lib/wellness";

type State = { items?: WellnessProduct[]; error?: unknown };

export default function CartPage() {
  const { t, price, content } = useI18n();
  const { cart, change, loading, account } = useCart();
  const [state, setState] = useState<State | null>(null);
  const ids = Object.keys(cart);
  const hasAny = ids.length > 0;

  // 담은 것이 하나라도 있을 때만 서버에서 목록을 받습니다 (한 번만)
  useEffect(() => {
    if (!hasAny || state) return;
    let alive = true;
    listProducts({ limit: 50 }) // 담은 제품을 id 로 찾으려고 최대치(50)를 한 번에
      .then((l) => alive && setState({ items: l.items }))
      .catch((e) => alive && setState({ error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [hasAny, state]);

  const head = (
    <div className="space-y-1">
      <h1 className="title-page">{t("cart.title")}</h1>
      <p className="text-xs text-muted">{t(account ? "cart.note_account" : "cart.note")}</p>
    </div>
  );

  if (loading) {
    return (
      <div className="space-y-6">
        {head}
        <Loading text={t("auth.syncing")} />
      </div>
    );
  }
  if (!hasAny) {
    return (
      <div className="space-y-6">
        {head}
        <Empty title={t("cart.empty")} hint={t("cart.empty_hint")} />
        <Link href="/products" className="block text-center text-sm font-semibold text-secondary hover:underline">
          {t("cart.go_products")}
        </Link>
      </div>
    );
  }
  if (!state) {
    return (
      <div className="space-y-6">
        {head}
        <Loading />
      </div>
    );
  }
  const items = state.items;
  if (!items) {
    return (
      <div className="space-y-6">
        {head}
        <Empty title={t("cart.load_failed")} hint={errorMessage(state.error, t)} />
      </div>
    );
  }

  // 담은 순서는 저장된 순서 그대로. 목록에 없는 제품(이제 판매하지 않는 것)은 따로 세어 알려 줍니다
  const lines = ids.flatMap((id) => {
    const product = items.find((p) => p.source_id === id);
    return product ? [{ product, qty: cart[id] }] : [];
  });
  const gone = ids.length - lines.length;
  const { total, unknown } = cartTotal(lines.map((l) => ({ price: l.product.price, qty: l.qty })));
  const round = "flex h-8 w-8 items-center justify-center rounded-full border border-line hover:bg-sand";

  return (
    <div className="space-y-6">
      {head}
      <ul className="space-y-3">
        {lines.map(({ product, qty }) => {
          const title = content("products", product.source_id)?.title ?? product.title;
          const buyUrl = safeMallUrl(product.buy_url);
          return (
            <li key={product.source_id} className="flex items-center gap-3 rounded-card border border-line bg-surface p-3">
              <SpotImage imageUrl={product.image_url} title={title} tags={[]} className="h-20 w-20 shrink-0 rounded-lg" />
              <div className="min-w-0 flex-1">
                <p className="truncate font-bold">{title}</p>
                <p className="text-sm text-muted">{price(product.price)}</p>
                {buyUrl && (
                  <a href={buyUrl} target="_blank" rel="noopener noreferrer" className="text-xs font-semibold text-secondary hover:underline">
                    {t("products.buy")}
                  </a>
                )}
              </div>
              <div className="flex items-center gap-1">
                <button type="button" aria-label={t("cart.less")} onClick={() => change(product.source_id, qty - 1)} className={round}>
                  <Minus size={14} aria-hidden="true" />
                </button>
                <span className="w-7 text-center font-semibold" aria-live="polite">
                  {qty}
                </span>
                <button type="button" aria-label={t("cart.more")} disabled={qty >= MAX_QTY} onClick={() => change(product.source_id, qty + 1)} className={`${round} disabled:opacity-40`}>
                  <Plus size={14} aria-hidden="true" />
                </button>
                <button
                  type="button"
                  aria-label={`${title} — ${t("cart.remove")}`}
                  onClick={() => change(product.source_id, 0)}
                  className="ml-1 flex h-8 w-8 items-center justify-center rounded-full text-muted hover:bg-sand"
                >
                  <Trash2 size={15} aria-hidden="true" />
                </button>
              </div>
            </li>
          );
        })}
      </ul>
      {gone > 0 && <p className="text-sm text-muted">{t("cart.gone", { n: gone })}</p>}
      <div className="rounded-card border border-line bg-surface p-4">
        <p className="flex items-baseline justify-between">
          <span className="text-muted">{t("cart.total")}</span>
          <span className="text-2xl font-extrabold">{price(total)}</span>
        </p>
        {unknown > 0 && <p className="mt-1 text-xs text-muted">{t("cart.unknown", { n: unknown })}</p>}
        <p className="mt-2 text-xs text-muted">{t("cart.no_checkout")}</p>
      </div>
    </div>
  );
}

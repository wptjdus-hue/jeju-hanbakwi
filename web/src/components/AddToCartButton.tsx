"use client";

// 제품 카드의 '담기' 버튼. 이미 담았으면 담은 개수를 함께 보여 줍니다.
import { ShoppingBasket } from "lucide-react";
import { useCart } from "@/hooks/useCart";
import { useI18n } from "./I18nProvider";

export function AddToCartButton({ id, title }: { id: string; title: string }) {
  const { t } = useI18n();
  const { cart, add } = useCart();
  const qty = cart[id] ?? 0;
  return (
    <button
      type="button"
      onClick={() => add(id)}
      aria-label={`${title} — ${t("cart.add")}`}
      className="inline-flex items-center gap-1.5 rounded-pill border border-line bg-surface px-3 py-1.5 text-sm font-semibold text-primary transition-colors hover:bg-sand"
    >
      <ShoppingBasket size={15} aria-hidden="true" />
      {t("cart.add")}
      {qty > 0 && <span className="rounded-pill bg-primary px-1.5 text-xs text-white">{qty}</span>}
    </button>
  );
}

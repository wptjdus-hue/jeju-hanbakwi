"use client";

// 하트 버튼: 누르면 찜 · 찜 해제. 카드 사진 위(overlay)나 상세 머리(inline)에 둡니다.
import { Heart } from "lucide-react";
import { useFavorites } from "@/hooks/useFavorites";
import type { FavoriteKind } from "@/lib/favorites";
import { useI18n } from "./I18nProvider";

type Props = { kind: FavoriteKind; id: string | number; title: string; variant?: "overlay" | "inline" };

export function FavoriteButton({ kind, id, title, variant = "overlay" }: Props) {
  const { t } = useI18n();
  const { isFavorite, toggle } = useFavorites();
  const on = isFavorite(kind, id);
  const label = `${title} — ${t(on ? "fav.remove" : "fav.add")}`;
  const place = variant === "overlay" ? "absolute right-3 top-3 z-10 h-9 w-9 shadow-sm" : "h-10 w-10";
  return (
    <button
      type="button"
      aria-pressed={on}
      aria-label={label}
      title={t(on ? "fav.remove" : "fav.add")}
      onClick={() => toggle(kind, id)}
      className={`${place} inline-flex shrink-0 items-center justify-center rounded-full border border-line bg-surface/90 backdrop-blur transition-transform hover:scale-110 active:scale-95`}
    >
      <Heart size={18} aria-hidden="true" className={on ? "fill-rose-500 text-rose-500" : "text-muted"} />
    </button>
  );
}

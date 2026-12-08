"use client";

// 효과음 켜기 · 끄기 (귤 까기 · 숨 고르기가 같은 스위치를 씁니다)
import { Volume2, VolumeX } from "lucide-react";
import { useEffectSound } from "@/hooks/useEffectSound";
import { useI18n } from "../I18nProvider";

export function EffectToggle() {
  const { t } = useI18n();
  const { enabled, toggle } = useEffectSound();
  const Icon = enabled ? Volume2 : VolumeX;
  return (
    <button
      type="button"
      aria-pressed={enabled}
      onClick={toggle}
      className="inline-flex items-center gap-1 rounded-pill px-3 py-1 text-xs font-semibold text-muted hover:bg-sand"
    >
      <Icon size={14} aria-hidden="true" />
      {t(enabled ? "rest.sfx.on" : "rest.sfx.off")}
    </button>
  );
}

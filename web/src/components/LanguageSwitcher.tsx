"use client";

// 오른쪽 위 언어 고르기: 한국어 · English · 简体中文 · 日本語
import { Globe } from "lucide-react";
import { isLang, LANGS } from "@/lib/i18n";
import { useI18n } from "./I18nProvider";

export function LanguageSwitcher() {
  const { lang, setLang, t } = useI18n();
  return (
    <label className="inline-flex items-center gap-1 rounded-pill border border-line bg-surface py-1 pl-2.5 pr-1 text-sm">
      <Globe size={15} className="text-muted" aria-hidden="true" />
      <span className="sr-only">{t("lang.label")}</span>
      <select
        value={lang}
        onChange={(e) => isLang(e.target.value) && setLang(e.target.value)}
        className="cursor-pointer bg-transparent py-0.5 pr-1 font-semibold outline-none"
        aria-label={t("lang.label")}
      >
        {LANGS.map((l) => (
          <option key={l.id} value={l.id}>
            {l.label}
          </option>
        ))}
      </select>
    </label>
  );
}

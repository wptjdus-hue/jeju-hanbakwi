"use client";

// 상세 화면의 '가기 전에 볼 것': 주소 · 전화 · 운영 시간 · 공식 홈페이지.
// 실제 데이터(한국관광공사)는 전화번호가 진짜라 '(샘플 번호)' 표시를 빼고, 홈페이지는 http(s) 주소만 링크로 씁니다.
import { Clock, Globe, MapPin, Phone } from "lucide-react";
import { useI18n } from "./I18nProvider";
import { isRealData, safeHomepage } from "@/lib/wellness";

type Visit = { source_id: string; address: string; tel: string; hours?: string; homepage?: string | null };

export function VisitInfo({ item }: { item: Visit }) {
  const { t } = useI18n();
  const homepage = safeHomepage(item.homepage);
  return (
    <div className="space-y-2 text-sm text-muted">
      <p className="flex items-start gap-2">
        <MapPin size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
        {item.address}
      </p>
      {item.tel && (
        <p className="flex items-center gap-2">
          <Phone size={16} className="shrink-0" aria-hidden="true" />
          {item.tel} {!isRealData(item) && <span className="text-xs">{t("common.sample_tel")}</span>}
        </p>
      )}
      {item.hours && (
        <p className="flex items-start gap-2 whitespace-pre-line">
          <Clock size={16} className="mt-0.5 shrink-0" aria-label={t("common.hours")} />
          {item.hours}
        </p>
      )}
      {homepage && (
        <p className="flex items-center gap-2">
          <Globe size={16} className="shrink-0" aria-hidden="true" />
          <a href={homepage} target="_blank" rel="noopener noreferrer" className="font-semibold text-secondary hover:underline">
            {t("common.homepage")}
          </a>
        </p>
      )}
    </div>
  );
}

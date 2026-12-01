"use client";

// 제주 웰니스 지도 (크게 보기)
import { useI18n } from "@/components/I18nProvider";
import { MapExplorer } from "@/components/MapExplorer";

export default function MapPage() {
  const { t } = useI18n();
  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-extrabold md:text-3xl">{t("map.page_title")}</h1>
      <MapExplorer heightClass="h-[70vh] min-h-96" />
    </div>
  );
}

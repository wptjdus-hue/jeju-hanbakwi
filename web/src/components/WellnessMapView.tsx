"use client";

// 지도 컴포넌트를 "브라우저에서만" 불러오는 얇은 껍데기. (Leaflet 은 서버에서 실행하면 오류가 납니다)
import dynamic from "next/dynamic";
import { useI18n } from "./I18nProvider";

function MapLoading() {
  const { t } = useI18n();
  return (
    <div role="status" className="flex h-full min-h-48 items-center justify-center rounded-card bg-sand text-sm text-muted">
      {t("map.loading")}
    </div>
  );
}

export const WellnessMapView = dynamic(() => import("./WellnessMap"), { ssr: false, loading: () => <MapLoading /> });

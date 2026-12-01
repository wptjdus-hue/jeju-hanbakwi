"use client";

// 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 WellnessMapView 를 통해 불러옵니다. (main 브랜치 SpotMap 과 같은 방식)
// 종류마다 색과 그림이 다른 핀을 CSS 로 그립니다 — Leaflet 기본 핀 이미지는 번들러에서 경로가 깨지기 쉽습니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import Link from "next/link";
import { useEffect, useMemo } from "react";
import { MapContainer, Marker, Popup, TileLayer, useMap } from "react-leaflet";
import { PIN_STYLE, type MapKind, type MapPoint } from "@/lib/mapPoints";
import { useI18n } from "./I18nProvider";

const JEJU_CENTER: [number, number] = [33.38, 126.55]; // 제주도 가운데(한라산 부근)

const ICONS = Object.fromEntries(
  (Object.keys(PIN_STYLE) as MapKind[]).map((kind) => {
    const { color, emoji } = PIN_STYLE[kind];
    return [
      kind,
      L.divIcon({
        className: "", // Leaflet 기본 클래스(흰 네모)를 없앱니다
        html: `<div style="width:30px;height:30px;border-radius:9999px;background:${color};border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.35);display:flex;align-items:center;justify-content:center;font-size:15px;line-height:1">${emoji}</div>`,
        iconSize: [30, 30],
        iconAnchor: [15, 15],
        popupAnchor: [0, -14],
      }),
    ];
  }),
) as Record<MapKind, L.DivIcon>;

// 핀이 바뀌면 전부 보이도록 지도 범위를 맞춥니다.
function FitBounds({ points }: { points: MapPoint[] }) {
  const map = useMap();
  useEffect(() => {
    if (points.length > 1) {
      map.fitBounds(points.map((p) => [p.lat, p.lng] as [number, number]), { padding: [30, 30], maxZoom: 12 });
    } else if (points.length === 1) {
      map.setView([points[0].lat, points[0].lng], 13);
    }
  }, [map, points]);
  return null;
}

export default function WellnessMap({ points, className = "" }: { points: MapPoint[]; className?: string }) {
  const { t, lang } = useI18n();
  // 같은 배열이면 FitBounds 가 다시 돌지 않도록 묶어 둡니다.
  const stable = useMemo(() => points, [points]);

  return (
    <MapContainer center={JEJU_CENTER} zoom={10} scrollWheelZoom={false} className={`z-0 ${className}`}>
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      <FitBounds points={stable} />
      {stable.map((p) => (
        // key 에 언어를 넣는 까닭: Leaflet 은 핀을 만들 때 title(마우스를 올리면 뜨는 이름)을 고정하므로,
        // 언어가 바뀌면 핀을 새로 만들어 이름도 바뀌게 합니다.
        <Marker key={`${p.key}-${lang}`} position={[p.lat, p.lng]} icon={ICONS[p.kind]} title={p.title}>
          <Popup>
            <span className="text-xs font-semibold" style={{ color: PIN_STYLE[p.kind].color }}>
              {t(`map.layer.${p.kind}`)}
            </span>
            <br />
            <strong>{p.title}</strong>
            <br />
            {p.external ? (
              <a href={p.href} target="_blank" rel="noreferrer" className="text-secondary underline">
                {t("common.google_map")}
              </a>
            ) : (
              <Link href={p.href} className="text-secondary underline">
                {t("map.detail")}
              </Link>
            )}
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}

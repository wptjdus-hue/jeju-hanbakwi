"use client";

// 지도로 보기: 웰니스 프로그램 · 숙소 · 카페/식당 · 관광지를 한 지도에. 종류 칩으로 켜고 끕니다.
// 홈(작게, '크게 보기' 링크)과 /map(크게)에서 함께 씁니다.
// 서버에서 못 받아 온 종류가 있어도, 받아 온 것(그리고 관광지 임시 데이터)은 그대로 보여 줍니다.
import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { Maximize2 } from "lucide-react";
import { getCare, listBeauty, listPlaces, listStays, listWellness } from "@/lib/api";
import { countByKind, DEFAULT_SHOWN, filterPoints, MAP_KINDS, PIN_STYLE, toMapPoints, type MapKind, type MapSource } from "@/lib/mapPoints";
import { SPOTS } from "@/lib/spots";
import { useI18n } from "./I18nProvider";
import { WellnessMapView } from "./WellnessMapView";

type Props = { heightClass?: string; showFullLink?: boolean };

export function MapExplorer({ heightClass = "h-96", showFullLink = false }: Props) {
  const { t, content } = useI18n();
  const [source, setSource] = useState<MapSource>({ spots: SPOTS });
  const [failed, setFailed] = useState(false);
  const [shown, setShown] = useState<MapKind[]>(DEFAULT_SHOWN);

  useEffect(() => {
    let alive = true;
    // 따로 받아, 하나가 실패해도 나머지는 지도에 올립니다.
    Promise.allSettled([listWellness(), listStays(), listPlaces(), getCare(), listBeauty()]).then(([programs, stays, places, care, beauty]) => {
      if (!alive) return;
      setSource({
        spots: SPOTS,
        programs: programs.status === "fulfilled" ? programs.value.items : [],
        stays: stays.status === "fulfilled" ? stays.value.items : [],
        places: places.status === "fulfilled" ? places.value.items : [],
        care: care.status === "fulfilled" ? care.value.centers : [],
        beauty: beauty.status === "fulfilled" ? beauty.value.items : [],
      });
      setFailed([programs, stays, places, care, beauty].some((r) => r.status === "rejected"));
    });
    return () => {
      alive = false;
    };
  }, []);

  // 핀 이름은 지금 언어로 (데이터 번역이 없으면 한국어)
  const all = useMemo(
    () =>
      toMapPoints(source, (kind, item) => {
        const kindKey = { program: "programs", stay: "stays", place: "places", beauty: "beauty", spot: "spots", care: "care" } as const;
        return content(kindKey[kind], item.source_id ?? item.id)?.title ?? item.title;
      }),
    [source, content],
  );
  const counts = useMemo(() => countByKind(all), [all]);
  const points = useMemo(() => filterPoints(all, shown), [all, shown]);

  function toggle(kind: MapKind) {
    setShown((prev) => (prev.includes(kind) ? prev.filter((k) => k !== kind) : [...prev, kind]));
  }

  return (
    <section aria-label={t("map.title")} className="space-y-3">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h2 className="title-section">{t("map.title")}</h2>
          <p className="text-sm text-muted">{t("map.sub")}</p>
        </div>
        {showFullLink && (
          <Link href="/map" className="inline-flex items-center gap-1 text-sm font-semibold text-secondary hover:underline">
            <Maximize2 size={15} aria-hidden="true" />
            {t("map.open_full")}
          </Link>
        )}
      </div>

      <div className="flex flex-wrap gap-2" role="group" aria-label={t("map.title")}>
        {MAP_KINDS.map((kind) => {
          const on = shown.includes(kind);
          const { color, emoji } = PIN_STYLE[kind];
          return (
            <button
              key={kind}
              type="button"
              aria-pressed={on}
              onClick={() => toggle(kind)}
              className={`inline-flex items-center gap-1.5 rounded-pill border px-3 py-1.5 text-sm font-medium transition-colors ${
                on ? "text-white" : "border-line bg-surface text-muted line-through"
              }`}
              style={on ? { background: color, borderColor: color } : undefined}
            >
              <span aria-hidden="true">{emoji}</span>
              {t(`map.layer.${kind}`)}
              <span className="text-xs opacity-80">{t("map.count", { n: counts[kind] })}</span>
            </button>
          );
        })}
      </div>

      <div className={`overflow-hidden rounded-card border border-line ${heightClass}`}>
        <WellnessMapView points={points} className="h-full w-full" />
      </div>
      <p className="text-xs text-muted">
        {t("map.hint")}
        {failed && ` ${t("map.partial")}`}
      </p>
    </section>
  );
}

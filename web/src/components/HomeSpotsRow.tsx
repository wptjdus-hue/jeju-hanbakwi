"use client";

// 홈의 '지금 가기 좋은 관광지' 줄: 서버(GET /spots)에서 받아 옵니다.
// 서버가 꺼져 있어도 홈의 다른 부분은 그대로 보이도록, 이 줄만 따로 불러오고 따로 실패합니다.
import { useEffect, useState } from "react";
import { errorMessage, listSpots } from "@/lib/api";
import type { Spot } from "@/lib/types";
import { useI18n } from "./I18nProvider";
import { SpotCard } from "./SpotCard";

const LIMIT = 6;

type State = { spots?: Spot[]; error?: unknown };

export function HomeSpotsRow() {
  const { t } = useI18n();
  const [state, setState] = useState<State | null>(null); // null = 불러오는 중

  useEffect(() => {
    let alive = true; // 화면을 떠난 뒤 늦게 온 응답으로 상태를 바꾸지 않게
    listSpots({ size: LIMIT })
      .then((list) => alive && setState({ spots: list.items.slice(0, LIMIT) }))
      .catch((error) => alive && setState({ error: error ?? new Error() }));
    return () => {
      alive = false;
    };
  }, []);

  return (
    <section aria-label={t("home.spots")} className="space-y-3">
      <h2 className="text-lg font-bold">{t("home.spots")}</h2>
      {state === null ? (
        <div className="no-scrollbar -mx-4 flex gap-4 overflow-hidden px-4 pb-2" aria-hidden="true">
          {[0, 1, 2, 3].map((i) => (
            <div key={i} className="h-72 w-64 shrink-0 animate-pulse rounded-card bg-line/60" />
          ))}
        </div>
      ) : state.error ? (
        <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{errorMessage(state.error, t)}</p>
      ) : state.spots?.length ? (
        <div className="no-scrollbar -mx-4 flex snap-x gap-4 overflow-x-auto px-4 pb-2">
          {state.spots.map((spot) => (
            <SpotCard key={spot.id} spot={spot} className="w-64 shrink-0 snap-start" />
          ))}
        </div>
      ) : (
        <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{t("home.row_empty")}</p>
      )}
    </section>
  );
}

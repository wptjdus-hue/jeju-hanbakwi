// 찜한 곳으로 하루 일정 만들기 — 화면 없이 시험할 수 있는 계산만 모았습니다. (앱: app/lib/route.dart 와 같은 규칙)
// AI 를 쓰지 않습니다: 처음 찜한 곳에서 시작해 가장 가까운 곳으로 이어 갑니다(가까운 이웃 순서).

import type { FavoriteKind } from "./favorites";

/** 일정에 넣을 한 곳. 좌표가 없으면 순서를 정할 수 없어 따로 알려 줍니다 */
export type RouteInput = {
  key: string; // favKey 와 같은 글자 (예: "stay:3")
  kind: FavoriteKind;
  title: string;
  lat: number | null;
  lng: number | null;
  price: number | null; // 프로그램 · 뷰티 가격 / 카페 · 식당 평균 / 숙소는 1박 요금. 모르면 null
};

export type RouteStop = RouteInput & { order: number; moveKm: number };

export type RoutePlan = {
  stops: RouteStop[];
  noCoords: RouteInput[]; // 위치를 몰라 순서에서 뺀 곳
  totalKm: number;
  totalPrice: number; // 숙소를 뺀 합계(모르는 곳은 빠짐)
  priceUnknown: number; // 요금을 몰라 합계에서 빠진 곳 수 (숙소 제외)
  stayPerNight: number[]; // 숙소 1박 요금들 (모르는 숙소는 빠짐)
};

/** 두 점 사이 직선거리(km), 소수 첫째 자리까지 */
export function distanceKm(a: { lat: number; lng: number }, b: { lat: number; lng: number }): number {
  const rad = (d: number) => (d * Math.PI) / 180;
  const h =
    Math.sin(rad(b.lat - a.lat) / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(rad(b.lng - a.lng) / 2) ** 2;
  return Math.round(2 * 6371 * Math.asin(Math.sqrt(h)) * 10) / 10;
}

const hasCoords = (x: RouteInput): x is RouteInput & { lat: number; lng: number } => x.lat !== null && x.lng !== null;

/** 찜한 순서의 목록 → 가까운 순서로 이은 일정 */
export function planRoute(items: RouteInput[]): RoutePlan {
  const located = items.filter(hasCoords);
  const noCoords = items.filter((x) => !hasCoords(x));

  const remaining = [...located];
  const stops: RouteStop[] = [];
  let totalKm = 0;
  while (remaining.length > 0) {
    const prev = stops[stops.length - 1];
    let best = 0;
    if (prev) {
      // 가장 가까운 곳 (같으면 먼저 찜한 곳)
      let bestKm = Infinity;
      remaining.forEach((x, i) => {
        const km = distanceKm({ lat: prev.lat as number, lng: prev.lng as number }, x);
        if (km < bestKm) {
          bestKm = km;
          best = i;
        }
      });
    }
    const [next] = remaining.splice(best, 1);
    const moveKm = prev ? distanceKm({ lat: prev.lat as number, lng: prev.lng as number }, next) : 0;
    totalKm += moveKm;
    stops.push({ ...next, order: stops.length + 1, moveKm });
  }

  const all = [...located, ...noCoords];
  const notStay = all.filter((x) => x.kind !== "stay");
  return {
    stops,
    noCoords,
    totalKm: Math.round(totalKm * 10) / 10,
    totalPrice: notStay.reduce((sum, x) => sum + (x.price ?? 0), 0),
    priceUnknown: notStay.filter((x) => x.price === null).length,
    stayPerNight: all.filter((x) => x.kind === "stay" && x.price !== null).map((x) => x.price as number),
  };
}

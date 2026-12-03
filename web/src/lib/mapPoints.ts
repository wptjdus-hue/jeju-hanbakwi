// 지도에 그릴 핀 만들기. 프로그램 · 숙소 · 카페/식당 · 관광지를 한 모양(MapPoint)으로 모읍니다.
// 순수 함수만 두어 테스트하기 쉽게 했습니다. 이름 번역은 부르는 쪽(name 함수)이 정합니다.

export type MapKind = "program" | "stay" | "place" | "beauty" | "spot" | "care";

export const MAP_KINDS: MapKind[] = ["program", "stay", "place", "beauty", "spot", "care"];

/** 처음에 켜 두는 종류. 상담센터는 웰니스 지도에 늘 보이기보다, 필요한 사람이 켜서 보도록 꺼 둡니다. */
export const DEFAULT_SHOWN: MapKind[] = ["program", "stay", "place", "beauty", "spot"];

/** 핀 색과 그림 (지도 · 범례가 함께 씁니다). 색은 globals.css 의 숲 · 바다 · 감귤 · 현무암 톤과 같습니다. */
export const PIN_STYLE: Record<MapKind, { color: string; emoji: string }> = {
  program: { color: "#34584a", emoji: "🌿" }, // 깊은 숲 (primary)
  stay: { color: "#3e6e73", emoji: "🛏️" }, // 잔잔한 바다 (secondary)
  place: { color: "#c98545", emoji: "☕" }, // 부드러운 감귤 (accent)
  beauty: { color: "#a86f7a", emoji: "💆" }, // 뷰티 · 스파: 은은한 장밋빛
  spot: { color: "#5b6560", emoji: "📍" }, // 현무암 회색
  care: { color: "#7d6a9a", emoji: "💜" }, // 마음 돌봄 (쉼 찾기의 상담 안내와 같은 보라)
};

export type MapPoint = {
  key: string; // 지도 안에서 겹치지 않는 이름 (예: program-3)
  kind: MapKind;
  title: string;
  lat: number;
  lng: number;
  href: string; // 누르면 갈 곳
  external: boolean; // true 면 새 창(구글 지도)
};

type Located = { id: number; lat: number | null; lng: number | null };

export type MapSource = {
  programs?: (Located & { source_id: string; title: string })[];
  stays?: (Located & { source_id: string; title: string })[];
  places?: (Located & { source_id: string; title: string })[];
  beauty?: (Located & { source_id: string; title: string })[];
  spots?: (Located & { title: string })[];
  care?: (Located & { source_id: string; title: string })[];
};

/** 이름 고르기: 지금 언어의 이름을 돌려주면 됩니다. 없으면 원래(한국어) 이름. */
export type Namer = (kind: MapKind, item: { id: number; source_id?: string; title: string }) => string;

function googleMaps(lat: number, lng: number) {
  return `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`;
}

/** 위치(lat · lng)가 있는 것만 핀으로. 0 도 숫자이므로 null 인지로만 가립니다. */
export function toMapPoints(source: MapSource, name: Namer = (_, item) => item.title): MapPoint[] {
  const points: MapPoint[] = [];
  const add = (kind: MapKind, items: (Located & { source_id?: string; title: string })[] | undefined, href: (item: Located) => [string, boolean]) => {
    for (const item of items ?? []) {
      if (item.lat === null || item.lng === null) continue;
      const [link, external] = href(item);
      points.push({ key: `${kind}-${item.id}`, kind, title: name(kind, item), lat: item.lat, lng: item.lng, href: link, external });
    }
  };
  add("program", source.programs, (i) => [`/wellness/${i.id}`, false]);
  add("stay", source.stays, (i) => [`/stays/${i.id}`, false]);
  add("place", source.places, (i) => [googleMaps(i.lat as number, i.lng as number), true]); // 카페 · 식당은 상세 화면 대신 구글 지도
  add("beauty", source.beauty, (i) => [googleMaps(i.lat as number, i.lng as number), true]); // 뷰티 · 스파도 구글 지도로
  add("spot", source.spots, (i) => [`/spots/${i.id}`, false]);
  add("care", source.care, () => ["/care", false]); // 상담센터는 전화 · 안내가 모인 마음 돌봄 화면으로
  return points;
}

/** 켜 둔 종류만 남기기 */
export function filterPoints(points: MapPoint[], shown: MapKind[]): MapPoint[] {
  return points.filter((p) => shown.includes(p.kind));
}

/** 종류별 개수 (범례 · 칩에 표시) */
export function countByKind(points: MapPoint[]): Record<MapKind, number> {
  const counts: Record<MapKind, number> = { program: 0, stay: 0, place: 0, beauty: 0, spot: 0, care: 0 };
  for (const p of points) counts[p.kind] += 1;
  return counts;
}

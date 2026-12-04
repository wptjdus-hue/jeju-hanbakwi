// 찜(하트) — 화면 없이 테스트할 수 있는 계산만 모았습니다.
// 찜은 이 기기(localStorage)에만 두고 서버로 보내지 않습니다. (앱: app/lib/favorites.dart 와 같은 규칙)

/** 찜할 수 있는 것의 종류: 웰니스 프로그램 · 숙소 · 카페/식당 · 뷰티/스파 · 관광지 */
export const FAVORITE_KINDS = ["program", "stay", "place", "beauty", "spot"] as const;
export type FavoriteKind = (typeof FAVORITE_KINDS)[number];

export const FAVORITES_KEY = "gyulmeong.favorites";

/** 한 개를 가리키는 글자. 예: "stay:3", "place:KT2862094" */
export function favKey(kind: FavoriteKind, id: string | number): string {
  return `${kind}:${id}`;
}

/** 저장된 글을 찜 목록으로. 모양이 틀린 것은 버리고, 아예 깨졌으면 빈 목록 (먼저 찜한 것이 앞) */
export function parseFavorites(raw: string | null): string[] {
  if (!raw) return [];
  try {
    const data = JSON.parse(raw);
    if (!Array.isArray(data)) return [];
    const valid = data.filter((k): k is string => typeof k === "string" && FAVORITE_KINDS.some((kind) => k.startsWith(`${kind}:`) && k.length > kind.length + 1));
    return [...new Set(valid)];
  } catch {
    return [];
  }
}

/** 없으면 더하고, 있으면 뺍니다. 새 찜은 맨 뒤에 붙습니다 */
export function toggleFavorite(list: string[], key: string): string[] {
  return list.includes(key) ? list.filter((k) => k !== key) : [...list, key];
}

/** 한 종류의 id 들만 (찜한 순서 그대로) */
export function idsOf(list: string[], kind: FavoriteKind): string[] {
  const prefix = `${kind}:`;
  return list.filter((k) => k.startsWith(prefix)).map((k) => k.slice(prefix.length));
}

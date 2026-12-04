// 뷰티 · 스파(GET /wellness/beauty)의 자료 모양. docs/api.md 의 WellnessBeauty 와 같습니다.
// 뷰티도 웰니스입니다: 한국관광공사 실제 온천 · 스파(spa)와 스파가 있는 숙소(stay).
import type { Party, WellnessCategoryId } from "./wellness";

export type BeautyKind = "spa" | "stay";
export const BEAUTY_KINDS: BeautyKind[] = ["spa", "stay"];

export type WellnessBeauty = {
  id: number;
  source_id: string;
  kind: BeautyKind;
  kind_label: string;
  category: WellnessCategoryId;
  category_label: string;
  title: string;
  menu: string; // 대표 관리
  duration: string; // 예: 60분 (실제 데이터는 "")
  address: string;
  lat: number | null;
  lng: number | null;
  image_url: string | null;
  image_credit: string | null;
  overview: string;
  price: number | null; // 대표 관리 1인(원). null = 요금 모름
  rating: number | null;
  party: Party[];
  group_note: string;
  tags: string[];
  tel: string;
  hours?: string;
  homepage?: string | null;
};

export type WellnessBeautyList = { items: WellnessBeauty[]; total: number; page: number; size: number };

/** 지도(카카오맵)에서 실시간으로 찾은 업체 한 곳. 저장하지 않는 값이라 id 는 카카오 장소 번호 */
export type LivePlace = {
  place_id: string;
  name: string;
  category: string;
  address: string;
  phone: string | null;
  lat: number;
  lng: number;
  url: string | null;
};

export type LivePlaceList = { kind: "esthetic"; page: number; items: LivePlace[]; has_more: boolean; available: boolean };

/** 카카오맵 주소만 링크로 씁니다 (다른 주소나 javascript: 는 버림) */
export function safeKakaoUrl(url: string | null | undefined): string | null {
  if (!url) return null;
  try {
    const u = new URL(url);
    return (u.protocol === "https:" || u.protocol === "http:") && u.hostname.endsWith("kakao.com") ? u.toString() : null;
  } catch {
    return null;
  }
}

/** 더 보기로 받은 쪽을 이어 붙입니다 (같은 장소 번호는 한 번만) */
export function mergePlaces(current: LivePlace[], next: LivePlace[]): LivePlace[] {
  const seen = new Set(current.map((p) => p.place_id));
  return [...current, ...next.filter((p) => !seen.has(p.place_id))];
}

/** 주소창의 ?kind= 값 → 뷰티 종류 (모르는 값이면 null = 전부) */
export function parseBeautyKind(value: string | null): BeautyKind | null {
  return BEAUTY_KINDS.includes(value as BeautyKind) ? (value as BeautyKind) : null;
}

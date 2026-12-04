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

/** 주소창의 ?kind= 값 → 뷰티 종류 (모르는 값이면 null = 전부) */
export function parseBeautyKind(value: string | null): BeautyKind | null {
  return BEAUTY_KINDS.includes(value as BeautyKind) ? (value as BeautyKind) : null;
}

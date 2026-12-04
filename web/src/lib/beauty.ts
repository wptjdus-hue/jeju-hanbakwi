// 뷰티 · 스파(GET /wellness/beauty)의 자료 모양. docs/api.md 의 WellnessBeauty 와 같습니다.
// 뷰티도 웰니스입니다: 마사지 · 에스테틱 · 피부 관리.
import type { Party, WellnessCategoryId } from "./wellness";

export type BeautyKind = "massage" | "esthetic" | "skincare";
export const BEAUTY_KINDS: BeautyKind[] = ["massage", "esthetic", "skincare"];

export type WellnessBeauty = {
  id: number;
  source_id: string;
  kind: BeautyKind;
  kind_label: string;
  category: WellnessCategoryId;
  category_label: string;
  title: string;
  menu: string; // 대표 관리
  duration: string; // 예: 60분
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
};

export type WellnessBeautyList = { items: WellnessBeauty[]; total: number; page: number; size: number };

/** 주소창의 ?kind= 값 → 뷰티 종류 (모르는 값이면 null = 전부) */
export function parseBeautyKind(value: string | null): BeautyKind | null {
  return BEAUTY_KINDS.includes(value as BeautyKind) ? (value as BeautyKind) : null;
}

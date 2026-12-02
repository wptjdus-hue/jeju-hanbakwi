// 마음 돌봄(GET /care)의 자료 모양. docs/api.md 의 "마음 돌봄"과 같습니다.

export type CareKind = "mental" | "addiction" | "youth";
export const CARE_KINDS: CareKind[] = ["mental", "addiction", "youth"];

export type CareHotline = { code: string; number: string; label: string; hours: string | null };

export type CareCenter = {
  id: number;
  source_id: string;
  kind: CareKind;
  title: string;
  address: string | null; // 확인하지 못했으면 null
  lat: number | null;
  lng: number | null;
  tel: string;
  homepage: string | null;
  note: string | null;
};

export type CareInfo = {
  hotlines: CareHotline[];
  centers: CareCenter[];
  notice: string;
  verified_on: string;
  sources: string[];
};

/** 전화 걸기 주소. "064-717-3000" → "tel:0647173000" (숫자만 남김) */
export function telHref(number: string): string {
  return `tel:${number.replace(/[^0-9+]/g, "")}`;
}

/**
 * 서버에 닿지 못해도 긴급 전화만은 꼭 보이도록 화면에 함께 둡니다. (안전이 가장 먼저라 '데이터는 서버에서' 규칙의 예외)
 * 값은 서버 api/constants.py 의 CARE_HOTLINES 와 같아야 합니다(테스트가 확인).
 */
export const FALLBACK_HOTLINES: CareHotline[] = [
  { code: "emergency", number: "119", label: "생명이 위급할 때", hours: "24시간" },
  { code: "suicide", number: "109", label: "자살예방 상담전화", hours: "24시간" },
  { code: "crisis", number: "1577-0199", label: "정신건강 위기상담", hours: "24시간" },
  { code: "youth", number: "1388", label: "청소년 상담", hours: null },
];

/** 종류로 거르기 (null 이면 전부) */
export function filterCenters(centers: CareCenter[], kind: CareKind | null): CareCenter[] {
  return kind ? centers.filter((c) => c.kind === kind) : centers;
}

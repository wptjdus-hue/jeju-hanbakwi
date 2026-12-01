// 내 주제(제주 웰니스 체험 프로그램, 치유 관광)의 자료 모양과 순수 함수.
// 자료 모양은 서버 api/schemas.py 의 Wellness* 와 같습니다.

export type WellnessCategoryId = "forest" | "sea" | "oreum" | "tea";
export type Season = "봄" | "여름" | "가을" | "겨울";
export type CourseLength = "half" | "day" | "long";
export type TimeSlot = "아침" | "낮" | "저녁";
export type Party = "solo" | "group"; // 혼자 · 단체
export type PlaceKind = "cafe" | "restaurant";

export type WellnessProgram = {
  id: number;
  source_id: string;
  category: WellnessCategoryId;
  category_label: string;
  title: string;
  program: string;
  address: string;
  lat: number | null;
  lng: number | null;
  image_url: string | null;
  image_credit: string | null;
  overview: string;
  duration: string;
  level: string;
  price: number;
  rating: number | null;
  seasons: string[];
  party: Party[];
  tel: string;
};

export type WellnessList = {
  items: WellnessProgram[];
  total: number;
  page: number;
  size: number;
};

/** 웰니스 프로그램을 운영하는 숙소 (서버 schemas.WellnessStay) */
export type WellnessStay = {
  id: number;
  source_id: string;
  category: WellnessCategoryId;
  category_label: string;
  stay_type: string;
  title: string;
  address: string;
  lat: number | null;
  lng: number | null;
  image_url: string | null;
  image_credit: string | null;
  overview: string;
  price_per_night: number;
  rating: number | null;
  amenities: string[];
  program_ids: string[];
  party: Party[];
  tel: string;
};

export type WellnessStayList = { items: WellnessStay[]; total: number; page: number; size: number };

export type WellnessStayDetail = WellnessStay & { programs: WellnessProgram[] };

/** 웰니스 카페 · 식당 (서버 schemas.WellnessPlace) */
export type WellnessPlace = {
  id: number;
  source_id: string;
  kind: PlaceKind;
  kind_label: string;
  category: WellnessCategoryId;
  category_label: string;
  title: string;
  menu: string;
  address: string;
  lat: number | null;
  lng: number | null;
  image_url: string | null;
  image_credit: string | null;
  overview: string;
  avg_price: number;
  rating: number | null;
  party: Party[];
  group_note: string;
  tags: string[];
  tel: string;
};

export type WellnessPlaceList = { items: WellnessPlace[]; total: number; page: number; size: number };

export type WellnessTopic = {
  title: string;
  question: string;
  target: string;
  scope: string;
  story: string;
  official: string;
};

export type WellnessMeta = {
  topic: WellnessTopic;
  categories: { id: WellnessCategoryId; label: string }[];
  seasons: Season[];
  parties: { id: Party; label: string }[];
  place_kinds: { id: PlaceKind; label: string }[];
  notice: string;
};

export type CourseRequest = {
  energy: number; // 1 많이 지침 ~ 5 활기참
  stress: number; // 1 편안함 ~ 5 매우 높음
  sleep: number; // 1 거의 못 잠 ~ 5 푹 잠
  mobility: "easy" | "normal";
  prefer: WellnessCategoryId[];
  avoid: WellnessCategoryId[];
  season: Season | null;
  party: Party | null; // null = 상관없음
  length: CourseLength;
  budget: number | null; // 원. null = 제한 없음
};

export type CourseStep = {
  order: number;
  slot: TimeSlot;
  move_km: number;
  reason: string;
  program: WellnessProgram;
};

export type MealPick = { when: string; reason: string; move_km: number; place: WellnessPlace };

export type Course = {
  understood: string[];
  steps: CourseStep[];
  meals: MealPick[];
  total_price: number;
  total_move_km: number;
  tips: string[];
  notice: string;
};

// 서버가 꺼져 있어도 화면을 그릴 수 있게 둔 기본 분류 (서버 constants.py 와 같음)
export const CATEGORIES: { id: WellnessCategoryId; label: string }[] = [
  { id: "forest", label: "숲" },
  { id: "sea", label: "바다" },
  { id: "oreum", label: "오름" },
  { id: "tea", label: "차·온천·스파" },
];

export const SEASONS: Season[] = ["봄", "여름", "가을", "겨울"];

export const PARTIES: { id: Party; label: string; hint: string }[] = [
  { id: "solo", label: "혼자", hint: "1인석 · 혼밥" },
  { id: "group", label: "단체", hint: "단체석 · 함께 체험" },
];

export const PLACE_KINDS: { id: PlaceKind; label: string }[] = [
  { id: "cafe", label: "카페" },
  { id: "restaurant", label: "식당" },
];

export const LENGTHS: { id: CourseLength; label: string; hint: string }[] = [
  { id: "half", label: "반나절", hint: "2곳" },
  { id: "day", label: "하루", hint: "3곳" },
  { id: "long", label: "길게", hint: "4곳 · 1박 가능" },
];

export const BUDGETS: { value: number | null; label: string }[] = [
  { value: null, label: "제한 없음" },
  { value: 50000, label: "5만 원" },
  { value: 100000, label: "10만 원" },
  { value: 150000, label: "15만 원" },
];

// 컨디션 슬라이더 세 개. 값마다 짧은 말을 붙여 숫자만 보지 않게 합니다.
export const CONDITIONS = [
  { key: "energy", label: "지금 활력은?", words: ["많이 지침", "조금 지침", "보통", "괜찮음", "활기참"] },
  { key: "stress", label: "스트레스는?", words: ["편안함", "조금", "보통", "높음", "매우 높음"] },
  { key: "sleep", label: "어젯밤 잠은?", words: ["거의 못 잠", "뒤척임", "보통", "잘 잠", "푹 잠"] },
] as const;

export const DEFAULT_REQUEST: CourseRequest = {
  energy: 3,
  stress: 3,
  sleep: 3,
  mobility: "normal",
  prefer: [],
  avoid: [],
  season: null,
  party: null,
  length: "day",
  budget: null,
};

/** 좋아하는 분류를 누르면 켜고/끄고, 같은 분류가 '빼기'에 있으면 그쪽에서는 지웁니다. (avoid 도 같은 규칙) */
export function toggleCategory(
  request: CourseRequest,
  list: "prefer" | "avoid",
  id: WellnessCategoryId,
): CourseRequest {
  const other = list === "prefer" ? "avoid" : "prefer";
  const has = request[list].includes(id);
  return {
    ...request,
    [list]: has ? request[list].filter((c) => c !== id) : [...request[list], id],
    [other]: request[other].filter((c) => c !== id),
  };
}

/** 주소의 ?category= 값이 아는 분류인지. 모르는 값이면 null (전체) */
export function parseCategory(value: string | null): WellnessCategoryId | null {
  return CATEGORIES.some((c) => c.id === value) ? (value as WellnessCategoryId) : null;
}

/** 주소의 ?season= 값이 아는 계절인지. 모르는 값이면 null (상관없음) */
export function parseSeason(value: string | null): Season | null {
  return SEASONS.includes(value as Season) ? (value as Season) : null;
}

/** 주소의 ?party= 값이 아는 값인지. 모르는 값이면 null (상관없음) */
export function parseParty(value: string | null): Party | null {
  return value === "solo" || value === "group" ? value : null;
}

/** 주소의 ?kind= 값이 카페 · 식당인지. 모르는 값이면 null (전체) */
export function parseKind(value: string | null): PlaceKind | null {
  return value === "cafe" || value === "restaurant" ? value : null;
}

/** ["solo", "group"] → "혼자 · 단체" */
export function partyLabel(party: Party[]): string {
  return PARTIES.filter((p) => party.includes(p.id)).map((p) => p.label).join(" · ");
}

/** 12000 → "12,000원", 0 → "무료" */
export function formatWon(value: number): string {
  return value === 0 ? "무료" : `${value.toLocaleString("ko-KR")}원`;
}

/** 좌표가 있으면 구글 지도로 여는 주소, 없으면 null */
export function mapsLink(program: Pick<WellnessProgram, "lat" | "lng">): string | null {
  if (program.lat === null || program.lng === null) return null;
  return `https://www.google.com/maps/search/?api=1&query=${program.lat},${program.lng}`;
}

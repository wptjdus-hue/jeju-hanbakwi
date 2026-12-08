// 내 주제(제주 웰니스 체험 프로그램, 치유 관광)의 자료 모양과 순수 함수.
// 자료 모양은 서버 api/schemas.py 의 Wellness* 와 같습니다.

export type WellnessCategoryId = "forest" | "sea" | "oreum" | "tea";
export type Season = "봄" | "여름" | "가을" | "겨울";
export type CourseLength = "half" | "day" | "long";
export type TimeSlot = "아침" | "낮" | "저녁";
export type Party = "solo" | "group"; // 혼자 · 단체 (누구와 여행 가는지)
export type Intensity = "static" | "light" | "active"; // 정적 · 가벼운 동적 · 동적
export type Social = "solo" | "together" | "both"; // 혼자 하는 · 함께 하는 · 둘 다 (프로그램 안에서 어울리는지)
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
  price: number | null; // null = 요금 모름(실제 데이터). 0 은 무료
  hours?: string; // 운영 시간 · 쉬는 날 (실제 데이터)
  homepage?: string | null;
  rating: number | null;
  seasons: string[];
  party: Party[];
  intensity: Intensity;
  social: Social;
  benefits: string[];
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
  price_per_night: number | null;
  hours?: string;
  homepage?: string | null;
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
  avg_price: number | null;
  hours?: string;
  homepage?: string | null;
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
  reason: string; // 한국어
  reason_code?: string; // 번역용 코드 (서버가 보냄)
  reason_params?: Record<string, string>;
  program: WellnessProgram;
};

export type MealPick = { when: string; when_code?: string; reason: string; reason_code?: string; move_km: number; place: WellnessPlace };

export type Course = {
  understood: string[];
  understood_codes?: string[];
  steps: CourseStep[];
  meals: MealPick[];
  total_price: number;
  price_unknown?: number; // 요금을 몰라 합계에서 빠진 곳 수
  total_move_km: number;
  tips: string[];
  tip_codes?: string[];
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

/** 공식 홈페이지 주소. http(s) 로 시작할 때만 링크로 씁니다 (javascript: 같은 주소가 섞여 들어와도 누르지 못하게) */
export function safeHomepage(url: string | null | undefined): string | null {
  const value = url?.trim() ?? "";
  return /^https?:\/\/[^\s"<>]+$/i.test(value) ? value : null;
}

/** 실제 데이터(한국관광공사, source_id 가 KT 로 시작)인지. 샘플 전화번호 표시를 빼는 데 씁니다 */
export function isRealData(item: { source_id: string }): boolean {
  return item.source_id.startsWith("KT");
}

// ---------- 정적 / 동적 · 혼자 / 함께 ----------
export const INTENSITIES: { id: Intensity; label: string; hint: string }[] = [
  { id: "static", label: "정적", hint: "앉거나 누워서" },
  { id: "light", label: "가벼운 동적", hint: "천천히 걷기" },
  { id: "active", label: "동적", hint: "땀나는 활동" },
];

export const SOCIAL_LABEL: Record<Social, string> = { solo: "혼자 하는", together: "함께 하는", both: "혼자도 함께도" };

/** 주소의 ?intensity= 값이 아는 값인지. 모르는 값이면 null (전체) */
export function parseIntensity(value: string | null): Intensity | null {
  return INTENSITIES.some((i) => i.id === value) ? (value as Intensity) : null;
}

export function intensityLabel(intensity: Intensity): string {
  return INTENSITIES.find((i) => i.id === intensity)?.label ?? intensity;
}

// ---------- 나에게 필요한 쉼 찾기 ----------
export type NeedsRequest = {
  energy: number;
  tension: number;
  sleep: number;
  stress: number;
  mood: number;
  interest: number;
  social_energy: number;
  loneliness: number;
  season: Season | null;
};

export type NeedsPick = { reason: string; reason_code?: string; reason_params?: Record<string, string>; program: WellnessProgram };

export type NeedsResult = {
  type: { id: string; emoji: string; title: string; description: string };
  understood: string[];
  understood_codes?: string[];
  gauges: { label: string; value: number; hint: string }[];
  solo: NeedsPick[];
  together: NeedsPick[];
  products?: ProductPick[]; // 집에서 이어 가는 웰니스 제품
  care: { message: string; contacts: string[] } | null;
  course_hint: { energy: number; stress: number; sleep: number; prefer: WellnessCategoryId[] };
  notice: string;
};

type NeedsKey = Exclude<keyof NeedsRequest, "season">;

/** 몸 · 마음 · 관계 세 묶음, 질문 8개. words 는 1~5 각각을 사람 말로. */
export const NEEDS_GROUPS: { title: string; emoji: string; questions: { key: NeedsKey; label: string; words: string[] }[] }[] = [
  {
    title: "몸",
    emoji: "🫁",
    questions: [
      { key: "energy", label: "지금 몸의 에너지는?", words: ["바닥", "조금 지침", "보통", "괜찮음", "넘침"] },
      { key: "tension", label: "어깨 · 허리가 뻐근한가요?", words: ["전혀", "조금", "보통", "꽤", "많이"] },
      { key: "sleep", label: "요즘 잠은 잘 자나요?", words: ["거의 못 잠", "뒤척임", "보통", "잘 잠", "푹 잠"] },
    ],
  },
  {
    title: "마음",
    emoji: "🫧",
    questions: [
      { key: "stress", label: "생각이 많고 머리가 복잡한가요?", words: ["편안", "조금", "보통", "많이", "매우"] },
      { key: "mood", label: "요즘 기분이 가라앉거나 무기력한가요?", words: ["전혀", "가끔", "보통", "자주", "거의 매일"] },
      { key: "interest", label: "좋아하던 일에도 흥미가 줄었나요?", words: ["전혀", "가끔", "보통", "자주", "거의 매일"] },
    ],
  },
  {
    title: "관계",
    emoji: "🤝",
    questions: [
      { key: "social_energy", label: "지금은 사람을 만나고 싶나요?", words: ["혼자 있고 싶다", "조금 혼자", "반반", "조금 만나고 싶다", "어울리고 싶다"] },
      { key: "loneliness", label: "요즘 외롭다고 느끼나요?", words: ["전혀", "가끔", "보통", "자주", "많이"] },
    ],
  },
];

export const DEFAULT_NEEDS: NeedsRequest = {
  energy: 3,
  tension: 3,
  sleep: 3,
  stress: 3,
  mood: 2,
  interest: 2,
  social_energy: 3,
  loneliness: 2,
  season: null,
};

/** 쉼 찾기 결과를 맞춤 코스로 넘기는 주소. 예: /course?energy=2&stress=5&sleep=2&prefer=forest,sea */
export function courseLink(hint: NeedsResult["course_hint"]): string {
  const params = new URLSearchParams({ energy: String(hint.energy), stress: String(hint.stress), sleep: String(hint.sleep) });
  if (hint.prefer.length) params.set("prefer", hint.prefer.join(","));
  return `/course?${params.toString()}`;
}

/** 주소의 쿼리로 코스 입력의 처음 값을 만듭니다. 모르는 값 · 범위를 벗어난 값은 기본값으로. */
export function requestFromQuery(get: (key: string) => string | null): CourseRequest {
  const level = (key: "energy" | "stress" | "sleep") => {
    const n = Number(get(key));
    return Number.isInteger(n) && n >= 1 && n <= 5 ? n : DEFAULT_REQUEST[key];
  };
  const prefer = (get("prefer") ?? "")
    .split(",")
    .map((c) => parseCategory(c))
    .filter((c): c is WellnessCategoryId => c !== null);
  return { ...DEFAULT_REQUEST, energy: level("energy"), stress: level("stress"), sleep: level("sleep"), prefer, party: parseParty(get("party")) };
}

// ---------- 집에서 이어 가는 웰니스 제품 ----------
export type ProductKind = "tea" | "aroma" | "bath" | "sleep" | "move" | "care" | "mind" | "together";

export type WellnessProduct = {
  id: number;
  source_id: string;
  kind: ProductKind;
  title: string;
  overview: string;
  how_to: string;
  benefits: string[];
  intensity: Intensity;
  social: Social;
  price: number | null; // null = 가격 모름(판매 페이지에서 확인)
  rating: number | null;
  image_url: string | null;
  image_credit: string | null;
  brand?: string | null; // 판매 업체 (실제 제품)
  buy_url?: string | null; // 공식몰 상세 주소 (결제는 그곳에서)
  checked_at?: string | null; // 이름 · 가격을 확인한 날
};

/** 귤멍이 직접 확인한 판매 페이지의 호스트. 새 판매처를 확인하면 여기에 더합니다 (앱 format.dart 와 같은 목록) */
export const SHOP_HOSTS = ["mall.ejeju.net", "www.29cm.co.kr", "www.foodspring.co.kr", "www.sonongroad.com", "kokohaa.kr", "www.leescent.com", "mehls.co.kr", "sehwamill.kr", "jeju-flower.kr", "www.betterthansurf.com", "smartstore.naver.com", "happybean.naver.com", "saengdr.com"];

/** 확인한 판매 페이지(https, SHOP_HOSTS)만 링크로 씁니다 (다른 주소나 javascript: 는 버림) */
export function safeMallUrl(url: string | null | undefined): string | null {
  if (!url) return null;
  try {
    const u = new URL(url);
    return u.protocol === "https:" && SHOP_HOSTS.includes(u.hostname) ? u.toString() : null;
  } catch {
    return null;
  }
}

/** 커서 페이지네이션: next_cursor 를 다음 요청의 cursor 로 넘깁니다. null 이면 마지막 쪽 */
export type WellnessProductList = { items: WellnessProduct[]; next_cursor: number | null; limit: number };

export type ProductPick = { reason: string; reason_code?: string; reason_params?: Record<string, string>; product: WellnessProduct };

/** 효과 이름 (서버 constants.BENEFITS 와 같음). 값은 한국어 그대로 주소에 쓰고, 보이는 이름만 번역합니다. */
export const BENEFITS = ["마음 안정", "수면", "몸 이완", "활력", "기분 전환", "관계·소속감"] as const;
export type Benefit = (typeof BENEFITS)[number];

/** 주소의 ?benefit= 값이 아는 효과인지. 모르는 값이면 null (모든 효과) */
export function parseBenefit(value: string | null): Benefit | null {
  return BENEFITS.includes(value as Benefit) ? (value as Benefit) : null;
}

// 번역의 중심. 언어 목록 · 사전 고르기 · {이름} 채우기 · 데이터(프로그램 · 숙소 · 카페/식당 · 관광지) 번역을 모았습니다.
// 순수 함수만 두어 테스트하기 쉽게 했습니다. 화면에서는 components/I18nProvider 의 useI18n() 으로 씁니다.
import { CONTENT, type ContentEntry } from "./content";
import { en } from "./en";
import { ja } from "./ja";
import { ko, type Dict, type MessageKey } from "./ko";
import { zh } from "./zh";

export type Lang = "ko" | "en" | "zh" | "ja";
export type { MessageKey };

export const LANGS: { id: Lang; label: string; htmlLang: string }[] = [
  { id: "ko", label: "한국어", htmlLang: "ko" },
  { id: "en", label: "English", htmlLang: "en" },
  { id: "zh", label: "简体中文", htmlLang: "zh-CN" },
  { id: "ja", label: "日本語", htmlLang: "ja" },
];

const DICTS: Record<Lang, Dict> = { ko, en, zh, ja };

export function isLang(value: unknown): value is Lang {
  return value === "ko" || value === "en" || value === "zh" || value === "ja";
}

type Params = Record<string, string | number>;

/** 사전에서 문장을 찾아 {이름} 자리를 채웁니다. 그 언어에 없으면 한국어, 그것도 없으면 키를 그대로. */
export function translate(lang: Lang, key: string, params: Params = {}): string {
  const text = (DICTS[lang] as Record<string, string>)[key] ?? (ko as Record<string, string>)[key] ?? key;
  return text.replace(/\{(\w+)\}/g, (_, name: string) => (name in params ? String(params[name]) : `{${name}}`));
}

/** "a|b|c|d|e" 로 적어 둔 다섯 낱말을 배열로 (슬라이더 1~5 설명) */
export function words(lang: Lang, key: MessageKey): string[] {
  return translate(lang, key).split("|");
}

/** 원 단위 가격. ko 25,000원 · en ₩25,000 · zh 25,000韩元 · ja 25,000ウォン · 0 은 무료
 *  null 은 요금을 모르는 실제 데이터 — '무료'로 보이면 안 되므로 '현장 확인'으로 적습니다 */
export function formatPrice(lang: Lang, value: number | null): string {
  if (value === null) return translate(lang, "common.price_unknown");
  if (value === 0) return translate(lang, "common.free");
  return translate(lang, "common.won", { n: value.toLocaleString("en-US") });
}

/** 데이터의 "2시간" · "1.5시간" · "1박"을 그 언어로 */
export function formatDuration(lang: Lang, value: string): string {
  if (value === "1박") return translate(lang, "duration.overnight");
  const hours = value.match(/^(\d+(?:\.\d+)?)시간$/);
  return hours ? translate(lang, "duration.hours", { n: hours[1] }) : value;
}

/** 사전에 있는 이름이면 번역, 없으면 원래 글자 (예: 계절 · 테마 · 난이도) */
export function label(lang: Lang, prefix: string, value: string): string {
  const key = `${prefix}.${value}`;
  return key in ko ? translate(lang, key) : value;
}

/** 서버가 보낸 문장 코드를 그 언어로. 코드가 없거나 모르면 서버가 보낸 한국어 문장을 그대로 보여 줍니다. */
export function serverMessage(lang: Lang, code: string | undefined, fallback: string, params: Params = {}): string {
  if (!code || !(`msg.${code}` in ko)) return fallback;
  return translate(lang, `msg.${code}`, params);
}

// ---------- 브라우저 탭 제목 ----------
// 주소 → 탭 제목 사전 키. 위에서부터 먼저 맞는 것을 씁니다(상세 주소를 목록 주소보다 먼저).
const TAB_ROUTES: [RegExp, MessageKey][] = [
  [/^\/$/, "tab.home"],
  [/^\/explore\/?$/, "tab.explore"],
  [/^\/spots\/[^/]+\/?$/, "tab.spot_detail"],
  [/^\/needs\/?$/, "tab.needs"],
  [/^\/wellness\/[^/]+\/?$/, "tab.wellness_detail"],
  [/^\/wellness\/?$/, "tab.wellness"],
  [/^\/stays\/[^/]+\/?$/, "tab.stay_detail"],
  [/^\/stays\/?$/, "tab.stays"],
  [/^\/places\/?$/, "tab.places"],
  [/^\/products\/?$/, "tab.products"],
  [/^\/course\/?$/, "tab.course"],
  [/^\/map\/?$/, "tab.map"],
  [/^\/care\/?$/, "tab.care"],
  [/^\/beauty\/?$/, "tab.beauty"],
  [/^\/chat\/?$/, "tab.chat"],
  [/^\/rest\/?$/, "tab.rest"],
  [/^\/privacy\/?$/, "tab.privacy"],
];

/** 주소에 맞는 탭 제목 사전 키. 모르는 주소면 null (서버가 정한 제목을 그대로 둠) */
export function tabTitleKey(pathname: string): MessageKey | null {
  return TAB_ROUTES.find(([re]) => re.test(pathname))?.[1] ?? null;
}

/** 탭 제목 전체. 예: "웰니스 숙소 | 귤멍", 영어 "Wellness stays | Gyulmeong" */
export function tabTitle(lang: Lang, pathname: string): string | null {
  const key = tabTitleKey(pathname);
  return key ? `${translate(lang, key)} | ${translate(lang, "brand.name")}` : null;
}

// ---------- 데이터 번역 ----------
export type ContentKind = keyof typeof CONTENT;

/** 데이터 한 건의 번역. 한국어이거나 번역이 없으면 null → 화면은 원래(한국어) 값을 씁니다. */
export function content(lang: Lang, kind: ContentKind, id: string | number): ContentEntry | null {
  if (lang === "ko") return null;
  return CONTENT[kind][String(id)]?.[lang] ?? null;
}

/** 주소에서 "제주특별자치도 "를 뗍니다. 주소는 택시 · 지도 검색에 그대로 쓸 수 있도록 어느 언어에서나 한글로 둡니다. */
export function shortAddress(address: string): string {
  return address.replace("제주특별자치도 ", "");
}

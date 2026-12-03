// 데이터 번역 모음. 서버 데이터(api/data 의 json)와 웹 임시 관광지(sample-spots.json)는 한국어로 두고,
// 화면에서 언어를 바꾸면 source_id(관광지는 id)로 여기서 번역을 찾아 덮어 보여 줍니다. 없으면 한국어 그대로.
//
//   programs  JW001~  title(이름) · sub(프로그램 이름) · overview(소개)
//   stays     JS001~  title · sub(숙소 종류) · overview · extra(편의시설, 데이터와 같은 순서)
//   places    JP001~  title · sub(대표 메뉴) · overview · note(인원 안내)
//   spots     1~12    title · overview(한 줄 소개)
//   products  JH001~  title · sub(쓰는 방법) · overview
//   care      C001~   title · note(안내)  — 공공 상담센터
//   beauty    JB001~  title · sub(대표 관리) · overview · note(인원 안내) — 뷰티 · 스파
import { contentEn } from "./content.en";
import { contentJa } from "./content.ja";
import { contentZh } from "./content.zh";

export type ContentEntry = { title: string; sub?: string; overview?: string; extra?: string[]; note?: string };
export type LangContent = Record<"programs" | "stays" | "places" | "spots" | "products" | "care" | "beauty", Record<string, ContentEntry>>;

type Lang = "en" | "zh" | "ja";
const BY_LANG: Record<Lang, LangContent> = { en: contentEn, zh: contentZh, ja: contentJa };

// CONTENT[kind][id][lang] 모양으로 바꿔 둡니다.
function build() {
  const kinds = ["programs", "stays", "places", "spots", "products", "care", "beauty"] as const;
  const out = {} as Record<(typeof kinds)[number], Record<string, Partial<Record<Lang, ContentEntry>>>>;
  for (const kind of kinds) {
    out[kind] = {};
    for (const lang of Object.keys(BY_LANG) as Lang[]) {
      for (const [id, entry] of Object.entries(BY_LANG[lang][kind])) {
        (out[kind][id] ??= {})[lang] = entry;
      }
    }
  }
  return out;
}

export const CONTENT = build();

import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import spots from "../sample-spots.json";
import { CONTENT } from "./content";
import { en } from "./en";
import { content, formatDuration, formatPrice, isLang, label, serverMessage, tabTitle, tabTitleKey, translate, words } from "./index";

describe("브라우저 탭 제목", () => {
  it("주소마다 맞는 제목 키 (상세 주소가 목록보다 먼저)", () => {
    expect(tabTitleKey("/")).toBe("tab.home");
    expect(tabTitleKey("/wellness")).toBe("tab.wellness");
    expect(tabTitleKey("/wellness/3")).toBe("tab.wellness_detail");
    expect(tabTitleKey("/stays/1")).toBe("tab.stay_detail");
    expect(tabTitleKey("/spots/12")).toBe("tab.spot_detail");
    expect(tabTitleKey("/map")).toBe("tab.map");
    expect(tabTitleKey("/없는주소")).toBeNull();
  });
  it("언어마다 '화면 | 브랜드' 모양", () => {
    expect(tabTitle("ko", "/")).toBe("숨 고르러, 제주 | 귤멍");
    expect(tabTitle("en", "/stays")).toBe(`${translate("en", "tab.stays")} | Gyulmeong`);
    expect(tabTitle("ja", "/nowhere")).toBeNull();
  });
  it("앱의 모든 화면 주소에 제목이 있다", () => {
    for (const path of ["/", "/explore", "/spots/1", "/needs", "/wellness", "/wellness/1", "/stays", "/stays/1", "/places", "/products", "/course", "/map", "/care", "/rest", "/beauty", "/chat", "/privacy"]) {
      expect(tabTitleKey(path), path).not.toBeNull();
    }
  });
});
import { ja } from "./ja";
import { ko } from "./ko";
import { zh } from "./zh";

const OTHERS = { en, zh, ja } as const;

// 서버 데이터(api/data)는 웹 폴더 밖이라 import 하지 않고, 테스트할 때만 파일로 읽습니다.
// (Vercel 에는 웹 폴더만 올라가므로, import 하면 배포 빌드의 타입 검사가 실패합니다)
type Items<T> = { items: T[] };
function apiData<T>(name: string): Items<T> {
  return JSON.parse(readFileSync(join(process.cwd(), "..", "api", "data", name), "utf8"));
}
const programs = apiData<{ source_id: string }>("wellness_programs.json");
const stays = apiData<{ source_id: string; amenities: string[] }>("wellness_stays.json");
const places = apiData<{ source_id: string }>("wellness_places.json");
const products = apiData<{ source_id: string }>("wellness_products.json");
const care = apiData<{ source_id: string }>("care_centers.json");
const beauty = apiData<{ source_id: string }>("wellness_beauty.json");
const placeholders = (s: string) => [...s.matchAll(/\{(\w+)\}/g)].map((m) => m[1]).sort();

describe("사전: 영어 · 중국어 · 일본어가 한국어와 같은 모양", () => {
  for (const [lang, dict] of Object.entries(OTHERS)) {
    it(`${lang}: 키가 빠짐없이 같다`, () => {
      expect(Object.keys(dict).sort()).toEqual(Object.keys(ko).sort());
    });
    it(`${lang}: {자리} 이름이 같고, 빈 문장이 없다`, () => {
      for (const [key, text] of Object.entries(ko)) {
        const other = (dict as Record<string, string>)[key];
        expect(other.trim(), key).not.toBe("");
        expect(placeholders(other), key).toEqual(placeholders(text));
      }
    });
    it(`${lang}: 슬라이더 설명은 다섯 낱말`, () => {
      for (const [key, text] of Object.entries(ko)) {
        if (text.includes("|")) expect((dict as Record<string, string>)[key].split("|"), key).toHaveLength(5);
      }
    });
  }
});

describe("translate · words · label", () => {
  it("{자리}를 채우고, 없는 키는 키 그대로", () => {
    expect(translate("ko", "common.total_places", { n: 8 })).toBe("총 8곳");
    expect(translate("en", "brand.name")).toBe("Gyulmeong");
    expect(translate("ja", "no.such.key")).toBe("no.such.key");
  });
  it("슬라이더 다섯 낱말", () => {
    expect(words("ko", "course.sleep_words")).toEqual(["거의 못 잠", "뒤척임", "보통", "잘 잠", "푹 잠"]);
  });
  it("사전에 있으면 번역, 없으면 원래 글자", () => {
    expect(label("ko", "season", "겨울")).toBe("겨울");
    expect(label("en", "season", "모르는계절")).toBe("모르는계절");
  });
  it("언어 값 검사", () => {
    expect(isLang("zh")).toBe(true);
    expect(isLang("fr")).toBe(false);
  });
});

describe("가격 · 시간", () => {
  it("언어마다 원 표시", () => {
    expect(formatPrice("ko", 25000)).toBe("25,000원");
    expect(formatPrice("en", 25000)).toBe("₩25,000");
    expect(formatPrice("zh", 0)).toBe(translate("zh", "common.free"));
  });
  it("요금을 모르면(null) '무료'가 아니라 '현장 확인'", () => {
    expect(formatPrice("ko", null)).toBe("요금 현장 확인");
    expect(formatPrice("en", null)).not.toBe(translate("en", "common.free"));
  });
  it("2시간 · 1.5시간 · 1박", () => {
    expect(formatDuration("ko", "1.5시간")).toBe("1.5시간");
    expect(formatDuration("en", "2시간")).toBe(translate("en", "duration.hours", { n: "2" }));
    expect(formatDuration("ja", "1박")).toBe(translate("ja", "duration.overnight"));
  });
});

describe("서버 문장 코드", () => {
  it("코드가 있으면 그 언어 문장, 없거나 모르면 서버의 한국어", () => {
    expect(serverMessage("ko", "course.tired", "x")).toBe(ko["msg.course.tired"]);
    expect(serverMessage("en", "reason.rating", "x", { rating: "4.8" })).toContain("4.8");
    expect(serverMessage("en", undefined, "한국어 문장")).toBe("한국어 문장");
    expect(serverMessage("en", "unknown.code", "한국어 문장")).toBe("한국어 문장");
  });
});

describe("데이터 번역", () => {
  const ids = {
    programs: programs.items.map((i) => i.source_id),
    stays: stays.items.map((i) => i.source_id),
    places: places.items.map((i) => i.source_id),
    spots: spots.map((s) => String(s.id)),
    products: products.items.map((i) => i.source_id),
    care: care.items.map((i) => i.source_id),
    beauty: beauty.items.map((i) => i.source_id),
  };

  for (const kind of Object.keys(ids) as (keyof typeof ids)[]) {
    it(`${kind}: 모든 데이터에 세 언어 번역이 있다`, () => {
      for (const id of ids[kind]) {
        for (const lang of ["en", "zh", "ja"] as const) {
          expect(CONTENT[kind][id]?.[lang]?.title, `${kind} ${id} ${lang}`).toBeTruthy();
        }
      }
    });
  }

  it("숙소 편의시설 번역은 데이터와 개수가 같다", () => {
    for (const stay of stays.items) {
      for (const lang of ["en", "zh", "ja"] as const) {
        expect(CONTENT.stays[stay.source_id][lang]?.extra, `${stay.source_id} ${lang}`).toHaveLength(stay.amenities.length);
      }
    }
  });

  it("한국어로 볼 때는 번역 없이 원래 값", () => {
    expect(content("ko", "programs", "JW001")).toBeNull();
    expect(content("en", "programs", "JW001")?.title).toBeTruthy();
    expect(content("en", "programs", "JW999")).toBeNull();
  });
});

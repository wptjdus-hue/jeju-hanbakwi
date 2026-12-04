import { describe, expect, it } from "vitest";
import {
  courseLink,
  DEFAULT_NEEDS,
  DEFAULT_REQUEST,
  formatWon,
  intensityLabel,
  isRealData,
  mapsLink,
  NEEDS_GROUPS,
  parseCategory,
  parseIntensity,
  parseKind,
  safeHomepage,
  parseParty,
  parseSeason,
  partyLabel,
  requestFromQuery,
  toggleCategory,
} from "./wellness";

describe("나에게 필요한 쉼 찾기 → 맞춤 코스", () => {
  it("결과를 코스 주소로 넘기고, 코스는 그 주소로 처음 값을 만든다", () => {
    const link = courseLink({ energy: 2, stress: 5, sleep: 1, prefer: ["forest", "tea"] });
    expect(link).toBe("/course?energy=2&stress=5&sleep=1&prefer=forest%2Ctea");
    const params = new URL(link, "http://x").searchParams;
    const request = requestFromQuery((k) => params.get(k));
    expect(request).toMatchObject({ energy: 2, stress: 5, sleep: 1, prefer: ["forest", "tea"], party: null });
  });
  it("이상한 값은 기본값으로", () => {
    const params = new URLSearchParams("energy=9&stress=abc&prefer=forest,mountain&party=solo");
    const request = requestFromQuery((k) => params.get(k));
    expect(request).toMatchObject({ energy: 3, stress: 3, sleep: 3, prefer: ["forest"], party: "solo" });
  });
  it("정적 / 동적 값과 이름", () => {
    expect(parseIntensity("static")).toBe("static");
    expect(parseIntensity("extreme")).toBeNull();
    expect(intensityLabel("light")).toBe("가벼운 동적");
  });
  it("질문은 몸 3 · 마음 3 · 관계 2, 모두 기본값이 있다", () => {
    expect(NEEDS_GROUPS.map((g) => g.questions.length)).toEqual([3, 3, 2]);
    for (const q of NEEDS_GROUPS.flatMap((g) => g.questions)) {
      expect(q.words).toHaveLength(5);
      expect(DEFAULT_NEEDS[q.key]).toBeGreaterThanOrEqual(1);
    }
  });
});

describe("혼자 / 단체", () => {
  it("주소의 ?party= 와 ?kind= 는 아는 값만 받는다", () => {
    expect(parseParty("solo")).toBe("solo");
    expect(parseParty("group")).toBe("group");
    expect(parseParty("family")).toBeNull();
    expect(parseKind("cafe")).toBe("cafe");
    expect(parseKind("bar")).toBeNull();
  });
  it("party 목록을 사람 말로", () => {
    expect(partyLabel(["solo", "group"])).toBe("혼자 · 단체");
    expect(partyLabel(["group"])).toBe("단체");
  });
  it("코스 기본값은 '상관없음'", () => {
    expect(DEFAULT_REQUEST.party).toBeNull();
  });
});

describe("parseCategory / parseSeason", () => {
  it("아는 값만 받고, 모르는 값이나 없는 값은 null", () => {
    expect(parseCategory("sea")).toBe("sea");
    expect(parseCategory("mountain")).toBeNull();
    expect(parseCategory(null)).toBeNull();
    expect(parseSeason("겨울")).toBe("겨울");
    expect(parseSeason("장마")).toBeNull();
  });
});

describe("toggleCategory", () => {
  it("누르면 켜지고 다시 누르면 꺼진다", () => {
    const on = toggleCategory(DEFAULT_REQUEST, "prefer", "forest");
    expect(on.prefer).toEqual(["forest"]);
    expect(toggleCategory(on, "prefer", "forest").prefer).toEqual([]);
  });
  it("좋아하는 분류와 빼는 분류에 같은 것이 함께 있을 수 없다", () => {
    const liked = toggleCategory(DEFAULT_REQUEST, "prefer", "sea");
    const avoided = toggleCategory(liked, "avoid", "sea");
    expect(avoided.avoid).toEqual(["sea"]);
    expect(avoided.prefer).toEqual([]);
  });
  it("원래 요청은 바꾸지 않는다", () => {
    toggleCategory(DEFAULT_REQUEST, "prefer", "tea");
    expect(DEFAULT_REQUEST.prefer).toEqual([]);
  });
});

describe("formatWon", () => {
  it("천 단위 쉼표와 무료", () => {
    expect(formatWon(105000)).toBe("105,000원");
    expect(formatWon(0)).toBe("무료");
  });
});

describe("mapsLink", () => {
  it("좌표가 있으면 구글 지도 주소, 없으면 null", () => {
    expect(mapsLink({ lat: 33.4, lng: 126.5 })).toBe("https://www.google.com/maps/search/?api=1&query=33.4,126.5");
    expect(mapsLink({ lat: null, lng: 126.5 })).toBeNull();
  });
});

describe("실제 데이터 — 홈페이지 · 출처", () => {
  it("http(s) 주소만 링크로", () => {
    expect(safeHomepage(" https://www.visitjeju.net ")).toBe("https://www.visitjeju.net");
    expect(safeHomepage("javascript:alert(1)")).toBeNull();
    expect(safeHomepage('<a href="https://x.kr">x</a>')).toBeNull();
    expect(safeHomepage(null)).toBeNull();
    expect(safeHomepage("")).toBeNull();
  });
  it("source_id 가 KT 로 시작하면 실제 데이터", () => {
    expect(isRealData({ source_id: "KT2660763" })).toBe(true);
    expect(isRealData({ source_id: "WP001" })).toBe(false);
  });
});

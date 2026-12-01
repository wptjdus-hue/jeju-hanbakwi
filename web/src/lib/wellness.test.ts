import { describe, expect, it } from "vitest";
import { DEFAULT_REQUEST, formatWon, mapsLink, parseCategory, parseKind, parseParty, parseSeason, partyLabel, toggleCategory } from "./wellness";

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

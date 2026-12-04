import { describe, expect, it } from "vitest";
import { favKey, idsOf, parseFavorites, toggleFavorite } from "./favorites";

describe("favorites", () => {
  it("favKey 는 종류:번호", () => {
    expect(favKey("stay", 3)).toBe("stay:3");
    expect(favKey("place", "KT1")).toBe("place:KT1");
  });

  it("parseFavorites: 깨진 글 · 틀린 모양 · 중복은 버림", () => {
    expect(parseFavorites(null)).toEqual([]);
    expect(parseFavorites("{not json")).toEqual([]);
    expect(parseFavorites('{"a":1}')).toEqual([]);
    expect(parseFavorites('["stay:1","stay:1","bogus:2",5,"place:","beauty:KT9"]')).toEqual(["stay:1", "beauty:KT9"]);
  });

  it("toggleFavorite: 없으면 더하고 있으면 뺌", () => {
    const one = toggleFavorite([], "stay:1");
    expect(one).toEqual(["stay:1"]);
    expect(toggleFavorite(one, "program:2")).toEqual(["stay:1", "program:2"]);
    expect(toggleFavorite(one, "stay:1")).toEqual([]);
  });

  it("idsOf: 한 종류만 찜한 순서대로", () => {
    expect(idsOf(["stay:1", "place:KT1", "stay:7"], "stay")).toEqual(["1", "7"]);
  });
});

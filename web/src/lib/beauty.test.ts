import { describe, expect, it } from "vitest";
import { BEAUTY_KINDS, parseBeautyKind } from "./beauty";

describe("뷰티 · 스파", () => {
  it("종류는 온천·스파 · 스파 숙소 (한국관광공사 실제 시설)", () => {
    expect(BEAUTY_KINDS).toEqual(["spa", "stay"]);
  });
  it("주소창 값 읽기: 모르는 값은 전부(null)", () => {
    expect(parseBeautyKind("stay")).toBe("stay");
    expect(parseBeautyKind("esthetic")).toBeNull(); // 예전 종류
    expect(parseBeautyKind("surgery")).toBeNull();
    expect(parseBeautyKind(null)).toBeNull();
  });
});

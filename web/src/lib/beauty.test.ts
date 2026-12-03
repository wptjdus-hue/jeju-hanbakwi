import { describe, expect, it } from "vitest";
import { BEAUTY_KINDS, parseBeautyKind } from "./beauty";

describe("뷰티 · 스파", () => {
  it("종류는 마사지 · 에스테틱 · 피부 관리", () => {
    expect(BEAUTY_KINDS).toEqual(["massage", "esthetic", "skincare"]);
  });
  it("주소창 값 읽기: 모르는 값은 전부(null)", () => {
    expect(parseBeautyKind("esthetic")).toBe("esthetic");
    expect(parseBeautyKind("surgery")).toBeNull();
    expect(parseBeautyKind(null)).toBeNull();
  });
});

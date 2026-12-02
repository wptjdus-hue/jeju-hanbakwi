import { describe, expect, it } from "vitest";
import { shouldReveal } from "./motion";

describe("내릴 때 떠오르기 (shouldReveal)", () => {
  it("화면 아래에 있는 덩어리는 숨겨 두었다가 떠오르게", () => {
    expect(shouldReveal({ top: 1200, viewportHeight: 800, reducedMotion: false })).toBe(true);
  });
  it("처음부터 보이는 덩어리는 그대로 둔다", () => {
    expect(shouldReveal({ top: 300, viewportHeight: 800, reducedMotion: false })).toBe(false);
  });
  it("움직임 줄이기 설정이면 쓰지 않는다", () => {
    expect(shouldReveal({ top: 1200, viewportHeight: 800, reducedMotion: true })).toBe(false);
  });
});

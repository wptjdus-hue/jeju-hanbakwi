import { describe, expect, it } from "vitest";
import { HERO_SCENES, nextScene } from "./heroScenes";

describe("표지 장면 순서", () => {
  it("바다 → 숲 → 새벽 → 다시 바다", () => {
    expect(HERO_SCENES).toEqual(["sea", "forest", "tea"]);
    expect(nextScene("sea")).toBe("forest");
    expect(nextScene("forest")).toBe("tea");
    expect(nextScene("tea")).toBe("sea");
  });
  it("목록에 없는 장면(오름)에서는 첫 장면으로", () => {
    expect(nextScene("oreum")).toBe("sea");
  });
});

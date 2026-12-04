// 이제주몰 링크 시험: 공식몰 https 주소만 링크로 쓴다
import { describe, expect, it } from "vitest";
import { safeMallUrl } from "./wellness";

describe("이제주몰 링크", () => {
  it("이제주몰 https 주소만 링크로 쓴다", () => {
    expect(safeMallUrl("https://mall.ejeju.net/goods/5441")).toBe("https://mall.ejeju.net/goods/5441");
    expect(safeMallUrl("http://mall.ejeju.net/goods/1")).toBeNull();
    expect(safeMallUrl("https://evil.example.com/mall.ejeju.net")).toBeNull();
    expect(safeMallUrl("javascript:alert(1)")).toBeNull();
    expect(safeMallUrl(undefined)).toBeNull();
  });
});

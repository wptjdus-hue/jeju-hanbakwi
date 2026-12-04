// 판매 페이지 링크 시험: 확인한 판매처의 https 주소만 링크로 쓴다
import { describe, expect, it } from "vitest";
import { safeMallUrl } from "./wellness";

describe("이제주몰 링크", () => {
  it("이제주몰 https 주소만 링크로 쓴다", () => {
    expect(safeMallUrl("https://mall.ejeju.net/goods/5441")).toBe("https://mall.ejeju.net/goods/5441");
    expect(safeMallUrl("https://www.29cm.co.kr/products/4377601")).toBe("https://www.29cm.co.kr/products/4377601");
    expect(safeMallUrl("https://www.foodspring.co.kr/goods/detail/1165513")).not.toBeNull();
    expect(safeMallUrl("http://mall.ejeju.net/goods/1")).toBeNull();
    expect(safeMallUrl("https://www.coupang.com/vp/products/1")).toBeNull(); // 확인하지 않은 판매처
    expect(safeMallUrl("https://evil.example.com/mall.ejeju.net")).toBeNull();
    expect(safeMallUrl("javascript:alert(1)")).toBeNull();
    expect(safeMallUrl(undefined)).toBeNull();
  });
});

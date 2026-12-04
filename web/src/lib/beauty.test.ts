import { describe, expect, it } from "vitest";
import { BEAUTY_KINDS, parseBeautyKind } from "./beauty";

import { mergePlaces, safeKakaoUrl, type LivePlace } from "./beauty";

const place = (id: string): LivePlace => ({ place_id: id, name: "n" + id, category: "피부관리", address: "제주", phone: null, lat: 33.5, lng: 126.5, url: null });

describe("지도에서 찾은 업체", () => {
  it("카카오 주소만 링크로 쓴다", () => {
    expect(safeKakaoUrl("http://place.map.kakao.com/1")).toBe("http://place.map.kakao.com/1");
    expect(safeKakaoUrl("https://evil.example.com/kakao.com")).toBeNull();
    expect(safeKakaoUrl("javascript:alert(1)")).toBeNull();
    expect(safeKakaoUrl(null)).toBeNull();
  });
  it("더 보기 쪽은 같은 번호를 한 번만 이어 붙인다", () => {
    expect(mergePlaces([place("1"), place("2")], [place("2"), place("3")]).map((p) => p.place_id)).toEqual(["1", "2", "3"]);
  });
});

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

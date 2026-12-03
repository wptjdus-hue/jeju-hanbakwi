import { describe, expect, it } from "vitest";
import { countByKind, filterPoints, toMapPoints } from "./mapPoints";

const source = {
  programs: [{ id: 1, source_id: "JW001", title: "숲 명상", lat: 33.42, lng: 126.62 }],
  stays: [
    { id: 2, source_id: "JS001", title: "숲 스테이", lat: 33.43, lng: 126.66 },
    { id: 3, source_id: "JS002", title: "위치 없음", lat: null, lng: null },
  ],
  places: [{ id: 4, source_id: "JP001", title: "허브티 카페", lat: 33.42, lng: 126.65 }],
  spots: [{ id: 5, title: "성산일출봉", lat: 33.45, lng: 126.94 }],
  care: [
    { id: 6, source_id: "C001", title: "광역정신건강복지센터", lat: 33.47, lng: 126.55 },
    { id: 7, source_id: "C006", title: "주소 확인 전", lat: null, lng: null },
  ],
};

describe("toMapPoints", () => {
  it("위치가 있는 것만 핀으로, 종류마다 갈 곳이 다르다", () => {
    const points = toMapPoints(source);
    expect(points.map((p) => p.key)).toEqual(["program-1", "stay-2", "place-4", "spot-5", "care-6"]);
    expect(points.find((p) => p.kind === "program")?.href).toBe("/wellness/1");
    expect(points.find((p) => p.kind === "stay")?.href).toBe("/stays/2");
    const place = points.find((p) => p.kind === "place");
    expect(place?.external).toBe(true);
    expect(place?.href).toContain("google.com/maps");
    expect(points.find((p) => p.kind === "spot")?.href).toBe("/spots/5");
    expect(points.find((p) => p.kind === "care")?.href).toBe("/care");
  });

  it("이름은 namer 가 정한다 (번역)", () => {
    const points = toMapPoints(source, (kind, item) => `${kind}:${item.source_id ?? item.id}`);
    expect(points[0].title).toBe("program:JW001");
    expect(points[3].title).toBe("spot:5");
  });

  it("위도 0 도 위치로 본다", () => {
    expect(toMapPoints({ spots: [{ id: 9, title: "적도", lat: 0, lng: 0 }] })).toHaveLength(1);
  });
});

describe("filterPoints · countByKind", () => {
  it("켜 둔 종류만, 종류별 개수", () => {
    const points = toMapPoints(source);
    expect(filterPoints(points, ["stay", "spot"]).map((p) => p.kind)).toEqual(["stay", "spot"]);
    expect(countByKind(points)).toEqual({ program: 1, stay: 1, place: 1, beauty: 0, spot: 1, care: 1 });
  });
});

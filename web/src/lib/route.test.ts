import { describe, expect, it } from "vitest";
import { distanceKm, planRoute, type RouteInput } from "./route";

const at = (key: string, lat: number | null, lng: number | null, price: number | null = null, kind: RouteInput["kind"] = "program"): RouteInput => ({
  key,
  kind,
  title: key,
  lat,
  lng,
  price,
});

describe("찜 일정 만들기", () => {
  it("직선거리를 km 로 잰다 (제주시 ↔ 서귀포는 30km 안팎)", () => {
    const km = distanceKm({ lat: 33.5, lng: 126.53 }, { lat: 33.25, lng: 126.56 });
    expect(km).toBeGreaterThan(25);
    expect(km).toBeLessThan(30);
    expect(distanceKm({ lat: 33.5, lng: 126.5 }, { lat: 33.5, lng: 126.5 })).toBe(0);
  });

  it("처음 찜한 곳에서 시작해 가까운 곳 순서로 잇는다", () => {
    // a(시작) → c(가까움) → b(멀리). 찜한 순서는 a, b, c
    const plan = planRoute([at("a", 33.5, 126.5), at("b", 33.3, 126.5), at("c", 33.49, 126.5)]);
    expect(plan.stops.map((s) => s.key)).toEqual(["a", "c", "b"]);
    expect(plan.stops.map((s) => s.order)).toEqual([1, 2, 3]);
    expect(plan.stops[0].moveKm).toBe(0);
    expect(plan.totalKm).toBeCloseTo(plan.stops.reduce((s, x) => s + x.moveKm, 0), 0);
  });

  it("위치를 모르는 곳은 순서에서 빼고 따로 돌려준다", () => {
    const plan = planRoute([at("a", 33.5, 126.5), at("x", null, null)]);
    expect(plan.stops.map((s) => s.key)).toEqual(["a"]);
    expect(plan.noCoords.map((s) => s.key)).toEqual(["x"]);
  });

  it("비용: 모르는 곳은 합계에서 빼고 개수를 알려 주며, 숙소는 합계 대신 1박 요금으로 따로", () => {
    const plan = planRoute([
      at("p", 33.5, 126.5, 10000),
      at("q", 33.49, 126.5, null),
      at("f", 33.48, 126.5, 0), // 0 은 무료
      at("s", 33.47, 126.5, 80000, "stay"),
    ]);
    expect(plan.totalPrice).toBe(10000);
    expect(plan.priceUnknown).toBe(1);
    expect(plan.stayPerNight).toEqual([80000]);
  });

  it("빈 목록은 빈 일정", () => {
    expect(planRoute([])).toEqual({ stops: [], noCoords: [], totalKm: 0, totalPrice: 0, priceUnknown: 0, stayPerNight: [] });
  });
});

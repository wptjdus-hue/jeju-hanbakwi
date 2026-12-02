import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { FALLBACK_HOTLINES, filterCenters, telHref, type CareCenter } from "./care";

const center = (id: number, kind: CareCenter["kind"]): CareCenter => ({
  id, source_id: `C00${id}`, kind, title: `센터${id}`, address: null, lat: null, lng: null, tel: "064-000-0000", homepage: null, note: null,
});

describe("마음 돌봄", () => {
  it("전화 걸기 주소는 숫자만", () => {
    expect(telHref("064-717-3000")).toBe("tel:0647173000");
    expect(telHref("1577-0199")).toBe("tel:15770199");
    expect(telHref("109")).toBe("tel:109");
  });

  it("종류로 거르기, null 이면 전부", () => {
    const all = [center(1, "mental"), center(2, "addiction"), center(3, "youth")];
    expect(filterCenters(all, "addiction").map((c) => c.id)).toEqual([2]);
    expect(filterCenters(all, null)).toHaveLength(3);
  });

  it("서버가 꺼져도 보여 줄 긴급 전화가 서버(constants.py)와 같다", () => {
    const py = readFileSync(join(process.cwd(), "..", "api", "constants.py"), "utf8");
    const numbers = [...py.matchAll(/"number": "([\d-]+)"/g)].map((m) => m[1]);
    expect(FALLBACK_HOTLINES.map((h) => h.number)).toEqual(numbers);
  });
});

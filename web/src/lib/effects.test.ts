import { describe, expect, it } from "vitest";
import { makePeelSound } from "./effects";

const seeded = () => {
  let seed = 11;
  return () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
};
const rms = (x: Float32Array, from = 0, to = x.length) => {
  let s = 0;
  for (let i = from; i < to; i++) s += x[i] * x[i];
  return Math.sqrt(s / Math.max(1, to - from));
};
/** 0 을 지나는 횟수 — 많을수록 높고 바삭한 소리 */
const crossings = (x: Float32Array) => {
  let c = 0;
  for (let i = 1; i < x.length; i++) if (Math.sign(x[i]) !== Math.sign(x[i - 1])) c++;
  return c;
};

describe("귤 까기 효과음", () => {
  it("껍질은 0.22초 · 알맹이는 0.14초, 소리가 나고 -1 ~ 1 안", () => {
    const peel = makePeelSound("peel", 8000, seeded());
    const seg = makePeelSound("segment", 8000, seeded());
    expect(peel.length).toBe(Math.floor(0.22 * 8000));
    expect(seg.length).toBe(Math.floor(0.14 * 8000));
    for (const x of [peel, seg]) {
      expect(rms(x)).toBeGreaterThan(0.1);
      expect(x.every((v) => Math.abs(v) <= 1)).toBe(true);
    }
  });
  it("껍질 소리가 알맹이 소리보다 높고 바삭함", () => {
    const peel = makePeelSound("peel", 22050, seeded());
    const seg = makePeelSound("segment", 22050, seeded());
    expect(crossings(peel) / peel.length).toBeGreaterThan((crossings(seg) / seg.length) * 1.5);
  });
});

import { describe, expect, it } from "vitest";
import { BREATH_HIGH, BREATH_LOW, breathCurve, makeBreathLoop, makePeelSound } from "./effects";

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

describe("숨 고르기 효과음", () => {
  it("들이쉬는 4초 동안 높이 · 크기가 올라가고, 내쉬는 6초 동안 내려감", () => {
    expect(breathCurve(0)).toEqual({ pitch: BREATH_LOW, level: 0 });
    expect(breathCurve(2).pitch).toBeGreaterThan(breathCurve(1).pitch);
    expect(breathCurve(3).level).toBeGreaterThan(breathCurve(1).level);
    expect(breathCurve(4).pitch).toBeCloseTo(BREATH_HIGH);
    expect(breathCurve(4).level).toBeCloseTo(1);
    expect(breathCurve(6).pitch).toBeLessThan(breathCurve(5).pitch);
    expect(breathCurve(9).level).toBeLessThan(breathCurve(7).level);
    expect(breathCurve(10)).toEqual(breathCurve(0)); // 10초마다 되풀이
  });
  it("한 바퀴 10초, 처음 · 끝이 조용해 이음매가 매끈하고, 숨 끝(4초)에 가장 큼", () => {
    const sr = 8000;
    const loop = makeBreathLoop(sr, seeded());
    expect(loop.length).toBe(10 * sr);
    expect(loop.every((v) => Math.abs(v) <= 1)).toBe(true);
    expect(Math.abs(loop[0])).toBeLessThan(0.01);
    expect(Math.abs(loop[loop.length - 1])).toBeLessThan(0.01);
    const at = (sec: number) => rms(loop, Math.floor((sec - 0.2) * sr), Math.floor((sec + 0.2) * sr));
    expect(at(4)).toBeGreaterThan(at(1) * 2);
    expect(at(4)).toBeGreaterThan(at(9) * 2);
  });
});

import { describe, expect, it } from "vitest";
import { MAX_RECORDS, addRecord, faceOf, liftKey, parseLog, recent, shortDate, summary, type MoodRecord } from "./mood";

const rec = (before: number, after: number, at = "2026-12-03T10:00:00"): MoodRecord =>
  ({ at, before, after }) as MoodRecord;

describe("parseLog — 저장된 기록 읽기", () => {
  it("깨진 글 · 모양이 틀린 기록은 버린다", () => {
    expect(parseLog(null)).toEqual([]);
    expect(parseLog("{깨짐")).toEqual([]);
    expect(parseLog('{"a":1}')).toEqual([]);
    const raw = JSON.stringify([rec(2, 4), { at: "x", before: 9, after: 1 }, { before: 1, after: 2 }]);
    expect(parseLog(raw)).toEqual([rec(2, 4)]);
  });
});

describe("addRecord · recent", () => {
  it("30개까지만 기억하고, 그래프는 최근 7개", () => {
    let log: MoodRecord[] = [];
    for (let i = 0; i < 35; i++) log = addRecord(log, rec(1, 2, `t${i}`));
    expect(log).toHaveLength(MAX_RECORDS);
    expect(log[0].at).toBe("t5");
    expect(recent(log).map((r) => r.at)).toEqual(["t28", "t29", "t30", "t31", "t32", "t33", "t34"]);
  });
});

describe("summary — 평균 얼마나 가벼워졌나", () => {
  it("쉬고 난 뒤 - 쉬기 전의 평균, 소수 한 자리", () => {
    expect(summary([])).toEqual({ count: 0, avgLift: 0 });
    expect(summary([rec(2, 4), rec(3, 3), rec(1, 3)])).toEqual({ count: 3, avgLift: 1.3 });
  });
});

describe("liftKey · faceOf · shortDate", () => {
  it("나아짐 · 그대로 · 무거워짐", () => {
    expect(liftKey(2, 4)).toBe("mood.result.up");
    expect(liftKey(3, 3)).toBe("mood.result.same");
    expect(liftKey(4, 2)).toBe("mood.result.down");
  });
  it("얼굴은 1~5 밖이면 가장자리로", () => {
    expect(faceOf(1)).toBe("😣");
    expect(faceOf(5)).toBe("😊");
    expect(faceOf(9)).toBe("😊");
  });
  it("날짜는 월/일", () => {
    expect(shortDate("2026-12-03T10:00:00")).toBe("12/3");
    expect(shortDate("엉터리")).toBe("");
  });
});

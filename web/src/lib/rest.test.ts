import { describe, expect, it } from "vitest";
import { breathPhase, formatTime, nextPiece, pickMessage, REST_MESSAGES } from "./rest";
import { brownNoise, whiteNoise } from "./sound";

describe("귤 까기", () => {
  it("다 깔 때마다 문장이 돌아가며 바뀐다", () => {
    expect(pickMessage(0)).toBe("rest.msg.1");
    expect(pickMessage(1)).toBe("rest.msg.2");
    expect(pickMessage(REST_MESSAGES.length)).toBe("rest.msg.1");
    expect(pickMessage(-1)).toBe(REST_MESSAGES[REST_MESSAGES.length - 1]);
  });
  it("키보드로 깔 다음 조각", () => {
    expect(nextPiece([true, false, false])).toBe(1);
    expect(nextPiece([true, true])).toBe(-1);
  });
});

describe("숨 고르기 타이머", () => {
  it("남은 시간 m:ss", () => {
    expect(formatTime(180)).toBe("3:00");
    expect(formatTime(59.2)).toBe("1:00");
    expect(formatTime(5)).toBe("0:05");
    expect(formatTime(-3)).toBe("0:00");
  });
  it("10초에 4초 들이쉬고 6초 내쉬기", () => {
    expect(breathPhase(0)).toBe("in");
    expect(breathPhase(3.9)).toBe("in");
    expect(breathPhase(4)).toBe("out");
    expect(breathPhase(9.9)).toBe("out");
    expect(breathPhase(10)).toBe("in");
  });
});

describe("제주 소리 (잡음 만들기)", () => {
  it("하얀 잡음 · 갈색 잡음은 -1 ~ 1 안", () => {
    let seed = 1;
    const random = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
    const white = whiteNoise(5000, random);
    const brown = brownNoise(white);
    expect(white.length).toBe(5000);
    for (const v of [...white, ...brown]) {
      expect(v).toBeGreaterThanOrEqual(-1);
      expect(v).toBeLessThanOrEqual(1);
    }
  });
});

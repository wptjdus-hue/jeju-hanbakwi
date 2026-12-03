import { describe, expect, it } from "vitest";
import { breathPhase, formatTime, nextPiece, pickMessage, REST_MESSAGES } from "./rest";
import { brownNoise, setPlaybackAudioSession, silentWav, whiteNoise } from "./sound";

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

  it("아이폰 무음 스위치용 무음 WAV: 올바른 머리글 · 소리 값은 모두 0", () => {
    const wav = silentWav(100);
    const text = (from: number, to: number) => new TextDecoder().decode(wav.slice(from, to));
    expect(text(0, 4)).toBe("RIFF");
    expect(text(8, 16)).toBe("WAVEfmt ");
    expect(new DataView(wav.buffer).getUint32(4, true)).toBe(36 + 200);
    expect(wav.length).toBe(44 + 200);
    expect(new TextDecoder().decode(wav.slice(36, 40))).toBe("data");
    expect(wav.slice(44).every((b) => b === 0)).toBe(true);
  });

  it("audioSession 이 있으면 '재생'으로, 없는 브라우저는 그냥 넘어감", () => {
    const nav = { audioSession: { type: "auto" } } as unknown as Navigator & { audioSession: { type: string } };
    setPlaybackAudioSession(nav);
    expect(nav.audioSession.type).toBe("playback");
    expect(() => setPlaybackAudioSession({} as Navigator)).not.toThrow();
  });
});

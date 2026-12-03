import { describe, expect, it } from "vitest";
import { breathPhase, formatTime, nextPiece, pickMessage, REST_MESSAGES } from "./rest";
import { addTone, brownNoise, LOOP_SECONDS, makeLoop, setPlaybackAudioSession, silentWav, smoothNoise, whiteNoise } from "./sound";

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

  const seeded = () => {
    let seed = 7;
    return () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
  };
  const rms = (x: Float32Array, from = 0, to = x.length) => {
    let s = 0;
    for (let i = from; i < to; i++) s += x[i] * x[i];
    return Math.sqrt(s / (to - from));
  };

  it("한 바퀴 소리: 길이 · -1~1 안 · 들을 만한 크기 (물결 · 숲 · 비)", () => {
    for (const kind of ["wave", "wind", "rain"] as const) {
      const loop = makeLoop(kind, 8000, seeded());
      expect(loop.length).toBe(LOOP_SECONDS[kind] * 8000);
      expect(loop.every((v) => Number.isFinite(v) && v >= -1 && v <= 1)).toBe(true);
      expect(rms(loop)).toBeGreaterThan(0.12);
    }
  });

  it("되풀이할 때 이음매에서 '딱' 튀지 않음 (끝과 처음의 크기 차이가 작음)", () => {
    for (const kind of ["wave", "wind", "rain"] as const) {
      const loop = makeLoop(kind, 8000, seeded());
      expect(Math.abs(loop[0] - loop[loop.length - 1])).toBeLessThan(0.5);
    }
  });

  it("물결은 '찰랑'이 있어 조용한 때와 큰 때가 나뉨, 비는 고름", () => {
    const parts = (x: Float32Array) => Array.from({ length: 24 }, (_, k) => rms(x, Math.floor((k * x.length) / 24), Math.floor(((k + 1) * x.length) / 24)));
    const spread = (x: Float32Array) => Math.max(...parts(x)) / Math.min(...parts(x));
    expect(spread(makeLoop("wave", 8000, seeded()))).toBeGreaterThan(2);
    expect(spread(makeLoop("rain", 8000, seeded()))).toBeLessThan(1.6);
  });

  it("천천히 오가는 값은 범위 안이고, 끝이 처음과 이어짐", () => {
    const s = smoothNoise(1000, 100, 0.2, 1, seeded());
    expect(s.every((v) => v >= 0.2 - 1e-6 && v <= 1 + 1e-6)).toBe(true);
    expect(Math.abs(s[0] - s[999])).toBeLessThan(0.05);
  });

  it("새소리 · 물방울(addTone)은 정한 자리에만 더해짐", () => {
    const out = new Float32Array(8000);
    addTone(out, 8000, 0.5, 0.1, 3000, 3500, 1);
    expect(out.slice(0, 4000).every((v) => v === 0)).toBe(true);
    expect(rms(out, 4000, 4800)).toBeGreaterThan(0.2);
    expect(out.slice(4800).every((v) => v === 0)).toBe(true);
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

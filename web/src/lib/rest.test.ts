import { describe, expect, it } from "vitest";
import { breathPhase, formatTime, nextPiece, peelStage, pickMessage, REST_MESSAGES } from "./rest";
import { addDrop, addTone, brownNoise, LOOP_SECONDS, makeLoop, setPlaybackAudioSession, silentWav, smoothNoise, whiteNoise } from "./sound";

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
  it("껍질을 다 까야 알맹이 단계, 알맹이까지 다 떼야 끝", () => {
    expect(peelStage([true, false], [false, false])).toBe("peel");
    expect(peelStage([true, true], [false, false])).toBe("segments");
    expect(peelStage([true, true], [true, false])).toBe("segments");
    expect(peelStage([true, true], [true, true])).toBe("done");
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

  it("한 바퀴 소리: 길이 · -1~1 안 · 들을 만한 크기 (시냇물 · 숲 · 빗소리)", () => {
    for (const kind of ["wave", "wind", "rain"] as const) {
      const loop = makeLoop(kind, 8000, seeded());
      expect(loop.length).toBe(LOOP_SECONDS[kind] * 8000);
      expect(loop.every((v) => Number.isFinite(v) && v >= -1 && v <= 1)).toBe(true);
      expect(Math.max(...loop.map(Math.abs))).toBeGreaterThan(0.8); // 가장 큰 소리는 충분히 크게
    }
    expect(rms(makeLoop("wind", 8000, seeded()))).toBeGreaterThan(0.12);
  });

  it("되풀이할 때 이음매에서 '딱' 튀지 않음 (끝과 처음의 크기 차이가 작음)", () => {
    for (const kind of ["wave", "wind", "rain"] as const) {
      const loop = makeLoop(kind, 8000, seeded());
      expect(Math.abs(loop[0] - loop[loop.length - 1])).toBeLessThan(0.5);
    }
  });

  it("시냇물 · 빗소리는 끊이지 않고(0.25초마다 소리가 있음), 빗소리는 잔잔함(큰 소리가 드묾)", () => {
    const parts = (x: Float32Array, seconds: number) => {
      const len = Math.floor(seconds * 8000);
      return Array.from({ length: Math.floor(x.length / len) }, (_, k) => rms(x, k * len, (k + 1) * len));
    };
    expect(Math.min(...parts(makeLoop("wave", 8000, seeded()), 0.25))).toBeGreaterThan(0.02);
    const rain = parts(makeLoop("rain", 8000, seeded()), 0.25);
    expect(Math.min(...rain)).toBeGreaterThan(0.02);
    // 0.25초 조각들의 크기가 고름: 가장 큰 조각도 평균의 2배를 넘지 않음 (쏟아지거나 뚝 끊기지 않음)
    expect(Math.max(...rain)).toBeLessThan((rain.reduce((a, b) => a + b, 0) / rain.length) * 2);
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

  it("물방울 '똑'(addDrop): 0.1초 안에 사라지고, 높이가 위로 휨", () => {
    const sr = 48000;
    const out = new Float32Array(sr / 2);
    addDrop(out, sr, 0.1, 800, 1, seeded());
    expect(out.slice(0, 4800).every((v) => v === 0)).toBe(true);
    expect(out.slice(4800 + Math.floor(0.09 * sr)).every((v) => v === 0)).toBe(true);
    // 앞쪽보다 뒤쪽이 0 을 더 자주 지남 = 소리가 높아짐 (처음 2ms '틱' 은 빼고 셈)
    const crossings = (from: number, to: number) => {
      let c = 0;
      for (let i = from + 1; i < to; i++) if (Math.sign(out[i]) !== Math.sign(out[i - 1])) c++;
      return c;
    };
    const s = 4800 + 200;
    expect(crossings(s + 1200, s + 2400)).toBeGreaterThan(crossings(s, s + 1200) * 1.15);
    // 0.02초 뒤에는 처음보다 훨씬 작음 ('뚜우-' 하고 끌지 않음)
    expect(rms(out, s + 1500, s + 2400)).toBeLessThan(rms(out, s, s + 600) * 0.6);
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

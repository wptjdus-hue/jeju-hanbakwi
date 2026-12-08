// 귤멍 모드 효과음: 귤 까기 '사각' · 숨 고르기 '스-으 · 후-우'. (제주 소리 · 물방울은 sound.ts)
// 녹음 파일 없이 계산으로 만듭니다 → 저작권 걱정 없고 내려받을 파일도 없습니다. 앱 effects.dart 와 같은 방법.
// 모두 순수 함수라 화면 없이 시험합니다. 트는 일은 hooks/useEffectSound.ts.
import { BREATH_CYCLE, BREATH_IN } from "./rest";
import { biquad, fitLevel, whiteNoise } from "./sound";

type Random = () => number;

/** peel: 껍질 벗기기, segment: 알맹이 떼기 */
export type PeelKind = "peel" | "segment";

/**
 * 귤 까는 소리 한 번 (-1 ~ 1).
 * 껍질이 찢어질 때는 아주 짧은 '틱' 소리(잡음 2~4ms)가 수십 개 빠르게 이어져 '사가각' 하고 들립니다.
 *   peel    0.22초, 높고 바삭하게(1.8~7kHz), 1초에 400번쯤
 *   segment 0.14초, 낮고 부드럽게(0.5~2.5kHz) + 끝에 알맹이가 떨어지는 작은 '쪽'
 */
export function makePeelSound(kind: PeelKind, sampleRate: number, random: Random = Math.random): Float32Array {
  const peel = kind === "peel";
  const seconds = peel ? 0.22 : 0.14;
  const n = Math.floor(seconds * sampleRate);
  const raw = new Float32Array(n);
  const rate = peel ? 400 : 160;
  for (let t = random() * 0.005; t < seconds; t += -Math.log(1 - random() * 0.999) / rate) {
    // 찢어지는 힘: 처음엔 약하다가 가운데에서 가장 세고 끝에서 사라짐
    const shape = Math.sin((Math.PI * t) / seconds) ** 0.8;
    const gain = shape * (0.3 + 0.7 * random());
    const start = Math.floor(t * sampleRate);
    const len = Math.max(2, Math.floor((0.002 + random() * 0.002) * sampleRate));
    for (let i = 0; i < len && start + i < n; i++) raw[start + i] += (random() * 2 - 1) * gain * Math.exp((-4 * i) / len);
  }
  const [low, high] = peel ? [7000, 1800] : [2500, 500];
  const out = biquad(biquad(raw, "lowpass", low, sampleRate), "highpass", high, sampleRate);
  if (!peel) {
    // 알맹이가 떨어지는 '쪽': 낮게 내려가며 빨리 사라지는 소리
    const at = Math.floor(n * 0.6);
    let phase = 0;
    for (let i = 0; at + i < n; i++) {
      const sec = i / sampleRate;
      phase += (2 * Math.PI * (380 - 1500 * sec)) / sampleRate;
      out[at + i] += Math.sin(phase) * Math.exp(-sec / 0.015) * 0.5;
    }
  }
  return fitLevel(out, 0.25);
}

/** 숨소리 높이 (Hz): 들숨 끝에 가장 높고, 날숨 끝에 가장 낮음. 휴대폰 스피커도 들리는 높이(솔 → 레) */
export const BREATH_LOW = 196;
export const BREATH_HIGH = 294;

/**
 * 숨 한 번(10초) 안에서 t 초일 때 소리 높이와 크기 (rest.ts 의 박자: 4초 들이쉬고 6초 내쉬기).
 * 들이쉬는 동안 높이 · 크기가 천천히 올라가고, 내쉬는 동안 천천히 내려갑니다.
 * 처음과 끝은 크기 0 이라 한 바퀴를 되풀이해도 이음매에서 '딱' 소리가 나지 않습니다.
 */
export function breathCurve(t: number): { pitch: number; level: number } {
  const s = ((t % BREATH_CYCLE) + BREATH_CYCLE) % BREATH_CYCLE;
  const ease = (u: number) => (1 - Math.cos(Math.PI * u)) / 2; // 0 → 1 을 부드럽게
  const e = s < BREATH_IN ? ease(s / BREATH_IN) : 1 - ease((s - BREATH_IN) / (BREATH_CYCLE - BREATH_IN));
  return { pitch: BREATH_LOW + (BREATH_HIGH - BREATH_LOW) * e, level: e };
}

/**
 * 숨 고르기 한 바퀴(10초) 소리 (-1 ~ 1). 숨 박자에 맞춰 되풀이해 틉니다.
 * 부드러운 소리(사인파 + 옅은 한 옥타브 위) 와 숨결 같은 '스-' 바람 소리를 같은 크기 곡선으로 섞습니다.
 */
export function makeBreathLoop(sampleRate: number, random: Random = Math.random, target = 0.12): Float32Array {
  const n = BREATH_CYCLE * sampleRate;
  const air = biquad(biquad(whiteNoise(n, random), "lowpass", 1400, sampleRate), "highpass", 300, sampleRate);
  const out = new Float32Array(n);
  let phase = 0;
  for (let i = 0; i < n; i++) {
    const { pitch, level } = breathCurve(i / sampleRate);
    phase += (2 * Math.PI * pitch) / sampleRate;
    const tone = Math.sin(phase) + 0.2 * Math.sin(2 * phase);
    out[i] = (tone * 0.8 + air[i] * 0.6) * level;
  }
  return fitLevel(out, target);
}

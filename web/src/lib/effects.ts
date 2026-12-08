// 귤멍 모드 효과음: 귤 까기 '사각'. (제주 소리 · 빗소리는 sound.ts)
// 숨 고르기 소리도 있었지만 사용자가 빼 달라고 해서(2026-12-08) 지웠습니다.
// 녹음 파일 없이 계산으로 만듭니다 → 저작권 걱정 없고 내려받을 파일도 없습니다. 앱 effects.dart 와 같은 방법.
// 모두 순수 함수라 화면 없이 시험합니다. 트는 일은 hooks/useEffectSound.ts.
import { biquad, fitLevel } from "./sound";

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

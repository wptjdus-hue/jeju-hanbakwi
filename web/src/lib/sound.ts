// 제주 소리: 녹음 파일 없이 브라우저(Web Audio)가 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다.
//   파도   갈색 잡음(낮은 소리) → 낮은 소리만 통과 → 8초마다 커졌다 작아짐(밀려왔다 빠지는 느낌)
//   숲 바람 하얀 잡음 → 가운데 소리만 통과 → 14초마다 천천히 세졌다 약해짐
//   빗소리 하얀 잡음 → 너무 낮고 높은 소리를 걸러 '쏴아' 하게
// 잡음 만들기는 순수 함수라 테스트하고, 소리 연결(AudioContext)은 브라우저에서만 씁니다.

export type SoundKind = "wave" | "wind" | "rain";
export const SOUND_KINDS: SoundKind[] = ["wave", "wind", "rain"];

/** -1 ~ 1 사이의 하얀 잡음 */
export function whiteNoise(length: number, random: () => number = Math.random): Float32Array {
  const out = new Float32Array(length);
  for (let i = 0; i < length; i++) out[i] = random() * 2 - 1;
  return out;
}

/** 하얀 잡음을 조금씩 쌓아 만든 갈색 잡음 (낮고 부드러운 소리). 크기는 -1 ~ 1 안 */
export function brownNoise(white: Float32Array): Float32Array {
  const out = new Float32Array(white.length);
  let last = 0;
  for (let i = 0; i < white.length; i++) {
    last = (last + 0.02 * white[i]) / 1.02;
    out[i] = Math.max(-1, Math.min(1, last * 3.5));
  }
  return out;
}

type Playing = { stop: () => void };

/** 고른 소리를 틉니다. 돌려받은 stop() 으로 끕니다. master 는 소리 크기 조절용 GainNode */
export function playSound(ctx: AudioContext, master: GainNode, kind: SoundKind): Playing {
  const seconds = 4;
  const white = whiteNoise(ctx.sampleRate * seconds);
  const data = kind === "wave" ? brownNoise(white) : white;
  const buffer = ctx.createBuffer(1, data.length, ctx.sampleRate);
  buffer.copyToChannel(data as Float32Array<ArrayBuffer>, 0);

  const source = ctx.createBufferSource();
  source.buffer = buffer;
  source.loop = true;

  const filter = ctx.createBiquadFilter();
  const swell = ctx.createGain(); // 천천히 커졌다 작아지는 부분
  const nodes: AudioNode[] = [source, filter, swell];
  let lfo: OscillatorNode | null = null;

  if (kind === "wave") {
    filter.type = "lowpass";
    filter.frequency.value = 600;
  } else if (kind === "wind") {
    filter.type = "bandpass";
    filter.frequency.value = 500;
    filter.Q.value = 0.7;
  } else {
    filter.type = "bandpass";
    filter.frequency.value = 2500;
    filter.Q.value = 0.4;
  }

  if (kind === "rain") {
    swell.gain.value = 0.35;
  } else {
    // 느린 떨림(LFO)으로 소리 크기를 흔듭니다: 파도 8초, 바람 14초에 한 번
    swell.gain.value = 0.55;
    lfo = ctx.createOscillator();
    lfo.frequency.value = kind === "wave" ? 1 / 8 : 1 / 14;
    const depth = ctx.createGain();
    depth.gain.value = 0.4;
    lfo.connect(depth).connect(swell.gain);
    lfo.start();
    nodes.push(lfo, depth);
  }

  source.connect(filter).connect(swell).connect(master);
  source.start();

  return {
    stop() {
      try {
        source.stop();
        lfo?.stop();
      } catch {
        // 이미 멈춘 경우
      }
      for (const n of nodes) n.disconnect();
    },
  };
}

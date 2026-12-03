// 제주 소리: 녹음 파일 없이 브라우저(Web Audio)가 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다.
//   파도   하얀 잡음 → 120~1100Hz 만 남김 → 8초마다 커졌다 작아짐(밀려왔다 빠지는 느낌)
//   숲 바람 하얀 잡음 → 300~1600Hz 만 남김 → 14초마다 천천히 세졌다 약해짐
//   빗소리 하얀 잡음 → 1200~9000Hz 만 남겨 고르게 '쏴아'
// (처음엔 파도를 아주 낮은 소리로 만들었더니 노트북 스피커에서 거의 들리지 않아, 들리는 높이로 옮겼습니다)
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

/**
 * 소리 없는 짧은 WAV (8kHz · 16비트 · 모노). 아이폰은 Web Audio 소리를 '무음 스위치'에 따라 꺼 버리는데,
 * 같은 탭에서 <audio> 로 이 무음을 되풀이해 틀면 음악처럼 취급되어 무음 모드에서도 제주 소리가 들립니다.
 */
export function silentWav(samples = 800): Uint8Array {
  const bytes = new Uint8Array(44 + samples * 2); // 소리 값은 모두 0 (무음)
  const view = new DataView(bytes.buffer);
  const text = (at: number, s: string) => [...s].forEach((c, i) => view.setUint8(at + i, c.charCodeAt(0)));
  text(0, "RIFF");
  view.setUint32(4, 36 + samples * 2, true);
  text(8, "WAVEfmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true); // PCM
  view.setUint16(22, 1, true); // 모노
  view.setUint32(24, 8000, true);
  view.setUint32(28, 16000, true);
  view.setUint16(32, 2, true);
  view.setUint16(34, 16, true);
  text(36, "data");
  view.setUint32(40, samples * 2, true);
  return bytes;
}

/** 새 Safari(16.4+): 이 페이지의 소리를 음악 같은 '재생' 소리로 → 무음 스위치를 켜도 들림. 없는 브라우저는 그냥 넘어감 */
export function setPlaybackAudioSession(nav: Navigator & { audioSession?: { type: string } } = navigator) {
  try {
    if (nav.audioSession) nav.audioSession.type = "playback";
  } catch {}
}

type Playing = { stop: () => void };

/** 고른 소리를 틉니다. 돌려받은 stop() 으로 끕니다. master 는 소리 크기 조절용 GainNode */
export function playSound(ctx: AudioContext, master: GainNode, kind: SoundKind): Playing {
  const seconds = 4;
  // 노트북 · 휴대폰 스피커는 아주 낮은 소리를 거의 못 냅니다. 그래서 '쏴아' 하는 가운데 · 높은 소리 쪽을 남기고,
  // 거르면서 줄어든 크기를 다시 키웁니다. (너무 커지면 SoundScape 의 리미터가 눌러 줍니다)
  const data = whiteNoise(ctx.sampleRate * seconds);
  const buffer = ctx.createBuffer(1, data.length, ctx.sampleRate);
  buffer.copyToChannel(data as Float32Array<ArrayBuffer>, 0);

  const source = ctx.createBufferSource();
  source.buffer = buffer;
  source.loop = true;

  const low = ctx.createBiquadFilter(); // 너무 높은 소리 거르기
  const high = ctx.createBiquadFilter(); // 너무 낮은 소리 거르기
  const swell = ctx.createGain(); // 천천히 커졌다 작아지는 부분
  const nodes: AudioNode[] = [source, low, high, swell];
  let lfo: OscillatorNode | null = null;

  const shape = {
    wave: { lowpass: 1100, highpass: 120, base: 1.1, depth: 0.8, period: 8 }, // 밀려왔다 빠지는 '쏴아'
    wind: { lowpass: 1600, highpass: 300, base: 0.9, depth: 0.55, period: 14 }, // 나뭇잎 사이 바람
    rain: { lowpass: 9000, highpass: 1200, base: 0.45, depth: 0, period: 0 }, // 고르게 내리는 비
  }[kind];
  low.type = "lowpass";
  low.frequency.value = shape.lowpass;
  high.type = "highpass";
  high.frequency.value = shape.highpass;
  swell.gain.value = shape.base;

  if (shape.depth > 0) {
    // 느린 떨림(LFO)으로 소리 크기를 흔듭니다: 파도 8초, 바람 14초에 한 번
    lfo = ctx.createOscillator();
    lfo.frequency.value = 1 / shape.period;
    const depth = ctx.createGain();
    depth.gain.value = shape.depth;
    lfo.connect(depth).connect(swell.gain);
    lfo.start();
    nodes.push(lfo, depth);
  }

  source.connect(low).connect(high).connect(swell).connect(master);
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

// 제주 소리: 녹음 파일 없이 브라우저가 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다.
// 처음엔 잡음을 거르기만 했는데 '쏴아' 소리뿐이라 쉬는 느낌이 적어, 물결 · 새소리를 더했습니다 (아래 makeLoop).
// 휴대폰 · 노트북 스피커는 아주 낮은 소리를 거의 못 내서, 모두 들리는 높이(140Hz 이상)로 만듭니다.
// 소리 만들기는 순수 함수라 테스트하고, 소리 연결(AudioContext)은 브라우저에서만 씁니다.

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

// ── 한 바퀴 소리 만들기 (앱 sound.dart 와 같은 방법) ─────────────────────────────
// 한 바퀴를 미리 만들어 되풀이합니다. 모두 순수 함수라 화면 없이 시험합니다.
//   시냇물(wave) 작은 물거품 '보글' 수십 개가 끊임없이(많아졌다 적어졌다) + 아주 옅은 '졸졸' 소리
//   숲(wind)     나뭇잎 스치는 '사락사락'(바람이 불었다 잦아듦) + 이따금 새소리('짹짹' · '삐-요')
//   빗소리(rain) 고르게 내리는 옅은 '쏴-' + 작은 빗방울 '톡톡'(1초에 70개쯤) + 이따금 가까운 '톡'
//               (사용자: '물방울'(0.55~1.1초마다 똑)을 잔잔한 빗소리로 바꿔 달라고 함 → 2026-12-08)
// (잡음을 거른 '쏴아' 소리는 바람처럼 들려서, 물 소리는 물거품 · 물방울 소리를 하나하나 만들어 쌓습니다)
// 종류 이름(wave · wind · rain)은 저장 · 시험에서 쓰므로 그대로 두고, 화면 이름만 사전에서 바꿉니다.
export const LOOP_SECONDS: Record<SoundKind, number> = { wave: 12, wind: 14, rain: 12 };

type Random = () => number;

/** 소리 거르개 (BiquadFilter 와 같은 계산). lowpass: freq 아래만, highpass: 위만 통과 */
export function biquad(x: Float32Array, type: "lowpass" | "highpass", freq: number, sampleRate: number, q = 0.707): Float32Array {
  const f = Math.min(freq, sampleRate * 0.45); // 표본 빠르기 절반을 넘으면 계산이 터집니다
  const w0 = (2 * Math.PI * f) / sampleRate;
  const alpha = Math.sin(w0) / (2 * q);
  const cos = Math.cos(w0);
  const [b0, b1, b2] = type === "lowpass" ? [(1 - cos) / 2, 1 - cos, (1 - cos) / 2] : [(1 + cos) / 2, -(1 + cos), (1 + cos) / 2];
  const a0 = 1 + alpha, a1 = -2 * cos, a2 = 1 - alpha;
  const out = new Float32Array(x.length);
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  for (let i = 0; i < x.length; i++) {
    const y = (b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0;
    x2 = x1; x1 = x[i]; y2 = y1; y1 = y;
    out[i] = y;
  }
  return out;
}

/** 걸러 낸 잡음 한 바퀴. 끝 0.5초를 처음과 겹쳐 섞어 되풀이할 때 '딱' 소리가 나지 않게 합니다. */
function noiseBed(n: number, sampleRate: number, low: number, high: number, random: Random): Float32Array {
  const fade = Math.floor(sampleRate / 2);
  const f = biquad(biquad(whiteNoise(n + fade, random), "lowpass", low, sampleRate), "highpass", high, sampleRate);
  const out = f.slice(0, n);
  for (let i = 0; i < fade; i++) {
    const t = i / fade;
    out[i] = f[i] * t + f[n + i] * (1 - t);
  }
  return scaleRms(out, 1);
}

/** min~max 사이를 천천히 오가는 값 (약 every 표본마다 새 값, 부드럽게 이음). 끝이 처음과 이어져 되풀이해도 매끈합니다. */
export function smoothNoise(n: number, every: number, min: number, max: number, random: Random): Float32Array {
  const m = Math.max(1, Math.round(n / every));
  const points = Array.from({ length: m }, () => min + (max - min) * random());
  const out = new Float32Array(n);
  for (let i = 0; i < n; i++) {
    const pos = (i / n) * m;
    const k = Math.floor(pos);
    const t = (1 - Math.cos(Math.PI * (pos - k))) / 2;
    out[i] = points[k % m] * (1 - t) + points[(k + 1) % m] * t;
  }
  return out;
}

/** 휘는 높이의 짧은 소리를 out 의 at 초에 더합니다 (새소리 · 물거품). 부드럽게 커졌다 작아짐 */
export function addTone(out: Float32Array, sampleRate: number, at: number, seconds: number, from: number, to: number, gain: number, decay = false) {
  const start = Math.floor(at * sampleRate);
  const len = Math.floor(seconds * sampleRate);
  let phase = 0;
  for (let i = 0; i < len && start + i < out.length; i++) {
    const t = i / len;
    phase += (2 * Math.PI * (from + (to - from) * t)) / sampleRate;
    const env = decay ? Math.exp(-t * 6) * Math.min(1, i / (sampleRate * 0.002)) : Math.sin(Math.PI * t) ** 2;
    out[start + i] += Math.sin(phase) * env * gain;
  }
}

/** 새소리 한 마디: '짹짹'(짧게 여러 번) 또는 '삐-요'(두 음 휘파람). 끝나는 시각(초)을 돌려줍니다 */
function birdPhrase(out: Float32Array, sampleRate: number, at: number, random: Random): number {
  if (random() < 0.6) {
    const count = 2 + Math.floor(random() * 4);
    const base = 3000 + random() * 1200;
    let t = at;
    for (let k = 0; k < count; k++) {
      const len = 0.07 + random() * 0.05;
      addTone(out, sampleRate, t, len, base, base + 600 + random() * 500, 1.1);
      t += len + 0.06 + random() * 0.08;
    }
    return t;
  }
  const low = 2400 + random() * 500;
  addTone(out, sampleRate, at, 0.28, low + 150, low, 1);
  addTone(out, sampleRate, at + 0.33, 0.32, low * 1.3, low * 1.26, 1);
  return at + 0.65;
}

/** 물거품 하나 '보글': 높이가 빠르게 올라가며 사라지는 짧은 소리. 작은 거품일수록 높고 짧고 작게 */
function bubble(out: Float32Array, sampleRate: number, at: number, random: Random) {
  const size = random(); // 0 작은 거품 ~ 1 큰 거품
  const pitch = 2200 - size * 1500; // 700~2200Hz
  const seconds = 0.025 + size * 0.05;
  addTone(out, sampleRate, at, seconds, pitch, pitch * 1.9, 0.25 + size * 0.45, true);
}

/**
 * 물방울 하나 '똑' (at 초에 더함). 진짜 물방울은 물에 닿는 순간 작은 공기 방울이 울리며 높이가 '뾰-옥' 하고 빠르게 올라가고
 * 0.05초 안에 사라집니다. 처음엔 소리를 0.12초 동안 길게 끌어 '삐요' 처럼 들려서, 아주 짧게 · 높이는 위로 휘게 바꿨습니다.
 *   ① 닿는 순간의 짧은 '틱'(잡음 2ms)  ② pitch → pitch×2.5 로 올라가며 빨리 사라지는 맑은 소리
 */
export function addDrop(out: Float32Array, sampleRate: number, at: number, pitch: number, gain: number, random: Random) {
  const start = Math.floor(at * sampleRate);
  const len = Math.floor(0.09 * sampleRate);
  const tick = Math.floor(0.002 * sampleRate);
  let phase = 0;
  for (let i = 0; i < len && start + i < out.length; i++) {
    const sec = i / sampleRate;
    phase += (2 * Math.PI * pitch * 2.5 ** (i / len)) / sampleRate;
    const env = Math.min(1, i / (sampleRate * 0.0008)) * Math.exp(-sec / 0.022);
    let v = Math.sin(phase) * env;
    if (i < tick) v += (random() * 2 - 1) * 0.25 * (1 - i / tick);
    out[start + i] += v * gain;
  }
}

/** 크기 맞추기: 평균 크기를 target 에 맞추되, 가장 큰 값이 peak 를 넘지 않게 (드문드문 나는 소리가 찢어지지 않게) */
export function fitLevel(x: Float32Array, target: number, peak = 0.9): Float32Array {
  let sum = 0, max = 0;
  for (const v of x) {
    sum += v * v;
    max = Math.max(max, Math.abs(v));
  }
  const rms = Math.sqrt(sum / Math.max(1, x.length));
  if (rms === 0) return x;
  const k = Math.min(target / rms, peak / max);
  return x.map((v) => v * k);
}

function scaleRms(x: Float32Array, target: number): Float32Array {
  let sum = 0;
  for (const v of x) sum += v * v;
  const rms = Math.sqrt(sum / Math.max(1, x.length));
  if (rms === 0) return x;
  return x.map((v) => (v * target) / rms);
}

/** 듣기 좋은 크기로: 평균 크기(RMS)를 target 에 맞추고, 튀는 부분은 부드럽게 눌러(tanh) -1 ~ 1 안에 둡니다 */
export function loudness(x: Float32Array, target: number): Float32Array {
  return scaleRms(x, target).map((v) => Math.tanh(v));
}

/** 한 바퀴 소리 (-1 ~ 1). 되풀이해 틀면 이어지는 소리가 됩니다 */
export function makeLoop(kind: SoundKind, sampleRate: number, random: Random = Math.random, target = 0.2): Float32Array {
  const seconds = LOOP_SECONDS[kind];
  const n = seconds * sampleRate;
  if (kind === "rain") {
    // 잔잔한 빗소리: 밝게 거른 옅은 '쏴-'(4초쯤마다 아주 조금 세졌다 약해짐) 위에
    // 작은 빗방울 '톡'(addDrop 을 높고 아주 작게) 1초에 70개쯤, 그중 5% 는 가까이 떨어지는 조금 큰 '톡'
    const hiss = noiseBed(n, sampleRate, 6000, 800, random);
    const swell = smoothNoise(n, sampleRate * 4, 0.8, 1, random);
    const out = hiss.map((v, i) => v * swell[i] * 0.1);
    for (let t = random() * 0.02; t < seconds - 0.12; t += -Math.log(1 - random() * 0.999) / 70) {
      const near = random() < 0.05;
      const pitch = near ? 1300 + random() * 500 : 2000 + random() * 1600;
      addDrop(out, sampleRate, t, pitch, near ? 0.16 + random() * 0.06 : 0.04 + random() * 0.08, random);
    }
    return fitLevel(out, target);
  }

  if (kind === "wind") {
    // 나뭇잎: 높은 '사락' 소리를 바람(2초쯤마다 세기가 바뀜) · 잎 떨림(1/15초쯤)으로 흔듦
    const leaves = noiseBed(n, sampleRate, 6000, 1500, random);
    const gust = smoothNoise(n, sampleRate * 2, 0.2, 1, random);
    const flutter = smoothNoise(n, sampleRate / 15, 0.5, 1, random);
    const out = leaves.map((v, i) => v * gust[i] * flutter[i] * 0.6);
    // 새소리: 한 바퀴 안에서만 (끝을 넘지 않아 이음매에 걸리지 않음)
    let t = 0.8 + random() * 1.5;
    while (t < seconds - 1.5) t = birdPhrase(out, sampleRate, t, random) + 1.8 + random() * 2.5;
    return loudness(out, target);
  }

  // 시냇물: 옅은 '졸졸' 위로 물거품이 1초에 15~45개 (물살이 0.7초쯤마다 세졌다 약해짐)
  const trickle = noiseBed(n, sampleRate, 7000, 1800, random);
  const flow = smoothNoise(n, sampleRate * 0.7, 0.35, 1, random);
  const out = trickle.map((v, i) => v * flow[i] * 0.05);
  for (let t = random() * 0.05; t < seconds - 0.1; ) {
    bubble(out, sampleRate, t, random);
    const rate = 15 + 30 * flow[Math.floor(t * sampleRate)];
    t += -Math.log(1 - random() * 0.999) / rate; // 고르지 않게(자연스럽게) 다음 거품
  }
  return fitLevel(out, target);
}

/** 고른 소리를 틉니다. 돌려받은 stop() 으로 끕니다. master 는 소리 크기 조절용 GainNode */
export function playSound(ctx: AudioContext, master: GainNode, kind: SoundKind): Playing {
  const data = makeLoop(kind, ctx.sampleRate);
  const buffer = ctx.createBuffer(1, data.length, ctx.sampleRate);
  buffer.copyToChannel(data as Float32Array<ArrayBuffer>, 0);
  const source = ctx.createBufferSource();
  source.buffer = buffer;
  source.loop = true;
  source.connect(master);
  source.start();
  return {
    stop() {
      try {
        source.stop();
      } catch {
        // 이미 멈춘 경우
      }
      source.disconnect();
    },
  };
}

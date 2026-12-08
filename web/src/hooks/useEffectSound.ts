"use client";

// 귤 까기 효과음을 트는 곳. 소리 만들기는 lib/effects.ts(순수 함수).
// 숨 고르기 소리도 있었지만 사용자가 빼 달라고 해서(2026-12-08) 지웠습니다.
// 켜고 끄는 스위치 값은 여기 모듈 안에 한 번만 둡니다.
// 브라우저는 사람이 직접 누르기 전에는 소리를 못 내게 하므로, 누르는 순간 unlock() 으로 오디오를 엽니다.
import { useSyncExternalStore } from "react";
import { makePeelSound, type PeelKind } from "@/lib/effects";
import { setPlaybackAudioSession } from "@/lib/sound";

let on = true;
const listeners = new Set<() => void>();
let ctx: AudioContext | null = null;
let master: GainNode | null = null;
const peelCache: Partial<Record<PeelKind, AudioBuffer[]>> = {};

function audio(): AudioContext | null {
  if (ctx) return ctx;
  if (typeof window === "undefined") return null;
  const Ctx = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
  if (!Ctx) return null;
  try {
    ctx = new Ctx();
    master = ctx.createGain();
    master.gain.value = 0.8;
    master.connect(ctx.destination);
  } catch {
    ctx = null;
  }
  return ctx;
}

function toBuffer(c: AudioContext, data: Float32Array): AudioBuffer {
  const buffer = c.createBuffer(1, data.length, c.sampleRate);
  buffer.copyToChannel(data as Float32Array<ArrayBuffer>, 0);
  return buffer;
}

/** 누르는 순간에 불러 오디오를 엽니다 (아이폰은 이때가 아니면 소리를 막음) */
export function unlockEffects() {
  if (!on) return;
  setPlaybackAudioSession();
  void audio()?.resume().catch(() => {});
}

/** 껍질 · 알맹이 소리 한 번. 같은 소리만 되풀이되지 않게 3가지를 만들어 두고 돌려 씁니다 */
export function playPeel(kind: PeelKind) {
  const c = on ? audio() : null;
  if (!c || !master) return;
  try {
    const list = (peelCache[kind] ??= Array.from({ length: 3 }, () => toBuffer(c, makePeelSound(kind, c.sampleRate))));
    const source = c.createBufferSource();
    source.buffer = list[Math.floor(Math.random() * list.length)];
    source.playbackRate.value = 0.9 + Math.random() * 0.2; // 조금씩 다른 높이로
    source.connect(master);
    source.start();
  } catch {
    // 소리를 못 내도 귤 까기는 그대로
  }
}

/** 효과음 켜고 끄기 */
export function setEffectsOn(value: boolean) {
  on = value;
  if (on) unlockEffects();
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  return () => listeners.delete(l);
}

/** 효과음이 켜져 있는지 */
export function useEffectSound() {
  const enabled = useSyncExternalStore(subscribe, () => on, () => true);
  return { enabled, toggle: () => setEffectsOn(!on) };
}

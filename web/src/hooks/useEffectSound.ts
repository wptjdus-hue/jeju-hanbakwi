"use client";

// 귤멍 효과음(귤 까기 · 숨 고르기)을 트는 곳. 소리 만들기는 lib/effects.ts(순수 함수).
// 켜고 끄는 스위치는 하나라서, 귤 까기에서 끄면 숨 고르기 소리도 꺼집니다(여기 모듈 안에 한 번만 둠).
// 브라우저는 사람이 직접 누르기 전에는 소리를 못 내게 하므로, 누르는 순간 unlock() 으로 오디오를 엽니다.
import { useSyncExternalStore } from "react";
import { BREATH_CYCLE } from "@/lib/rest";
import { makeBreathLoop, makePeelSound, type PeelKind } from "@/lib/effects";
import { setPlaybackAudioSession } from "@/lib/sound";

let on = true;
const listeners = new Set<() => void>();
let ctx: AudioContext | null = null;
let master: GainNode | null = null;
const peelCache: Partial<Record<PeelKind, AudioBuffer[]>> = {};
let breathBuffer: AudioBuffer | null = null;
let breathStartedAt: number | null = null; // 숨 고르기를 시작한 시각(Date.now) — 다시 켤 때 박자를 맞추려고
let breathSource: AudioBufferSourceNode | null = null;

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

function playBreathFrom(startedAt: number) {
  const c = audio();
  if (!c || !master) return;
  try {
    breathBuffer ??= toBuffer(c, makeBreathLoop(c.sampleRate));
    const source = c.createBufferSource();
    source.buffer = breathBuffer;
    source.loop = true;
    source.connect(master);
    // 이미 지난 시간만큼 건너뛰어 원의 박자와 맞춤
    source.start(0, (((Date.now() - startedAt) / 1000) % BREATH_CYCLE + BREATH_CYCLE) % BREATH_CYCLE);
    breathSource = source;
  } catch {
    breathSource = null;
  }
}

function stopBreathSound() {
  try {
    breathSource?.stop();
    breathSource?.disconnect();
  } catch {
    // 이미 멈춤
  }
  breathSource = null;
}

/** 숨 고르기 소리 시작: startedAt(Date.now) 부터 박자를 셉니다 */
export function startBreath(startedAt: number) {
  stopBreathSound();
  breathStartedAt = startedAt;
  if (on) playBreathFrom(startedAt);
}

export function stopBreath() {
  breathStartedAt = null;
  stopBreathSound();
}

/** 효과음 켜고 끄기. 숨 고르기 중에 켜면 지금 박자부터 다시 납니다 */
export function setEffectsOn(value: boolean) {
  on = value;
  if (!on) stopBreathSound();
  else {
    unlockEffects();
    if (breathStartedAt !== null && !breathSource) playBreathFrom(breathStartedAt);
  }
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  return () => listeners.delete(l);
}

/** 효과음이 켜져 있는지 (귤 까기 · 숨 고르기 화면이 함께 봄) */
export function useEffectSound() {
  const enabled = useSyncExternalStore(subscribe, () => on, () => true);
  return { enabled, toggle: () => setEffectsOn(!on) };
}

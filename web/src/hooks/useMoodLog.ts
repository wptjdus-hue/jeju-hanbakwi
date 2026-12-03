"use client";

// 쉼 전후 기분: 쉬기 전 기분(이번에 쉬는 동안만, sessionStorage)과 지난 기록(이 기기, localStorage).
// 귤멍 모드 화면의 위 · 아래 두 카드가 같은 값을 보도록 브라우저 저장소를 함께 구독합니다.
import { useCallback, useMemo, useSyncExternalStore } from "react";
import { MOOD_LOG_KEY, addRecord, parseLog, type MoodLevel, type MoodRecord } from "@/lib/mood";

const BEFORE_KEY = "gyulmeong.mood.before";
const EVENT = "gyulmeong-mood-change";

// 저장소가 막힌 브라우저(사생활 보호 모드 등)에서도 화면이 죽지 않게 — 그때는 켜 둔 동안만 기억
const memory = new Map<string, string>();
function read(kind: "local" | "session", key: string): string | null {
  try {
    return (kind === "local" ? window.localStorage : window.sessionStorage).getItem(key);
  } catch {
    return memory.get(key) ?? null;
  }
}
function write(kind: "local" | "session", key: string, value: string | null) {
  try {
    const s = kind === "local" ? window.localStorage : window.sessionStorage;
    if (value === null) s.removeItem(key);
    else s.setItem(key, value);
  } catch {
    if (value === null) memory.delete(key);
    else memory.set(key, value);
  }
  window.dispatchEvent(new Event(EVENT));
}

function subscribe(onChange: () => void) {
  window.addEventListener(EVENT, onChange);
  return () => window.removeEventListener(EVENT, onChange);
}

export function useMoodLog() {
  // 서버에서 처음 그릴 때는 기록 없음 → 브라우저에서 읽은 뒤 바뀝니다 (글자로 받아야 매번 같은 값)
  const rawLog = useSyncExternalStore(subscribe, () => read("local", MOOD_LOG_KEY), () => null);
  const rawBefore = useSyncExternalStore(subscribe, () => read("session", BEFORE_KEY), () => null);

  const log = useMemo(() => parseLog(rawLog), [rawLog]);
  const before = rawBefore ? (Number(rawBefore) as MoodLevel) : null;

  const setBefore = useCallback((level: MoodLevel | null) => {
    write("session", BEFORE_KEY, level === null ? null : String(level));
  }, []);

  /** 쉬고 난 뒤 기분을 고르면 기록을 남기고, 남긴 기록을 돌려줍니다 */
  const finish = useCallback(
    (after: MoodLevel): MoodRecord | null => {
      if (before === null) return null;
      const record: MoodRecord = { at: new Date().toISOString(), before, after };
      write("local", MOOD_LOG_KEY, JSON.stringify(addRecord(log, record)));
      write("session", BEFORE_KEY, null);
      return record;
    },
    [before, log],
  );

  const clear = useCallback(() => write("local", MOOD_LOG_KEY, null), []);

  return { log, before, setBefore, finish, clear };
}

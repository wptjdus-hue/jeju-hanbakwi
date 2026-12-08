"use client";

// 찜 목록: 로그인 전에는 이 기기(localStorage), 로그인하면 계정(useAccountSaves)에 저장합니다.
// 카드 · 상세 · 내 찜 화면이 같은 값을 보도록 함께 구독합니다.
import { useCallback, useMemo, useSyncExternalStore } from "react";
import { toggleAccountFavorite, useAccountSaves, usesAccount } from "@/hooks/useAccountSaves";
import { FAVORITES_KEY, favKey, parseFavorites, toggleFavorite, type FavoriteKind } from "@/lib/favorites";

const EVENT = "gyulmeong-favorites-change";

// 저장소가 막힌 브라우저(사생활 보호 모드 등)에서도 화면이 죽지 않게 — 그때는 켜 둔 동안만 기억
let memory: string | null = null;
function read(): string | null {
  try {
    return window.localStorage.getItem(FAVORITES_KEY);
  } catch {
    return memory;
  }
}
function write(value: string) {
  try {
    window.localStorage.setItem(FAVORITES_KEY, value);
  } catch {
    memory = value;
  }
  window.dispatchEvent(new Event(EVENT));
}

function subscribe(onChange: () => void) {
  window.addEventListener(EVENT, onChange);
  window.addEventListener("storage", onChange); // 다른 탭에서 바꿔도 따라옴
  return () => {
    window.removeEventListener(EVENT, onChange);
    window.removeEventListener("storage", onChange);
  };
}

/** 로그인할 때 계정에 합칠 브라우저 찜 */
export function localFavorites(): string[] {
  return parseFavorites(read());
}

/** 계정에 합친 뒤 브라우저 찜 비우기 */
export function clearLocalFavorites() {
  write("[]");
}

export function useFavorites() {
  // 서버에서 처음 그릴 때는 찜 없음 → 브라우저에서 읽은 뒤 바뀝니다
  const raw = useSyncExternalStore(subscribe, read, () => null);
  const localList = useMemo(() => parseFavorites(raw), [raw]);
  const account = useAccountSaves();
  const online = usesAccount(account);
  const list = online ? account.favorites : localList;

  const isFavorite = useCallback((kind: FavoriteKind, id: string | number) => list.includes(favKey(kind, id)), [list]);
  const toggle = useCallback(
    (kind: FavoriteKind, id: string | number) => {
      if (online) void toggleAccountFavorite(favKey(kind, id));
      else write(JSON.stringify(toggleFavorite(parseFavorites(read()), favKey(kind, id))));
    },
    [online],
  );

  // loading: 로그인했고 계정에서 불러오는 중 / account: 계정에 저장 중인지(화면 안내 문구용)
  return { list, isFavorite, toggle, loading: account.status === "loading", account: online };
}

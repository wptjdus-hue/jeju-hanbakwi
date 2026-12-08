"use client";

// 로그인한 동안의 찜 · 장바구니(계정 저장). 카드 · 머리글 · 화면이 같은 값을 보도록 모듈 하나에 두고 함께 구독합니다.
// 흐름: 로그인 → 브라우저에 모인 것을 서버에 합치기(startAccount) → 이후 바꿀 때마다 서버에 저장.
// 화면에 먼저 반영하고(기다리지 않게) 서버 저장이 실패하면 되돌린 뒤 saveFailed 로 알립니다.
// 합치기에 실패하면(서버 꺼짐 등) status = "error" → useFavorites · useCart 는 브라우저 저장으로 계속 동작합니다.
import { useSyncExternalStore } from "react";
import { mergeMySaves, setMyCartQty, setMyFavorite, type Saves } from "@/lib/api";
import { addToCart, setQty, type Cart } from "@/lib/cart";
import { toggleFavorite } from "@/lib/favorites";

export type AccountStatus = "off" | "loading" | "ready" | "error";
export type AccountState = { status: AccountStatus; favorites: string[]; cart: Cart; saveFailed: boolean };

const OFF: AccountState = { status: "off", favorites: [], cart: {}, saveFailed: false };

let state: AccountState = OFF;
let token: string | null = null;
let userId: string | null = null;
const listeners = new Set<() => void>();

function set(next: Partial<AccountState>) {
  state = { ...state, ...next };
  listeners.forEach((listener) => listener());
}

/** 로그인됐을 때 부릅니다. local: 브라우저에 모인 것, clearLocal: 합치기에 성공하면 브라우저 것을 비우는 함수.
 *  같은 사람의 토큰만 새로 받은 경우(자동 갱신)에는 토큰만 바꿉니다. */
export async function startAccount(nextToken: string, nextUserId: string, local: Saves, clearLocal: () => void) {
  token = nextToken;
  if (userId === nextUserId && (state.status === "loading" || state.status === "ready")) return;
  userId = nextUserId;
  set({ status: "loading", favorites: [], cart: {}, saveFailed: false });
  try {
    const saves = await mergeMySaves(nextToken, local);
    if (userId !== nextUserId) return; // 기다리는 사이 로그아웃했거나 다른 계정으로 바뀜
    clearLocal(); // 계정에 들어갔으니 브라우저 것은 비웁니다 (로그아웃 뒤 남의 기기에 남지 않게)
    set({ status: "ready", favorites: saves.favorites, cart: saves.cart });
  } catch {
    if (userId === nextUserId) set({ status: "error" });
  }
}

/** 로그아웃했을 때. 다시 브라우저 저장으로 돌아갑니다. */
export function stopAccount() {
  token = null;
  userId = null;
  set(OFF);
}

export async function toggleAccountFavorite(key: string) {
  if (state.status !== "ready" || !token) return;
  const on = !state.favorites.includes(key);
  set({ favorites: toggleFavorite(state.favorites, key), saveFailed: false });
  try {
    await setMyFavorite(token, key, on);
  } catch {
    // 되돌리기: 그 사이 다른 것을 눌렀어도 이 하나만 원래대로
    const now = state.favorites.includes(key);
    set({ favorites: now === on ? toggleFavorite(state.favorites, key) : state.favorites, saveFailed: true });
  }
}

async function saveQty(id: string, next: Cart) {
  if (!token) return;
  const before = state.cart[id] ?? 0;
  set({ cart: next, saveFailed: false });
  try {
    await setMyCartQty(token, id, next[id] ?? 0);
  } catch {
    set({ cart: setQty(state.cart, id, before), saveFailed: true });
  }
}

export function addAccountCart(id: string) {
  if (state.status === "ready") return saveQty(id, addToCart(state.cart, id));
}

export function changeAccountCart(id: string, qty: number) {
  if (state.status === "ready") return saveQty(id, setQty(state.cart, id, qty));
}

/** 알림을 닫을 때 */
export function dismissSaveFailed() {
  set({ saveFailed: false });
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export function getAccountState(): AccountState {
  return state;
}

export function useAccountSaves(): AccountState {
  return useSyncExternalStore(subscribe, getAccountState, () => OFF);
}

/** 계정 쪽 값을 화면에 쓸지: 불러오는 중이거나 준비됐을 때. (error · off 이면 브라우저 저장) */
export function usesAccount(s: AccountState): boolean {
  return s.status === "loading" || s.status === "ready";
}

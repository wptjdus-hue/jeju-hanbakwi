"use client";

// 장바구니: 로그인 전에는 이 기기(localStorage), 로그인하면 계정(useAccountSaves)에 저장합니다.
// 카드 · 머리글 · 장바구니 화면이 같은 값을 보도록 함께 구독합니다.
import { useCallback, useMemo, useSyncExternalStore } from "react";
import { addAccountCart, changeAccountCart, useAccountSaves, usesAccount } from "@/hooks/useAccountSaves";
import { CART_KEY, addToCart, cartCount, parseCart, setQty, type Cart } from "@/lib/cart";

const EVENT = "gyulmeong-cart-change";

// 저장소가 막힌 브라우저(사생활 보호 모드 등)에서도 화면이 죽지 않게 — 그때는 켜 둔 동안만 기억
let memory: string | null = null;
function read(): string | null {
  try {
    return window.localStorage.getItem(CART_KEY);
  } catch {
    return memory;
  }
}
function write(value: string) {
  try {
    window.localStorage.setItem(CART_KEY, value);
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

/** 로그인할 때 계정에 합칠 브라우저 장바구니 */
export function localCart(): Cart {
  return parseCart(read());
}

/** 계정에 합친 뒤 브라우저 장바구니 비우기 */
export function clearLocalCart() {
  write("{}");
}

export function useCart() {
  // 서버에서 처음 그릴 때는 빈 장바구니 → 브라우저에서 읽은 뒤 바뀝니다
  const raw = useSyncExternalStore(subscribe, read, () => null);
  const localCartValue = useMemo(() => parseCart(raw), [raw]);
  const account = useAccountSaves();
  const online = usesAccount(account);
  const cart = online ? account.cart : localCartValue;
  const count = cartCount(cart);

  const add = useCallback(
    (id: string) => (online ? void addAccountCart(id) : write(JSON.stringify(addToCart(parseCart(read()), id)))),
    [online],
  );
  const change = useCallback(
    (id: string, qty: number) => (online ? void changeAccountCart(id, qty) : write(JSON.stringify(setQty(parseCart(read()), id, qty)))),
    [online],
  );

  // loading: 로그인했고 계정에서 불러오는 중 / account: 계정에 저장 중인지(화면 안내 문구용)
  return { cart, count, add, change, loading: account.status === "loading", account: online };
}

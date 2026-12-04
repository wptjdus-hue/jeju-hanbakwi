"use client";

// 장바구니: 이 기기(localStorage)에 저장하고, 카드 · 머리글 · 장바구니 화면이 같은 값을 보도록 함께 구독합니다.
import { useCallback, useMemo, useSyncExternalStore } from "react";
import { CART_KEY, addToCart, cartCount, parseCart, setQty } from "@/lib/cart";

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

export function useCart() {
  // 서버에서 처음 그릴 때는 빈 장바구니 → 브라우저에서 읽은 뒤 바뀝니다
  const raw = useSyncExternalStore(subscribe, read, () => null);
  const cart = useMemo(() => parseCart(raw), [raw]);
  const count = cartCount(cart);

  const add = useCallback((id: string) => write(JSON.stringify(addToCart(parseCart(read()), id))), []);
  const change = useCallback((id: string, qty: number) => write(JSON.stringify(setQty(parseCart(read()), id, qty))), []);

  return { cart, count, add, change };
}

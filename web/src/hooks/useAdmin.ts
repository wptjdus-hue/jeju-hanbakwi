"use client";

// 관리자 키 기억 · 확인과 제품 만들기 · 고치기 · 지우기.
// 키는 이 탭(sessionStorage)에만 둡니다 — 탭을 닫으면 잊어서, 공용 PC 에 남지 않게.
import { useCallback, useSyncExternalStore } from "react";
import { checkAdmin, createProduct, deleteProduct, updateProduct } from "@/lib/api";
import type { ProductInput } from "@/lib/admin";

const KEY = "gyulmeong-admin-token";
const EVENT = "gyulmeong-admin-change";

// 저장소가 막힌 브라우저(사생활 보호 모드 등)에서는 켜 둔 동안만 기억
let memory: string | null = null;
function readToken(): string | null {
  try {
    return window.sessionStorage.getItem(KEY);
  } catch {
    return memory;
  }
}
function writeToken(token: string | null) {
  try {
    if (token) window.sessionStorage.setItem(KEY, token);
    else window.sessionStorage.removeItem(KEY);
  } catch {
    memory = token;
  }
  window.dispatchEvent(new Event(EVENT));
}
function subscribe(onChange: () => void) {
  window.addEventListener(EVENT, onChange);
  return () => window.removeEventListener(EVENT, onChange);
}

export function useAdmin() {
  // 새로 고침해도 같은 탭이면 다시 넣지 않게 (서버 렌더링 때는 저장소가 없으니 null)
  const token = useSyncExternalStore(subscribe, readToken, () => null);

  /** 키가 맞는지 서버에 물어보고, 맞으면 기억합니다. 틀리면 ApiError 를 던집니다. */
  const login = useCallback(async (value: string) => {
    await checkAdmin(value);
    writeToken(value);
  }, []);

  const logout = useCallback(() => writeToken(null), []);

  /** id 가 있으면 고치기, 없으면 만들기 */
  const save = useCallback(
    (input: ProductInput, id?: number) => {
      if (!token) return Promise.reject(new Error("no token"));
      return id === undefined ? createProduct(token, input) : updateProduct(token, id, input);
    },
    [token],
  );

  const remove = useCallback((id: number) => (token ? deleteProduct(token, id) : Promise.reject(new Error("no token"))), [token]);

  return { token, login, logout, save, remove };
}

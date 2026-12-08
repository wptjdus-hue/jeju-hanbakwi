import { beforeEach, describe, expect, it, vi } from "vitest";

// 서버 없이: lib/api 의 /me 함수를 가짜로 바꿔 "합치기 · 저장 · 실패하면 되돌리기"만 봅니다.
vi.mock("@/lib/api", () => ({ mergeMySaves: vi.fn(), setMyFavorite: vi.fn(), setMyCartQty: vi.fn() }));

import * as api from "@/lib/api";
import {
  addAccountCart,
  changeAccountCart,
  getAccountState,
  startAccount,
  stopAccount,
  toggleAccountFavorite,
  usesAccount,
} from "./useAccountSaves";

const merge = vi.mocked(api.mergeMySaves);
const setFav = vi.mocked(api.setMyFavorite);
const setQty = vi.mocked(api.setMyCartQty);

beforeEach(() => {
  stopAccount();
  vi.clearAllMocks();
  setFav.mockResolvedValue(undefined);
  setQty.mockResolvedValue({ product_id: "x", qty: 1 });
});

async function login(favorites: string[] = [], cart: Record<string, number> = {}) {
  merge.mockResolvedValueOnce({ favorites, cart });
  await startAccount("token-1", "user-1", { favorites: [], cart: {} }, () => {});
}

describe("로그인하면 브라우저 것을 계정에 합치기", () => {
  it("브라우저 것을 보내고, 성공하면 계정 값으로 바꾼 뒤 브라우저 것을 비운다", async () => {
    merge.mockResolvedValueOnce({ favorites: ["stay:1", "program:2"], cart: { A: 3 } });
    const clearLocal = vi.fn();
    const local = { favorites: ["program:2"], cart: { A: 1 } };
    const done = startAccount("token-1", "user-1", local, clearLocal);
    expect(getAccountState().status).toBe("loading");
    expect(usesAccount(getAccountState())).toBe(true);
    await done;
    expect(merge).toHaveBeenCalledWith("token-1", local);
    expect(clearLocal).toHaveBeenCalledOnce();
    expect(getAccountState()).toMatchObject({ status: "ready", favorites: ["stay:1", "program:2"], cart: { A: 3 } });
  });

  it("서버가 꺼져 있으면 error — 브라우저 것은 지우지 않고 브라우저 저장으로 계속", async () => {
    merge.mockRejectedValueOnce(new Error("down"));
    const clearLocal = vi.fn();
    await startAccount("token-1", "user-1", { favorites: ["stay:1"], cart: {} }, clearLocal);
    expect(getAccountState().status).toBe("error");
    expect(usesAccount(getAccountState())).toBe(false);
    expect(clearLocal).not.toHaveBeenCalled();
  });

  it("같은 사람의 토큰만 바뀌면(자동 갱신) 다시 합치지 않는다", async () => {
    await login(["stay:1"]);
    await startAccount("token-2", "user-1", { favorites: [], cart: {} }, () => {});
    expect(merge).toHaveBeenCalledOnce();
    await toggleAccountFavorite("stay:2");
    expect(setFav).toHaveBeenCalledWith("token-2", "stay:2", true); // 새 토큰으로 저장
  });

  it("기다리는 사이 로그아웃하면 늦게 온 답을 버린다", async () => {
    let answer: (v: api.Saves) => void = () => {};
    merge.mockReturnValueOnce(new Promise((r) => (answer = r)));
    const clearLocal = vi.fn();
    const done = startAccount("token-1", "user-1", { favorites: [], cart: {} }, clearLocal);
    stopAccount();
    answer({ favorites: ["stay:1"], cart: {} });
    await done;
    expect(getAccountState()).toMatchObject({ status: "off", favorites: [] });
    expect(clearLocal).not.toHaveBeenCalled();
  });
});

describe("로그인한 동안 바꾸기", () => {
  it("찜: 화면에 먼저 반영하고 서버에 저장", async () => {
    await login(["stay:1"]);
    await toggleAccountFavorite("stay:1");
    expect(setFav).toHaveBeenCalledWith("token-1", "stay:1", false);
    expect(getAccountState().favorites).toEqual([]);
  });

  it("찜 저장이 실패하면 되돌리고 saveFailed", async () => {
    await login(["stay:1"]);
    setFav.mockRejectedValueOnce(new Error("down"));
    await toggleAccountFavorite("program:9");
    expect(getAccountState()).toMatchObject({ favorites: ["stay:1"], saveFailed: true });
  });

  it("장바구니: 담기는 +1, 수량 0 은 빼기", async () => {
    await login([], { A: 2 });
    await addAccountCart("A");
    expect(setQty).toHaveBeenLastCalledWith("token-1", "A", 3);
    await changeAccountCart("A", 0);
    expect(setQty).toHaveBeenLastCalledWith("token-1", "A", 0);
    expect(getAccountState().cart).toEqual({});
  });

  it("장바구니 저장이 실패하면 원래 수량으로", async () => {
    await login([], { A: 2 });
    setQty.mockRejectedValueOnce(new Error("down"));
    await changeAccountCart("A", 5);
    expect(getAccountState()).toMatchObject({ cart: { A: 2 }, saveFailed: true });
  });

  it("로그아웃하면 계정 값을 비우고, 바꾸기는 서버를 부르지 않는다", async () => {
    await login(["stay:1"], { A: 1 });
    stopAccount();
    expect(getAccountState()).toMatchObject({ status: "off", favorites: [], cart: {} });
    await toggleAccountFavorite("stay:2");
    await addAccountCart("B");
    expect(setFav).not.toHaveBeenCalled();
    expect(setQty).not.toHaveBeenCalled();
  });
});

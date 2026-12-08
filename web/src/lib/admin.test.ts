import { afterEach, describe, expect, it, vi } from "vitest";
import { EMPTY_FORM, adminErrorMessage, formToInput, productToForm, toggleBenefit } from "./admin";
import { API_URL, ApiError, checkAdmin, createProduct, deleteProduct, listProducts, updateProduct } from "./api";
import { appendPage } from "./cursor";
import type { WellnessProduct } from "./wellness";

afterEach(() => {
  vi.unstubAllGlobals();
});

const product = (id: number, extra: Partial<WellnessProduct> = {}): WellnessProduct => ({
  id, source_id: `JH${id}`, kind: "tea", title: `제품${id}`, overview: "", how_to: "", benefits: ["수면"],
  intensity: "static", social: "solo", price: 1000, rating: null, image_url: null, image_credit: null, ...extra,
});

describe("커서 '더 보기' 잇기", () => {
  it("앞 목록 뒤에 새 쪽을 잇고, 겹친 id 는 한 번만", () => {
    const merged = appendPage([product(1), product(2)], { items: [product(2), product(3)], next_cursor: 3 });
    expect(merged.map((p) => p.id)).toEqual([1, 2, 3]);
  });
});

describe("관리자 입력 칸 ↔ 서버 값", () => {
  it("빈 이름 · 틀린 가격 · 틀린 주소는 막는다", () => {
    expect(formToInput({ ...EMPTY_FORM, title: "  " })).toEqual({ error: "제품 이름을 넣어 주세요." });
    expect(formToInput({ ...EMPTY_FORM, title: "차", price: "-1" })).toHaveProperty("error");
    expect(formToInput({ ...EMPTY_FORM, title: "차", price: "1.5" })).toHaveProperty("error");
    expect(formToInput({ ...EMPTY_FORM, title: "차", buy_url: "javascript:alert(1)" })).toHaveProperty("error");
  });

  it("가격의 쉼표 · '원'을 지우고, 비우면 가격 모름(null), 빈 글자는 null", () => {
    const ok = formToInput({ ...EMPTY_FORM, title: " 제주 귤피차 ", price: "12,000원", buy_url: "https://mall.ejeju.net/x" });
    expect(ok).toEqual({
      input: { ...EMPTY_FORM, title: "제주 귤피차", price: 12000, brand: null, buy_url: "https://mall.ejeju.net/x", image_url: null },
    });
    const unknown = formToInput({ ...EMPTY_FORM, title: "차" });
    expect("input" in unknown && unknown.input.price).toBeNull();
  });

  it("제품 → 입력 칸 → 서버 값으로 되돌리면 같은 값", () => {
    const p = product(5, { price: null, brand: "귤멍", benefits: ["수면", "모르는효과"] });
    const form = productToForm(p);
    expect(form.price).toBe("");
    expect(form.benefits).toEqual(["수면"]);
    const back = formToInput(form);
    expect("input" in back && back.input).toMatchObject({ title: "제품5", price: null, brand: "귤멍" });
  });

  it("효과 칩은 눌렀다 다시 누르면 빠진다", () => {
    expect(toggleBenefit([], "수면")).toEqual(["수면"]);
    expect(toggleBenefit(["수면", "활력"], "수면")).toEqual(["활력"]);
  });

  it("상태 번호마다 할 일을 알려 주는 문구", () => {
    expect(adminErrorMessage(new ApiError(401, ""))).toBe("관리자 키가 맞지 않아요.");
    expect(adminErrorMessage(new ApiError(503, ""))).toContain("ADMIN_TOKEN");
    expect(adminErrorMessage(new ApiError(0, ""))).toContain("연결");
    expect(adminErrorMessage(new Error())).toBe("알 수 없는 오류가 났어요.");
  });
});

describe("제품 목록 · 관리자 주소 (lib/api.ts)", () => {
  const ok = (body: unknown, status = 200) => vi.fn().mockImplementation(async () => new Response(status === 204 ? null : JSON.stringify(body), { status }));

  it("검색어 · 커서 · 개수를 쿼리로 보낸다 (비운 값은 보내지 않음)", async () => {
    const fetchMock = ok({ items: [], next_cursor: null, limit: 20 });
    vi.stubGlobal("fetch", fetchMock);
    await listProducts({ q: "귤", cursor: 20, limit: 20, benefit: null });
    expect(fetchMock.mock.calls[0][0]).toBe(`${API_URL}/wellness/products?q=%EA%B7%A4&cursor=20&limit=20`);
  });

  it("관리자 주소는 X-Admin-Token 머리글과 알맞은 방법으로 부른다", async () => {
    const fetchMock = ok(product(1));
    vi.stubGlobal("fetch", fetchMock);
    await checkAdmin("key");
    await createProduct("key", { ...EMPTY_FORM, title: "차", price: 0, brand: null, buy_url: null, image_url: null });
    await updateProduct("key", 7, { ...EMPTY_FORM, title: "차", price: 0, brand: null, buy_url: null, image_url: null });
    const calls = fetchMock.mock.calls.map(([url, init]) => [url, init?.method ?? "GET", init?.headers["X-Admin-Token"]]);
    expect(calls).toEqual([
      [`${API_URL}/admin/check`, "GET", "key"],
      [`${API_URL}/admin/products`, "POST", "key"],
      [`${API_URL}/admin/products/7`, "PUT", "key"],
    ]);
  });

  it("지우기의 204(본문 없음)도 오류 없이 끝나고, 401 은 ApiError", async () => {
    vi.stubGlobal("fetch", ok(null, 204));
    await expect(deleteProduct("key", 3)).resolves.toBeUndefined();
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response("{}", { status: 401 })));
    await expect(checkAdmin("wrong")).rejects.toMatchObject({ status: 401 });
  });
});

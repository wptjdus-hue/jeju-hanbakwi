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

describe("관리자 AI 미리보기 · 결과 문구", () => {
  it("고치기는 바뀌는 칸만 '전 → 후' 로 보여 준다", async () => {
    const { changedFields } = await import("./admin");
    const before = product(1, { price: 12000, benefits: ["수면"] });
    const after = { ...productToForm(before), price: 9900, benefits: ["수면", "활력"] as ("수면" | "활력")[], brand: null, buy_url: null, image_url: null };
    expect(changedFields(before, after)).toEqual(["가격: 12,000원 → 9,900원", "효과: 수면 → 수면, 활력"]);
    expect(changedFields(before, { ...after, price: null })).toContain("가격: 12,000원 → 가격 모름");
    expect(changedFields(undefined, after)).toEqual([]);
  });

  it("적용 결과를 한 줄로, 서버 오류 코드는 할 일을 알려 줌", async () => {
    const { aiResultText } = await import("./admin");
    expect(aiResultText({ created: 1, updated: 2, deleted: 0, skipped: 1 })).toBe("AI 변경안을 적용했어요: 1개 만듦 · 2개 고침 · 1개 건너뜀(그 사이 없어짐)");
    expect(aiResultText({ created: 0, updated: 0, deleted: 0, skipped: 0 })).toContain("바뀐 것 없음");
    expect(adminErrorMessage(new ApiError(503, "", "no_server_key"))).toContain("GEMINI_API_KEY");
    expect(adminErrorMessage(new ApiError(502, "", "ai_error"))).toContain("AI 가 답하지 못했어요");
  });

  it("plan · apply 는 관리자 머리글과 함께 POST 한다", async () => {
    const { planAdminAi, applyAdminAi } = await import("./api");
    const fetchMock = vi.fn().mockImplementation(async () => new Response(JSON.stringify({ summary: "", actions: [] }), { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);
    await planAdminAi("key", "정리해줘");
    await applyAdminAi("key", [{ op: "delete", id: 3, title: "차", product: null, reason: "" }]);
    const [[planUrl, planInit], [applyUrl, applyInit]] = fetchMock.mock.calls;
    expect([planUrl, planInit.method, planInit.headers["X-Admin-Token"], JSON.parse(planInit.body)]).toEqual([`${API_URL}/admin/ai/plan`, "POST", "key", { message: "정리해줘" }]);
    expect([applyUrl, JSON.parse(applyInit.body).actions[0].id]).toEqual([`${API_URL}/admin/ai/apply`, 3]);
  });
});

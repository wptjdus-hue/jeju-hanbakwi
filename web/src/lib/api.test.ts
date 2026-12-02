import { afterEach, describe, expect, it, vi } from "vitest";
import { API_URL, ApiError, listSpots } from "./api";

// 진짜 서버 없이, fetch 를 가짜로 바꿔 "어느 주소를 부르는지"와 "실패를 어떻게 알리는지"만 봅니다.
afterEach(() => {
  vi.unstubAllGlobals();
});

describe("listSpots (GET /spots)", () => {
  it("개수를 쿼리로 보내고, 서버 응답을 그대로 돌려준다", async () => {
    const body = { items: [{ id: 1, title: "성산일출봉" }], total: 12, page: 1, size: 6 };
    const fetchMock = vi.fn().mockResolvedValue(new Response(JSON.stringify(body), { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);

    await expect(listSpots({ size: 6 })).resolves.toEqual(body);
    expect(fetchMock.mock.calls[0][0]).toBe(`${API_URL}/spots?size=6`);
  });

  it("서버가 꺼져 있으면 상태 0 의 ApiError", async () => {
    vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new TypeError("Failed to fetch")));
    await expect(listSpots()).rejects.toMatchObject({ name: "ApiError", status: 0 });
  });

  it("서버 오류는 그 상태 번호의 ApiError", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response("{}", { status: 500 })));
    const error = await listSpots().catch((e) => e);
    expect(error).toBeInstanceOf(ApiError);
    expect(error.status).toBe(500);
  });
});

import { afterEach, describe, expect, it, vi } from "vitest";
import { API_URL, ApiError, getChatUsage, listSpots, sendChat } from "./api";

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

describe("sendChat (POST /chat)", () => {
  it("기기 id 머리글을 붙이고, 본인 키가 있으면 X-Gemini-Key 도 보낸다", async () => {
    const fetchMock = vi.fn().mockImplementation(async () => new Response(JSON.stringify({ answer: "네", picks: [] }), { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);
    await sendChat({ message: "쉬고 싶어요", history: [], lang: "ko" }, "client-0001", "my-key");
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe(`${API_URL}/chat`);
    expect(init.method).toBe("POST");
    expect(init.headers).toMatchObject({ "X-Client-Id": "client-0001", "X-Gemini-Key": "my-key" });

    await sendChat({ message: "a", history: [], lang: "ko" }, "client-0001", null);
    expect(fetchMock.mock.calls[1][1].headers).not.toHaveProperty("X-Gemini-Key");
  });

  it("서버가 알려 준 까닭(detail.code)을 ApiError.code 로 넘긴다", async () => {
    const body = { detail: { code: "free_limit", message: "무료 질문을 모두 썼어요" } };
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response(JSON.stringify(body), { status: 429 })));
    const error = await sendChat({ message: "a", history: [], lang: "ko" }, "client-0001").catch((e) => e);
    expect(error).toMatchObject({ status: 429, code: "free_limit" });
  });

  it("남은 횟수는 키 없이 기기 id 로만 묻는다", async () => {
    const fetchMock = vi.fn().mockResolvedValue(new Response(JSON.stringify({ remaining: 2 }), { status: 200 }));
    vi.stubGlobal("fetch", fetchMock);
    await getChatUsage("client-0001");
    expect(fetchMock.mock.calls[0][0]).toBe(`${API_URL}/chat/usage`);
    expect(fetchMock.mock.calls[0][1].headers).toEqual({ "Content-Type": "application/json", "X-Client-Id": "client-0001" });
  });
});

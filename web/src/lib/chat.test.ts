import { describe, expect, it } from "vitest";
import { CLIENT_ID_KEY, canSend, chatErrorKey, courseHref, clientId, looksLikeKey, maskKey, pickHref, toHistory, type ChatMessage, type ChatPick } from "./chat";

function memStore(init: Record<string, string> = {}) {
  const m = new Map(Object.entries(init));
  return { getItem: (k: string) => m.get(k) ?? null, setItem: (k: string, v: string) => void m.set(k, v), map: m };
}

const pick = (kind: ChatPick["kind"], extra: Partial<ChatPick> = {}): ChatPick => ({
  kind, id: 7, source_id: "X", title: "숲결 편백", reason: "", image_url: null, lat: 33.4, lng: 126.5, ...extra,
});

describe("toHistory — 서버로 보낼 이전 대화", () => {
  it("최근 6개만, 각 600자까지, 추천은 빼고 role · text 만", () => {
    const msgs: ChatMessage[] = Array.from({ length: 9 }, (_, i) => ({ role: i % 2 ? "assistant" : "user", text: `${i}`.repeat(i === 8 ? 700 : 1), picks: [] }));
    const h = toHistory(msgs);
    expect(h).toHaveLength(6);
    expect(h[0]).toEqual({ role: "assistant", text: "3" });
    expect(h[5].text).toHaveLength(600);
  });
});

describe("canSend", () => {
  it("빈칸과 500자 넘는 글은 보내지 않는다", () => {
    expect(canSend("   ")).toBe(false);
    expect(canSend("잠이 안 와요")).toBe(true);
    expect(canSend("가".repeat(501))).toBe(false);
  });
});

describe("clientId — 이 브라우저의 기기 id", () => {
  it("처음이면 만들어 기억하고, 다음에는 같은 id", () => {
    const s = memStore();
    const first = clientId(s, () => "abcd-1234-efgh");
    expect(first).toBe("abcd-1234-efgh");
    expect(clientId(s, () => "other-id-0000")).toBe("abcd-1234-efgh");
  });
  it("저장된 값이 이상하면 새로 만든다", () => {
    const s = memStore({ [CLIENT_ID_KEY]: "<script>" });
    expect(clientId(s, () => "fresh-id-0001")).toBe("fresh-id-0001");
  });
});

describe("본인 키", () => {
  it("모양만 가볍게 확인하고, 보일 때는 가린다", () => {
    expect(looksLikeKey("짧음")).toBe(false);
    expect(looksLikeKey("AIzaSyA-1234567890abcdefghij")).toBe(true);
    expect(maskKey("AIzaSyA-1234567890abcdefghij")).toBe("AIza••••ghij");
    expect(maskKey("abc")).toBe("••••");
  });
});

describe("pickHref — 추천을 누르면 갈 곳", () => {
  it("프로그램 · 숙소는 상세, 카페 · 뷰티는 지도", () => {
    expect(pickHref(pick("program"))).toEqual({ href: "/wellness/7", external: false });
    expect(pickHref(pick("stay"))).toEqual({ href: "/stays/7", external: false });
    expect(pickHref(pick("beauty")).href).toContain("query=33.4,126.5");
    expect(pickHref(pick("place", { lat: null, lng: null })).href).toContain(encodeURIComponent("숲결 편백"));
  });
});

describe("chatErrorKey — 서버 오류 code → 화면 문구", () => {
  it("까닭마다 다른 안내", () => {
    expect(chatErrorKey(0, undefined)).toBe("chat.error.connect");
    expect(chatErrorKey(429, "free_limit")).toBe("chat.error.free_limit");
    expect(chatErrorKey(429, "too_fast")).toBe("chat.error.too_fast");
    expect(chatErrorKey(400, "bad_key")).toBe("chat.error.bad_key");
    expect(chatErrorKey(503, "server_key_error")).toBe("chat.error.no_server_key");
    expect(chatErrorKey(502, "ai_error")).toBe("chat.error.ai");
  });
});

describe("courseHref — 이대로 하루 코스 만들기", () => {
  it("추천들의 분류를 겹치지 않게 모아 코스 주소로, 분류가 없으면 null", () => {
    const picks = [pick("program", { category: "forest" }), pick("beauty", { category: "forest" }), pick("stay", { category: "sea" })];
    expect(courseHref(picks)).toBe("/course?prefer=forest,sea&from=chat");
    expect(courseHref([pick("place", { category: null })])).toBeNull();
    expect(courseHref([])).toBeNull();
  });
});

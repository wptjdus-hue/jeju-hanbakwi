// 귤멍 쉼 도우미(챗봇) — 화면 없이 테스트할 수 있는 계산만 모았습니다.
// 서버 부르기는 lib/api.ts 의 sendChat · getChatUsage 가 합니다.
import type { CareHotline } from "./care";
import type { ContentKind } from "./i18n";

export type ChatRole = "user" | "assistant";
export type ChatTurn = { role: ChatRole; text: string };
export type ChatPickKind = "program" | "stay" | "place" | "beauty";

export type ChatPick = {
  kind: ChatPickKind;
  id: number;
  source_id: string;
  title: string;
  category?: string | null; // 웰니스 분류 (forest · sea ...)
  reason: string;
  image_url: string | null;
  lat: number | null;
  lng: number | null;
};

export type ChatUsage = { free_limit: number; used: number; remaining: number; own_key: boolean };

export type ChatReply = {
  answer: string;
  picks: ChatPick[];
  hotlines: CareHotline[];
  source: "ai" | "care";
  usage: ChatUsage | null;
};

export type ChatRequest = { message: string; history: ChatTurn[]; lang: string };

// 화면의 한 말풍선. 도우미 답이면 추천 · 상담 전화도 함께 가집니다.
export type ChatMessage = { role: ChatRole; text: string; picks?: ChatPick[]; hotlines?: CareHotline[] };

// 서버 규칙과 같은 값 (docs/api.md)
export const MAX_MESSAGE = 500;
export const MAX_HISTORY = 6;
export const MAX_TURN_TEXT = 600;

// 브라우저에 기억하는 이름. 키는 이 브라우저에만 두고 서버는 저장하지 않습니다.
export const CLIENT_ID_KEY = "gyulmeong.chat.client";
export const OWN_KEY_KEY = "gyulmeong.chat.key";

const CLIENT_ID_RE = /^[A-Za-z0-9-]{8,64}$/;

/** 질문 예시 칩 (사전 키) */
export const SUGGESTIONS = ["chat.suggest.tired", "chat.suggest.friends", "chat.suggest.budget", "chat.suggest.rain"] as const;

/** 서버로 보낼 이전 대화: 최근 6개, 각 600자까지 */
export function toHistory(messages: ChatMessage[]): ChatTurn[] {
  return messages.slice(-MAX_HISTORY).map((m) => ({ role: m.role, text: m.text.slice(0, MAX_TURN_TEXT) }));
}

/** 보낼 수 있는 질문인지 (빈칸 · 너무 긴 글은 안 됨) */
export function canSend(text: string): boolean {
  const trimmed = text.trim();
  return trimmed.length > 0 && trimmed.length <= MAX_MESSAGE;
}

type Store = Pick<Storage, "getItem" | "setItem">;

/** 이 브라우저의 무작위 기기 id. 처음이면 만들어 기억합니다 (무료 횟수를 세는 데만 씀) */
export function clientId(store: Store, make: () => string = () => crypto.randomUUID()): string {
  const saved = store.getItem(CLIENT_ID_KEY);
  if (saved && CLIENT_ID_RE.test(saved)) return saved;
  const id = make();
  store.setItem(CLIENT_ID_KEY, id);
  return id;
}

/** 본인 키 모양만 가볍게 확인 (진짜 맞는지는 Gemini 가 판단 → 400 bad_key) */
export function looksLikeKey(key: string): boolean {
  return /^[A-Za-z0-9_.-]{20,200}$/.test(key.trim());
}

/** 화면에 보일 때 키는 앞 4자 · 뒤 4자만 */
export function maskKey(key: string): string {
  return key.length <= 8 ? "••••" : `${key.slice(0, 4)}••••${key.slice(-4)}`;
}

/** 추천 하나를 누르면 갈 곳: 프로그램 · 숙소는 상세 화면, 카페 · 뷰티는 지도 */
export function pickHref(pick: ChatPick): { href: string; external: boolean } {
  if (pick.kind === "program") return { href: `/wellness/${pick.id}`, external: false };
  if (pick.kind === "stay") return { href: `/stays/${pick.id}`, external: false };
  const query = pick.lat !== null && pick.lng !== null ? `${pick.lat},${pick.lng}` : encodeURIComponent(pick.title);
  return { href: `https://www.google.com/maps/search/?api=1&query=${query}`, external: true };
}

/** 추천들의 분류를 모아 '이대로 하루 코스 만들기' 주소로. 분류가 하나도 없으면 null (버튼을 숨김) */
export function courseHref(picks: ChatPick[]): string | null {
  const cats = [...new Set(picks.map((p) => p.category).filter((c): c is string => !!c))];
  return cats.length === 0 ? null : `/course?prefer=${cats.join(",")}&from=chat`;
}

/** 추천 종류 → 번역 데이터 종류 (lib/i18n 의 content) */
export const PICK_CONTENT: Record<ChatPickKind, ContentKind> = {
  program: "programs",
  stay: "stays",
  place: "places",
  beauty: "beauty",
};

/** 서버 오류 code → 화면 문구 사전 키 */
export function chatErrorKey(status: number, code: string | undefined) {
  if (status === 0) return "chat.error.connect" as const;
  switch (code) {
    case "free_limit":
      return "chat.error.free_limit" as const;
    case "too_fast":
      return "chat.error.too_fast" as const;
    case "bad_key":
      return "chat.error.bad_key" as const;
    case "no_server_key":
    case "server_key_error":
      return "chat.error.no_server_key" as const;
    default:
      return "chat.error.ai" as const;
  }
}

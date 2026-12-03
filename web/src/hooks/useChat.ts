"use client";

// 쉼 도우미 대화의 상태와 서버 부르기. 화면(app/chat/page.tsx)은 이 훅이 주는 값만 그립니다.
import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from "react";
import { ApiError, getChatUsage, sendChat } from "@/lib/api";
import { OWN_KEY_KEY, canSend, chatErrorKey, clientId, toHistory, type ChatMessage, type ChatUsage } from "@/lib/chat";

// localStorage 가 막힌 브라우저(사생활 보호 모드 등)에서도 화면이 죽지 않게
function store(): Pick<Storage, "getItem" | "setItem" | "removeItem"> {
  try {
    window.localStorage.getItem("x");
    return window.localStorage;
  } catch {
    const mem = new Map<string, string>();
    return { getItem: (k) => mem.get(k) ?? null, setItem: (k, v) => void mem.set(k, v), removeItem: (k) => void mem.delete(k) };
  }
}

// 저장한 본인 키: 서버에서 처음 그릴 때는 없음(null), 브라우저에서 읽은 뒤 바뀝니다 (I18nProvider 의 언어와 같은 방식)
const KEY_EVENT = "gyulmeong-chat-key";
function subscribeKey(onChange: () => void) {
  window.addEventListener(KEY_EVENT, onChange);
  return () => window.removeEventListener(KEY_EVENT, onChange);
}
const readKey = () => store().getItem(OWN_KEY_KEY);
function writeKey(key: string | null) {
  if (key) store().setItem(OWN_KEY_KEY, key);
  else store().removeItem(OWN_KEY_KEY);
  window.dispatchEvent(new Event(KEY_EVENT));
}

export type ChatErrorKey = ReturnType<typeof chatErrorKey>;

export function useChat(lang: string) {
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<ChatErrorKey | null>(null);
  const [usage, setUsage] = useState<ChatUsage | null>(null);
  const ownKey = useSyncExternalStore(subscribeKey, readKey, () => null);
  const id = useRef<string>("");

  // 처음 한 번: 기기 id 를 꺼내고, 남은 무료 횟수를 물어봅니다 (서버가 꺼져 있으면 그냥 넘어감)
  useEffect(() => {
    id.current = clientId(store());
    getChatUsage(id.current).then(setUsage).catch(() => {});
  }, []);

  const send = useCallback(
    async (text: string) => {
      const message = text.trim();
      if (!canSend(message) || busy) return;
      const history = toHistory(messages);
      setMessages((prev) => [...prev, { role: "user", text: message }]);
      setBusy(true);
      setError(null);
      try {
        const reply = await sendChat({ message, history, lang }, id.current, ownKey);
        setMessages((prev) => [...prev, { role: "assistant", text: reply.answer, picks: reply.picks, hotlines: reply.hotlines }]);
        if (reply.usage) setUsage(reply.usage);
      } catch (e) {
        const key = e instanceof ApiError ? chatErrorKey(e.status, e.code) : chatErrorKey(-1, undefined);
        setError(key);
        // 무료 횟수를 다 썼으면 남은 수도 0 으로 맞춥니다
        if (key === "chat.error.free_limit") setUsage((u) => (u ? { ...u, used: u.free_limit, remaining: 0 } : u));
      } finally {
        setBusy(false);
      }
    },
    [busy, messages, lang, ownKey],
  );

  const saveKey = useCallback((key: string) => {
    writeKey(key.trim());
    setError(null);
  }, []);

  const clearKey = useCallback(() => {
    writeKey(null);
  }, []);

  const reset = useCallback(() => {
    setMessages([]);
    setError(null);
  }, []);

  return { messages, busy, error, usage, ownKey, send, saveKey, clearKey, reset };
}

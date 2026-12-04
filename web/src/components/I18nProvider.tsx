"use client";

// 화면 전체가 함께 쓰는 "지금 언어". 고른 언어는 브라우저(localStorage)에 기억해 다음에 와도 그대로입니다.
// 서버에서 처음 그릴 때는 늘 한국어로 그리고, 브라우저에서 기억해 둔 언어로 바꿉니다(useSyncExternalStore).
// → 서버와 브라우저의 첫 화면이 같아서 hydration 오류가 나지 않습니다.
import { createContext, useCallback, useContext, useEffect, useMemo, useSyncExternalStore } from "react";
import { usePathname } from "next/navigation";
import {
  content as contentOf,
  formatDuration,
  formatPrice,
  isLang,
  label as labelOf,
  LANGS,
  serverMessage,
  tabTitle,
  translate,
  words as wordsOf,
  type ContentKind,
  type Lang,
  type MessageKey,
} from "@/lib/i18n";

const STORAGE_KEY = "jeju-lang";
const EVENT = "jeju-lang-change";

function readLang(): Lang {
  try {
    const saved = window.localStorage.getItem(STORAGE_KEY);
    return isLang(saved) ? saved : "ko";
  } catch {
    return "ko"; // 개인 정보 보호 모드 등에서 저장소를 못 쓰면 한국어
  }
}

function subscribe(onChange: () => void) {
  window.addEventListener(EVENT, onChange);
  window.addEventListener("storage", onChange); // 다른 탭에서 바꿔도 따라감
  return () => {
    window.removeEventListener(EVENT, onChange);
    window.removeEventListener("storage", onChange);
  };
}

type Params = Record<string, string | number>;

function makeApi(lang: Lang, setLang: (lang: Lang) => void) {
  return {
    lang,
    setLang,
    /** 화면 문구 */
    t: (key: MessageKey, params?: Params) => translate(lang, key, params),
    /** 슬라이더 1~5 설명 다섯 낱말 */
    words: (key: MessageKey) => wordsOf(lang, key),
    /** 사전에 있으면 번역, 없으면 그대로 (계절 · 테마 · 난이도 · 효과 ...) */
    label: (prefix: string, value: string) => labelOf(lang, prefix, value),
    price: (value: number | null) => formatPrice(lang, value),
    duration: (value: string) => formatDuration(lang, value),
    /** 서버 문장 코드 → 이 언어 문장 (코드가 없으면 서버의 한국어 문장) */
    server: (code: string | undefined, fallback: string, params?: Params) => serverMessage(lang, code, fallback, params),
    /** 데이터 번역 (없으면 null → 원래 값) */
    content: (kind: ContentKind, id: string | number) => contentOf(lang, kind, id),
  };
}

export type I18n = ReturnType<typeof makeApi>;

const I18nContext = createContext<I18n>(makeApi("ko", () => {}));

export function I18nProvider({ children }: { children: React.ReactNode }) {
  const lang = useSyncExternalStore(subscribe, readLang, () => "ko" as Lang);

  const setLang = useCallback((next: Lang) => {
    try {
      window.localStorage.setItem(STORAGE_KEY, next);
    } catch {
      // 저장하지 못해도 이번 화면에서는 바꿔 보여 줍니다
    }
    window.dispatchEvent(new Event(EVENT));
  }, []);

  // <html lang="..."> 도 맞춰 화면 읽기 프로그램 · 번역기가 언어를 알게 합니다.
  useEffect(() => {
    document.documentElement.lang = LANGS.find((l) => l.id === lang)?.htmlLang ?? "ko";
  }, [lang]);

  // 브라우저 탭 제목도 지금 언어로. 서버가 미리 정한 제목(한국어)은 화면을 옮길 때 Next.js 가 다시 써 넣으므로,
  // <head> 의 바뀜을 지켜보다가 다르면 지금 언어의 제목으로 되돌립니다. (같으면 건드리지 않아 무한 반복이 없습니다)
  const pathname = usePathname();
  useEffect(() => {
    const wanted = tabTitle(lang, pathname);
    if (!wanted) return;
    const apply = () => {
      if (document.title !== wanted) document.title = wanted;
    };
    apply();
    const observer = new MutationObserver(apply);
    observer.observe(document.head, { childList: true, subtree: true, characterData: true });
    return () => observer.disconnect();
  }, [lang, pathname]);

  const api = useMemo(() => makeApi(lang, setLang), [lang, setLang]);
  return <I18nContext.Provider value={api}>{children}</I18nContext.Provider>;
}

export function useI18n(): I18n {
  return useContext(I18nContext);
}

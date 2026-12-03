"use client";

// 귤멍 쉼 도우미(챗봇): 컨디션 · 기분을 말하면 귤멍 DB 에 있는 쉼을 최대 3개 골라 줍니다.
// 무료 질문은 기기(브라우저) · IP 마다 3번, 그다음은 내 Gemini 키를 넣어 계속 씁니다.
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { ExternalLink, HeartHandshake, KeyRound, MapPin, MessageCircleHeart, Phone, RotateCcw, Send, Sparkles } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { LogoMark } from "@/components/Logo";
import { btnOutline, btnPrimary, chip, inputClass } from "@/components/ui";
import { useChat } from "@/hooks/useChat";
import { telHref } from "@/lib/care";
import { MAX_MESSAGE, PICK_CONTENT, SUGGESTIONS, courseHref, looksLikeKey, maskKey, pickHref, type ChatMessage, type ChatPick } from "@/lib/chat";

// 서버의 상담 전화 code → 번역 문구 (마음 돌봄 화면과 같은 사전)
const HOTLINE_KEY = {
  emergency: "care.hotline.emergency",
  suicide: "care.hotline.suicide",
  crisis: "care.hotline.crisis",
  youth: "care.hotline.youth",
} as const;

// 이 오류들이 나면 '내 키' 상자를 펼쳐 보여 줍니다
const KEY_ERRORS = ["chat.error.free_limit", "chat.error.no_server_key", "chat.error.bad_key"];

export default function ChatPage() {
  const { t, lang } = useI18n();
  const chat = useChat(lang);
  const [text, setText] = useState("");
  const endRef = useRef<HTMLDivElement>(null);

  // 새 말풍선이 생기면 맨 아래로
  useEffect(() => {
    endRef.current?.scrollIntoView?.({ behavior: "smooth", block: "end" });
  }, [chat.messages.length, chat.busy]);

  const submit = (value: string) => {
    if (!value.trim()) return;
    chat.send(value);
    setText("");
  };
  const tooLong = text.trim().length > MAX_MESSAGE;
  const usage = chat.usage;

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <header className="space-y-2">
        <p className="flex items-center gap-2 text-sm font-semibold text-secondary">
          <MessageCircleHeart size={18} aria-hidden="true" />
          {t("chat.title")}
        </p>
        <h1 className="title-page">{t("chat.sub")}</h1>
        <p className="text-sm text-muted" aria-live="polite">
          {chat.ownKey ? t("chat.own_key_on") : usage ? t("chat.remaining", { n: usage.remaining, limit: usage.free_limit }) : null}
        </p>
      </header>

      <section aria-label={t("chat.title")} className="space-y-4 rounded-card border border-line bg-surface p-4 md:p-6">
        <Bubble role="assistant" text={t("chat.hello")} />

        {chat.messages.length === 0 && (
          <div className="flex flex-wrap gap-2" role="group" aria-label={t("chat.placeholder")}>
            {SUGGESTIONS.map((key) => (
              <button key={key} type="button" className={chip(false)} disabled={chat.busy} onClick={() => submit(t(key))}>
                {t(key)}
              </button>
            ))}
          </div>
        )}

        <ol className="space-y-4" aria-live="polite">
          {chat.messages.map((m, i) => (
            <li key={i}>
              <MessageView message={m} />
            </li>
          ))}
        </ol>

        {chat.busy && (
          <p role="status" className="flex items-center gap-2 text-sm text-muted">
            <span className="size-2.5 animate-pulse rounded-full bg-accent" aria-hidden="true" />
            {t("chat.thinking")}
          </p>
        )}
        {chat.error && (
          <p role="alert" className="rounded-card bg-accent/10 p-3 text-sm text-accent-dark">
            {t(chat.error)}
          </p>
        )}
        <div ref={endRef} />

        <form
          className="flex items-end gap-2 border-t border-line pt-4"
          onSubmit={(e) => {
            e.preventDefault();
            if (!tooLong) submit(text);
          }}
        >
          <label className="sr-only" htmlFor="chat-input">
            {t("chat.placeholder")}
          </label>
          <textarea
            id="chat-input"
            rows={2}
            value={text}
            onChange={(e) => setText(e.target.value)}
            onKeyDown={(e) => {
              // Enter 는 보내기, Shift+Enter 는 줄 바꿈 (한글 조합 중에는 보내지 않음)
              if (e.key === "Enter" && !e.shiftKey && !e.nativeEvent.isComposing) {
                e.preventDefault();
                if (!tooLong) submit(text);
              }
            }}
            placeholder={t("chat.placeholder")}
            className="min-h-12 flex-1 resize-none rounded-card border border-line bg-surface px-4 py-3 text-sm placeholder:text-muted"
          />
          <button type="submit" className={btnPrimary} disabled={chat.busy || !text.trim() || tooLong} aria-label={t("chat.send")}>
            <Send size={16} aria-hidden="true" />
            <span className="hidden sm:inline">{t("chat.send")}</span>
          </button>
        </form>
        {tooLong && <p className="text-xs text-red-700">{t("chat.too_long", { max: MAX_MESSAGE })}</p>}

        <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-muted">
          <span>{t("chat.disclaimer")}</span>
          {chat.messages.length > 0 && (
            <button type="button" onClick={chat.reset} className="inline-flex items-center gap-1 font-semibold text-secondary hover:underline">
              <RotateCcw size={13} aria-hidden="true" />
              {t("chat.reset")}
            </button>
          )}
        </div>
      </section>

      <KeyBox
        open={!!chat.error && KEY_ERRORS.includes(chat.error)}
        ownKey={chat.ownKey}
        onSave={chat.saveKey}
        onClear={chat.clearKey}
      />
    </div>
  );
}

function Bubble({ role, text }: { role: "user" | "assistant"; text: string }) {
  if (role === "user") {
    return <p className="ml-auto w-fit max-w-[85%] whitespace-pre-wrap rounded-card rounded-br-md bg-primary px-4 py-2.5 text-sm text-white">{text}</p>;
  }
  return (
    <div className="flex items-start gap-2.5">
      <span className="mt-0.5 shrink-0" aria-hidden="true">
        <LogoMark size={30} />
      </span>
      <p className="max-w-[85%] whitespace-pre-wrap rounded-card rounded-tl-md bg-sand px-4 py-2.5 text-sm text-ink ring-1 ring-line">{text}</p>
    </div>
  );
}

function MessageView({ message: m }: { message: ChatMessage }) {
  const { t } = useI18n();
  return (
    <div className="space-y-3">
      <Bubble role={m.role} text={m.text} />
      {m.picks && m.picks.length > 0 && (
        <ul className="grid gap-3 pl-10 sm:grid-cols-3">
          {m.picks.map((p) => (
            <PickCard key={`${p.kind}-${p.id}`} pick={p} />
          ))}
        </ul>
      )}
      {m.picks && courseHref(m.picks) && (
        <div className="pl-10">
          <Link href={courseHref(m.picks)!} className="inline-flex items-center gap-1.5 rounded-pill bg-plum/10 px-4 py-2 text-sm font-semibold text-plum hover:bg-plum/15">
            <Sparkles size={15} aria-hidden="true" />
            {t("chat.to_course")} →
          </Link>
        </div>
      )}
      {m.hotlines && m.hotlines.length > 0 && (
        <div className="space-y-2 pl-10">
          <ul className="grid gap-2 sm:grid-cols-2">
            {m.hotlines.map((h) => (
              <li key={h.code}>
                <a
                  href={telHref(h.number)}
                  aria-label={t("care.call", { number: h.number })}
                  className="flex items-center gap-3 rounded-card border border-line bg-surface p-3 hover:bg-sand"
                >
                  <Phone size={18} className="text-primary" aria-hidden="true" />
                  <span className="text-lg font-extrabold">{h.number}</span>
                  <span className="text-xs text-muted">{h.code in HOTLINE_KEY ? t(HOTLINE_KEY[h.code as keyof typeof HOTLINE_KEY]) : h.label}</span>
                </a>
              </li>
            ))}
          </ul>
          <Link href="/care" className="inline-flex items-center gap-1.5 text-sm font-semibold text-secondary hover:underline">
            <HeartHandshake size={15} aria-hidden="true" />
            {t("chat.crisis_more")}
          </Link>
        </div>
      )}
    </div>
  );
}

function PickCard({ pick }: { pick: ChatPick }) {
  const { t, content } = useI18n();
  const title = content(PICK_CONTENT[pick.kind], pick.source_id)?.title ?? pick.title;
  const { href, external } = pickHref(pick);
  const inner = (
    <>
      {pick.image_url && (
        // 외부 사진(Unsplash 등)이라 next/image 대신 img
        <img src={pick.image_url} alt="" className="h-24 w-full rounded-t-card object-cover" loading="lazy" />
      )}
      <span className="block space-y-1 p-3">
        <span className="block font-bold leading-snug">{title}</span>
        {pick.reason && <span className="block text-xs text-muted">{pick.reason}</span>}
        <span className="inline-flex items-center gap-1 pt-1 text-xs font-semibold text-secondary">
          {external ? <MapPin size={12} aria-hidden="true" /> : null}
          {external ? t("chat.map") : t("chat.open")}
          {external && <ExternalLink size={11} aria-hidden="true" />}
        </span>
      </span>
    </>
  );
  const cls = "card-lift block overflow-hidden rounded-card border border-line bg-surface";
  return (
    <li>
      {external ? (
        <a href={href} target="_blank" rel="noopener noreferrer" className={cls}>
          {inner}
        </a>
      ) : (
        <Link href={href} className={cls}>
          {inner}
        </Link>
      )}
    </li>
  );
}

function KeyBox({ open, ownKey, onSave, onClear }: { open: boolean; ownKey: string | null; onSave: (k: string) => void; onClear: () => void }) {
  const { t } = useI18n();
  const [value, setValue] = useState("");
  const [invalid, setInvalid] = useState(false);

  return (
    // 무료 횟수를 다 쓰면 저절로 펼쳐집니다 (key 를 바꿔 details 를 다시 그림)
    <details key={open ? "open" : "closed"} open={open || undefined} className="rounded-card border border-line bg-surface p-4">
      <summary className="flex cursor-pointer items-center gap-2 font-semibold">
        <KeyRound size={16} className="text-accent" aria-hidden="true" />
        {t("chat.key.title")}
      </summary>
      <div className="mt-3 space-y-3 text-sm">
        <p className="text-muted">{t("chat.key.desc")}</p>
        <a href="https://aistudio.google.com/apikey" target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1 font-semibold text-secondary hover:underline">
          {t("chat.key.get")}
          <ExternalLink size={12} aria-hidden="true" />
        </a>
        {ownKey ? (
          <div className="flex flex-wrap items-center gap-3">
            <span className="font-mono text-xs">{t("chat.key.saved", { key: maskKey(ownKey) })}</span>
            <button type="button" className={btnOutline} onClick={onClear}>
              {t("chat.key.clear")}
            </button>
          </div>
        ) : (
          <form
            className="flex flex-wrap gap-2"
            onSubmit={(e) => {
              e.preventDefault();
              if (!looksLikeKey(value)) return setInvalid(true);
              setInvalid(false);
              onSave(value);
              setValue("");
            }}
          >
            <label htmlFor="own-key" className="sr-only">
              {t("chat.key.placeholder")}
            </label>
            <input
              id="own-key"
              type="password"
              autoComplete="off"
              value={value}
              onChange={(e) => setValue(e.target.value)}
              placeholder={t("chat.key.placeholder")}
              className={`${inputClass} min-w-0 flex-1`}
            />
            <button type="submit" className={btnPrimary} disabled={!value.trim()}>
              {t("chat.key.save")}
            </button>
            {invalid && <p className="w-full text-xs text-red-700">{t("chat.key.invalid")}</p>}
          </form>
        )}
      </div>
    </details>
  );
}

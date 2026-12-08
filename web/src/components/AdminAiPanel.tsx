"use client";

// 관리자: AI 에게 시키기 입력창. 사람이 칸을 채우는 대신 글로 시키면 AI(Gemini)가 변경안을 만들고, 관리자는 미리 보고 적용만.
import { useState } from "react";
import { Sparkles } from "lucide-react";
import { btnOutline, btnPrimary, card, inputClass } from "@/components/ui";
import { useAdminAi } from "@/hooks/useAdminAi";
import { AI_OP_LABEL, adminErrorMessage, aiResultText, changedFields } from "@/lib/admin";
import { formatPrice } from "@/lib/i18n";
import type { WellnessProduct } from "@/lib/wellness";

const EXAMPLES = ["제주 당근주스 15,000원, 활력 효과로 추가해줘", "가격을 모르는 제품을 찾아서 알려줘", "차 종류 제품 소개 글을 한 줄로 다듬어줘"];
const OP_STYLE = { create: "bg-sand text-ink", update: "bg-sand text-ink", delete: "bg-red-50 text-red-700" } as const;

type Props = { token: string; products: WellnessProduct[]; onApplied: () => void };

export function AdminAiPanel({ token, products, onApplied }: Props) {
  const ai = useAdminAi(token);
  const [message, setMessage] = useState("");
  const byId = new Map(products.map((p) => [p.id, p]));
  const count = ai.chosen.filter(Boolean).length;

  async function apply() {
    if (await ai.apply()) {
      setMessage("");
      onApplied();
    }
  }

  return (
    <section className={`${card} space-y-4 p-5`} aria-label="AI 에게 시키기">
      <div>
        <h2 className="flex items-center gap-2 text-lg font-bold">
          <Sparkles size={18} aria-hidden="true" /> AI 에게 시키기
        </h2>
        <p className="text-sm text-muted">할 일을 글로 쓰면 AI 가 제품 변경안을 만들어요. 미리 보고 &lsquo;적용&rsquo;을 눌러야 바뀌어요. 한 번에 10개까지.</p>
      </div>
      <form
        className="space-y-2"
        onSubmit={(e) => {
          e.preventDefault();
          ai.ask(message);
        }}
      >
        <textarea
          className={`${inputClass} rounded-card`}
          rows={3}
          maxLength={500}
          value={message}
          onChange={(e) => setMessage(e.target.value)}
          placeholder="예: 제주 당근주스 15,000원 추가하고, 가격 모르는 차는 가격 모름 그대로 두고 소개만 다듬어줘"
          aria-label="AI 에게 시킬 일"
        />
        <div className="flex flex-wrap gap-2">
          {EXAMPLES.map((ex) => (
            <button key={ex} type="button" className="rounded-pill border border-line px-3 py-1 text-xs text-muted hover:border-primary" onClick={() => setMessage(ex)}>
              {ex}
            </button>
          ))}
        </div>
        <button type="submit" disabled={ai.busy !== null || !message.trim()} className={btnPrimary}>
          {ai.busy === "plan" ? "AI 가 생각하는 중..." : "AI 에게 시키기"}
        </button>
      </form>

      {ai.error ? (
        <p role="alert" className="rounded-card border border-red-200 bg-red-50 p-3 text-sm text-red-700">
          {adminErrorMessage(ai.error)}
        </p>
      ) : null}
      {ai.result ? (
        <p role="status" className="rounded-card border border-line bg-sand p-3 text-sm">
          {aiResultText(ai.result)}
        </p>
      ) : null}

      {ai.plan ? (
        <div className="space-y-3" aria-label="AI 변경안 미리보기">
          <p className="text-sm font-semibold">AI: {ai.plan.summary}</p>
          {ai.plan.actions.length === 0 ? (
            <p className="text-sm text-muted">바꿀 것이 없어요. 시킬 일을 더 구체적으로 써 보세요.</p>
          ) : (
            <ul className="space-y-2">
              {ai.plan.actions.map((a, i) => {
                const before = a.id !== null ? byId.get(a.id) : undefined;
                const changes = a.op === "update" && a.product ? changedFields(before, a.product) : [];
                return (
                  <li key={`${a.op}-${a.id ?? a.title}-${i}`} className="rounded-card border border-line p-3">
                    <label className="flex items-start gap-3">
                      <input type="checkbox" className="mt-1" checked={ai.chosen[i] ?? false} onChange={() => ai.toggle(i)} aria-label={`${AI_OP_LABEL[a.op]} ${a.title}`} />
                      <span className="min-w-0 flex-1 space-y-1 text-sm">
                        <span className="flex flex-wrap items-center gap-2">
                          <span className={`rounded-pill px-2 py-0.5 text-xs font-semibold ${OP_STYLE[a.op]}`}>{AI_OP_LABEL[a.op]}</span>
                          <span className="font-semibold">
                            {a.id !== null ? <span className="mr-1 text-xs text-muted">#{a.id}</span> : null}
                            {a.title}
                          </span>
                        </span>
                        {a.op === "create" && a.product ? (
                          <span className="block text-xs text-muted">
                            {a.product.kind} · {formatPrice("ko", a.product.price)}
                            {a.product.benefits.length ? ` · ${a.product.benefits.join(", ")}` : ""}
                          </span>
                        ) : null}
                        {a.op === "update" && a.product && !before ? (
                          <span className="block text-xs">바뀐 뒤: {a.product.title} · {formatPrice("ko", a.product.price)}</span>
                        ) : null}
                        {changes.map((c) => (
                          <span key={c} className="block text-xs">
                            {c}
                          </span>
                        ))}
                        {a.reason ? <span className="block text-xs text-muted">이유: {a.reason}</span> : null}
                      </span>
                    </label>
                  </li>
                );
              })}
            </ul>
          )}
          <div className="flex gap-2">
            {ai.plan.actions.length ? (
              <button type="button" disabled={ai.busy !== null || count === 0} onClick={apply} className={btnPrimary}>
                {ai.busy === "apply" ? "적용하는 중..." : `고른 ${count}개 적용`}
              </button>
            ) : null}
            <button type="button" onClick={ai.cancel} className={btnOutline}>
              닫기
            </button>
          </div>
        </div>
      ) : null}
    </section>
  );
}

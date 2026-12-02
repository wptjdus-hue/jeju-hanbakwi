"use client";

// 나에게 필요한 쉼 찾기: ① 몸 · 마음 · 관계 상태 체크(질문 8개) → ② 쉼 유형 · 상태 막대
// → ③ [혼자 하는 쉼] · [함께 하는 쉼] 추천(정적/동적 표시) → ④ 이 결과로 하루 코스 만들기
// 답변은 서버에 저장되지 않고, 추천 계산에만 쓰입니다.
import { useRef, useState } from "react";
import Link from "next/link";
import { AlertCircle, ArrowRight, HeartHandshake, Home as HomeIcon, Loader2, Lock, Phone, RotateCcw, Search, User, Users } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { ProductCard } from "@/components/ProductCard";
import { btnOutline, btnPrimary, card, chip } from "@/components/ui";
import { WellnessCard } from "@/components/WellnessCard";
import { errorMessage, findNeeds } from "@/lib/api";
import { courseLink, DEFAULT_NEEDS, NEEDS_GROUPS, SEASONS, type NeedsPick, type NeedsRequest, type NeedsResult } from "@/lib/wellness";

const GROUP_KEYS = ["needs.group_body", "needs.group_mind", "needs.group_relation"] as const;
const GAUGE_KEYS = ["body", "mind", "connect"] as const;

export default function NeedsPage() {
  const { t, words, label } = useI18n();
  const [form, setForm] = useState<NeedsRequest>(DEFAULT_NEEDS);
  const [result, setResult] = useState<NeedsResult | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<unknown>(null);
  const resultRef = useRef<HTMLElement>(null);

  async function submit() {
    setLoading(true);
    setError(null);
    try {
      setResult(await findNeeds(form));
      requestAnimationFrame(() => resultRef.current?.scrollIntoView({ behavior: "smooth", block: "start" }));
    } catch (e) {
      setError(e ?? new Error());
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="space-y-8">
      <section className="rounded-card bg-linear-to-br from-indigo-700 via-violet-700 to-fuchsia-700 px-6 py-8 text-white">
        <p className="flex items-center gap-1.5 text-xs font-semibold tracking-widest text-violet-100">
          <Search size={14} aria-hidden="true" />
          {t("topic.title")}
        </p>
        <h1 className="title-page mt-2">{t("needs.h1")}</h1>
        <p className="mt-2 max-w-xl text-sm text-violet-50/90">{t("needs.lead")}</p>
        <p className="mt-3 inline-flex items-center gap-1 rounded-pill bg-white/15 px-3 py-1 text-xs">
          <Lock size={12} aria-hidden="true" />
          {t("needs.privacy")}
        </p>
      </section>

      <div className="grid gap-4 lg:grid-cols-3">
        {NEEDS_GROUPS.map((group, gi) => (
          <section key={group.title} aria-label={t(GROUP_KEYS[gi])} className={`${card} space-y-5 p-5`}>
            <h2 className="text-lg font-bold">
              <span aria-hidden="true">{group.emoji}</span> {t(GROUP_KEYS[gi])}
            </h2>
            {group.questions.map((q) => {
              const w = words(`needs.w.${q.key}`);
              return (
                <label key={q.key} className="block space-y-2">
                  <span className="flex items-baseline justify-between gap-2">
                    <span className="text-sm font-semibold">{t(`needs.q.${q.key}`)}</span>
                    <span className="shrink-0 text-sm font-bold text-violet-700">{w[form[q.key] - 1]}</span>
                  </span>
                  <input
                    type="range"
                    min={1}
                    max={5}
                    step={1}
                    value={form[q.key]}
                    onChange={(e) => setForm((prev) => ({ ...prev, [q.key]: Number(e.target.value) }))}
                    aria-valuetext={w[form[q.key] - 1]}
                    className="w-full accent-violet-700"
                  />
                  <span className="flex justify-between text-[11px] text-muted">
                    <span>{w[0]}</span>
                    <span>{w[4]}</span>
                  </span>
                </label>
              );
            })}
          </section>
        ))}
      </div>

      <div className="space-y-2">
        <p className="text-sm font-semibold">{t("needs.season")}</p>
        <div className="flex flex-wrap gap-2">
          <button type="button" aria-pressed={form.season === null} onClick={() => setForm((p) => ({ ...p, season: null }))} className={chip(form.season === null)}>
            {t("common.any")}
          </button>
          {SEASONS.map((s) => (
            <button key={s} type="button" aria-pressed={form.season === s} onClick={() => setForm((p) => ({ ...p, season: s }))} className={chip(form.season === s)}>
              {label("season", s)}
            </button>
          ))}
        </div>
      </div>

      <div className="flex flex-wrap items-center gap-3">
        <button type="button" onClick={submit} disabled={loading} className={`${btnPrimary} px-8 py-3 text-base`}>
          {loading ? <Loader2 size={18} className="animate-spin" aria-hidden="true" /> : <Search size={18} aria-hidden="true" />}
          {loading ? t("needs.finding") : t("needs.find")}
        </button>
        <button
          type="button"
          onClick={() => {
            setForm(DEFAULT_NEEDS);
            setResult(null);
          }}
          className={btnOutline}
        >
          <RotateCcw size={16} aria-hidden="true" />
          {t("common.reset")}
        </button>
      </div>

      {error !== null && (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {errorMessage(error, t)}
        </p>
      )}

      {result && <Result result={result} resultRef={resultRef} />}
    </div>
  );
}

function Result({ result, resultRef }: { result: NeedsResult; resultRef: React.RefObject<HTMLElement | null> }) {
  const { t, server, label } = useI18n();
  const typeKey = result.type.id as "connect" | "sunlight" | "release" | "body" | "calm" | "balanced";

  return (
    <section ref={resultRef} aria-label="result" className="scroll-mt-20 space-y-6">
      {result.care && (
        <div role="note" className="space-y-2 rounded-card border border-violet-200 bg-violet-50 p-5">
          <p className="flex items-center gap-2 font-bold text-violet-900">
            <HeartHandshake size={20} aria-hidden="true" />
            {t("needs.care_title")}
          </p>
          <p className="text-sm text-violet-900">{t("needs.care_message")}</p>
          <ul className="space-y-1 text-sm font-semibold text-violet-900">
            {[t("needs.care_crisis"), t("needs.care_suicide")].map((c) => (
              <li key={c} className="flex items-center gap-1.5">
                <Phone size={14} aria-hidden="true" />
                {c}
              </li>
            ))}
          </ul>
          {/* 가까운 공공 상담센터까지 한 번에 */}
          <Link href="/care" className="inline-flex items-center gap-1 pt-1 text-sm font-bold text-violet-900 underline underline-offset-2">
            {t("needs.care_more")} →
          </Link>
        </div>
      )}

      <div className={`${card} space-y-4 p-5 md:p-6`}>
        <p className="text-sm font-semibold text-muted">{t("needs.result_kicker")}</p>
        <h2 className="text-2xl font-extrabold">
          <span aria-hidden="true">{result.type.emoji}</span> {t(`needs.type.${typeKey}`)}
        </h2>
        <p className="text-ink">{t(`needs.desc.${typeKey}`)}</p>

        <div className="grid gap-3 sm:grid-cols-3">
          {result.gauges.map((g, i) => {
            const name = GAUGE_KEYS[i] ? t(`needs.gauge.${GAUGE_KEYS[i]}`) : g.label;
            return (
              <div key={g.label} className="space-y-1">
                <p className="flex justify-between text-sm">
                  <span className="font-semibold">{name}</span>
                  <span className="text-muted">{g.value}</span>
                </p>
                <div className="h-2.5 overflow-hidden rounded-pill bg-line" role="img" aria-label={`${name} ${g.value}`}>
                  <div className="gauge-fill h-full rounded-pill bg-violet-600" style={{ width: `${g.value}%`, animationDelay: `${i * 0.15}s` }} />
                </div>
                <p className="text-[11px] text-muted">{GAUGE_KEYS[i] ? t(`needs.gauge.${GAUGE_KEYS[i]}_hint`) : g.hint}</p>
              </div>
            );
          })}
        </div>

        <ul className="space-y-1 rounded-xl bg-sand p-3 text-sm">
          {result.understood.map((note, i) => (
            <li key={note}>· {server(result.understood_codes?.[i], note)}</li>
          ))}
        </ul>
      </div>

      <div className="grid gap-6 lg:grid-cols-2">
        <PickColumn title={t("needs.col_solo")} hint={t("needs.col_solo_hint")} Icon={User} picks={result.solo} />
        <PickColumn title={t("needs.col_together")} hint={t("needs.col_together_hint")} Icon={Users} picks={result.together} />
      </div>

      {/* 집에서 이어 가는 웰니스: 컨디션에 맞춘 제품 */}
      {result.products && result.products.length > 0 && (
        <section aria-label={t("needs.products_title")} className="space-y-3 rounded-card bg-fuchsia-50/50 p-4 ring-1 ring-fuchsia-100 md:p-5">
          <div className="flex flex-wrap items-end justify-between gap-2">
            <div>
              <h3 className="flex items-center gap-2 text-lg font-bold">
                <HomeIcon size={18} aria-hidden="true" />
                {t("needs.products_title")}
              </h3>
              <p className="text-sm text-muted">{t("needs.products_hint")}</p>
            </div>
            <Link href="/products" className="text-sm font-semibold text-secondary hover:underline">
              {t("needs.to_products")} →
            </Link>
          </div>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
            {result.products.map((pick) => (
              <ProductCard
                key={pick.product.id}
                product={pick.product}
                reason={server(pick.reason_code, pick.reason, {
                  ...pick.reason_params,
                  benefit: pick.reason_params?.benefit ? label("benefit", pick.reason_params.benefit) : "",
                })}
              />
            ))}
          </div>
          <p className="text-[11px] text-muted">{t("products.notice")}</p>
        </section>
      )}

      <div className="flex flex-wrap items-center gap-3">
        <Link href={courseLink(result.course_hint)} className={`${btnPrimary} px-6 py-3`}>
          {t("needs.to_course")}
          <ArrowRight size={16} aria-hidden="true" />
        </Link>
        <Link href="/stays" className={btnOutline}>
          {t("wellness.to_stays")}
        </Link>
        <Link href="/places" className={btnOutline}>
          {t("needs.to_places")}
        </Link>
      </div>

      <p className="rounded-xl bg-sand px-3 py-2 text-xs text-muted">{t("needs.notice")}</p>
    </section>
  );
}

function PickColumn({ title, hint, Icon, picks }: { title: string; hint: string; Icon: typeof User; picks: NeedsPick[] }) {
  const { t, lang, label, server } = useI18n();

  // 서버가 보낸 이유 코드를 지금 언어로. 효과 이름 · 몸 쓰는 정도도 지금 언어로 바꿔 넣습니다.
  function reasonOf(pick: NeedsPick) {
    const params = pick.reason_params ?? {};
    const intensity = params.intensity ? t(`intensity.${params.intensity as "static" | "light" | "active"}`) : "";
    return server(pick.reason_code, pick.reason, {
      ...params,
      benefit: params.benefit ? label("benefit", params.benefit) : "",
      intensity: lang === "en" ? intensity.toLowerCase() : intensity,
    });
  }

  return (
    <section aria-label={title} className="space-y-3">
      <div>
        <h3 className="flex items-center gap-2 text-lg font-bold">
          <Icon size={18} aria-hidden="true" />
          {title}
        </h3>
        <p className="text-sm text-muted">{hint}</p>
      </div>
      {picks.length === 0 ? (
        <p className="text-sm text-muted">{t("needs.col_empty")}</p>
      ) : (
        <ol className="space-y-4">
          {picks.map((pick) => (
            <li key={pick.program.id} className="space-y-1.5">
              <p className="text-sm text-violet-800">💜 {reasonOf(pick)}</p>
              <WellnessCard program={pick.program} />
            </li>
          ))}
        </ol>
      )}
    </section>
  );
}

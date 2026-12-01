"use client";

// 나에게 필요한 쉼 찾기: ① 몸 · 마음 · 관계 상태 체크(질문 8개) → ② 쉼 유형 · 상태 막대
// → ③ [혼자 하는 쉼] · [함께 하는 쉼] 추천(정적/동적 표시) → ④ 이 결과로 하루 코스 만들기
// 답변은 서버에 저장되지 않고, 추천 계산에만 쓰입니다.
import { useRef, useState } from "react";
import Link from "next/link";
import { AlertCircle, ArrowRight, HeartHandshake, Loader2, Lock, Phone, RotateCcw, Search, User, Users } from "lucide-react";
import { btnOutline, btnPrimary, card, chip } from "@/components/ui";
import { WellnessCard } from "@/components/WellnessCard";
import { errorMessage, findNeeds } from "@/lib/api";
import { courseLink, DEFAULT_NEEDS, NEEDS_GROUPS, SEASONS, type NeedsPick, type NeedsRequest, type NeedsResult } from "@/lib/wellness";

export default function NeedsPage() {
  const [form, setForm] = useState<NeedsRequest>(DEFAULT_NEEDS);
  const [result, setResult] = useState<NeedsResult | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const resultRef = useRef<HTMLElement>(null);

  async function submit() {
    setLoading(true);
    setError(null);
    try {
      setResult(await findNeeds(form));
      requestAnimationFrame(() => resultRef.current?.scrollIntoView({ behavior: "smooth", block: "start" }));
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="space-y-8">
      <section className="rounded-card bg-linear-to-br from-indigo-700 via-violet-700 to-fuchsia-700 px-6 py-8 text-white">
        <p className="flex items-center gap-1.5 text-xs font-semibold tracking-widest text-violet-100">
          <Search size={14} aria-hidden="true" />
          제주 웰니스 체험 프로그램, 치유 관광
        </p>
        <h1 className="mt-2 text-2xl font-extrabold md:text-3xl">지금 나에게 필요한 쉼은?</h1>
        <p className="mt-2 max-w-xl text-sm text-violet-50/90">
          몸 · 마음 · 관계 상태를 1분 동안 살펴보면, 혼자 하는 쉼과 함께 하는 쉼을 정적 · 동적으로 나눠 추천해 드려요.
        </p>
        <p className="mt-3 inline-flex items-center gap-1 rounded-pill bg-white/15 px-3 py-1 text-xs">
          <Lock size={12} aria-hidden="true" />
          답변은 저장되지 않아요 · 의학적 진단이 아닌 여행 추천용 자기 점검이에요
        </p>
      </section>

      <div className="grid gap-4 lg:grid-cols-3">
        {NEEDS_GROUPS.map((group) => (
          <section key={group.title} aria-label={group.title} className={`${card} space-y-5 p-5`}>
            <h2 className="text-lg font-bold">
              <span aria-hidden="true">{group.emoji}</span> {group.title}
            </h2>
            {group.questions.map((q) => (
              <label key={q.key} className="block space-y-2">
                <span className="flex items-baseline justify-between gap-2">
                  <span className="text-sm font-semibold">{q.label}</span>
                  <span className="shrink-0 text-sm font-bold text-violet-700">{q.words[form[q.key] - 1]}</span>
                </span>
                <input
                  type="range"
                  min={1}
                  max={5}
                  step={1}
                  value={form[q.key]}
                  onChange={(e) => setForm((prev) => ({ ...prev, [q.key]: Number(e.target.value) }))}
                  aria-valuetext={q.words[form[q.key] - 1]}
                  className="w-full accent-violet-700"
                />
                <span className="flex justify-between text-[11px] text-muted">
                  <span>{q.words[0]}</span>
                  <span>{q.words[4]}</span>
                </span>
              </label>
            ))}
          </section>
        ))}
      </div>

      <div className="space-y-2">
        <p className="text-sm font-semibold">여행 계절 (선택)</p>
        <div className="flex flex-wrap gap-2">
          <button type="button" aria-pressed={form.season === null} onClick={() => setForm((p) => ({ ...p, season: null }))} className={chip(form.season === null)}>
            상관없음
          </button>
          {SEASONS.map((s) => (
            <button key={s} type="button" aria-pressed={form.season === s} onClick={() => setForm((p) => ({ ...p, season: s }))} className={chip(form.season === s)}>
              {s}
            </button>
          ))}
        </div>
      </div>

      <div className="flex flex-wrap items-center gap-3">
        <button type="button" onClick={submit} disabled={loading} className={`${btnPrimary} px-8 py-3 text-base`}>
          {loading ? <Loader2 size={18} className="animate-spin" aria-hidden="true" /> : <Search size={18} aria-hidden="true" />}
          {loading ? "살펴보는 중..." : "나에게 필요한 쉼 찾기"}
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
          처음부터
        </button>
      </div>

      {error && (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {error}
        </p>
      )}

      {result && (
        <section ref={resultRef} aria-label="결과" className="scroll-mt-20 space-y-6">
          {result.care && (
            <div role="note" className="space-y-2 rounded-card border border-violet-200 bg-violet-50 p-5">
              <p className="flex items-center gap-2 font-bold text-violet-900">
                <HeartHandshake size={20} aria-hidden="true" />
                마음이 많이 무거우신가요?
              </p>
              <p className="text-sm text-violet-900">{result.care.message}</p>
              <ul className="space-y-1 text-sm font-semibold text-violet-900">
                {result.care.contacts.map((c) => (
                  <li key={c} className="flex items-center gap-1.5">
                    <Phone size={14} aria-hidden="true" />
                    {c}
                  </li>
                ))}
              </ul>
            </div>
          )}

          <div className={`${card} space-y-4 p-5 md:p-6`}>
            <p className="text-sm font-semibold text-muted">지금 나에게 필요한 쉼</p>
            <h2 className="text-2xl font-extrabold">
              <span aria-hidden="true">{result.type.emoji}</span> {result.type.title}
            </h2>
            <p className="text-ink">{result.type.description}</p>

            <div className="grid gap-3 sm:grid-cols-3">
              {result.gauges.map((g) => (
                <div key={g.label} className="space-y-1">
                  <p className="flex justify-between text-sm">
                    <span className="font-semibold">{g.label}</span>
                    <span className="text-muted">{g.value}</span>
                  </p>
                  <div className="h-2.5 overflow-hidden rounded-pill bg-line" role="img" aria-label={`${g.label} ${g.value}점`}>
                    <div className="h-full rounded-pill bg-violet-600" style={{ width: `${g.value}%` }} />
                  </div>
                  <p className="text-[11px] text-muted">{g.hint}</p>
                </div>
              ))}
            </div>

            <ul className="space-y-1 rounded-xl bg-sand p-3 text-sm">
              {result.understood.map((note) => (
                <li key={note}>· {note}</li>
              ))}
            </ul>
          </div>

          <div className="grid gap-6 lg:grid-cols-2">
            <PickColumn title="혼자 하는 쉼" hint="말없이 나에게 집중하는 시간" Icon={User} picks={result.solo} />
            <PickColumn title="함께 하는 쉼" hint="사람과 부담 없이 어울리는 시간" Icon={Users} picks={result.together} />
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <Link href={courseLink(result.course_hint)} className={`${btnPrimary} px-6 py-3`}>
              이 결과로 하루 코스 만들기
              <ArrowRight size={16} aria-hidden="true" />
            </Link>
            <Link href="/stays" className={btnOutline}>
              웰니스 숙소 보기
            </Link>
            <Link href="/places" className={btnOutline}>
              카페 · 식당 보기
            </Link>
          </div>

          <p className="rounded-xl bg-sand px-3 py-2 text-xs text-muted">{result.notice}</p>
        </section>
      )}
    </div>
  );
}

function PickColumn({ title, hint, Icon, picks }: { title: string; hint: string; Icon: typeof User; picks: NeedsPick[] }) {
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
        <p className="text-sm text-muted">이 계절에 맞는 프로그램이 부족해요. 계절을 &lsquo;상관없음&rsquo;으로 바꿔 보세요.</p>
      ) : (
        <ol className="space-y-4">
          {picks.map((pick) => (
            <li key={pick.program.id} className="space-y-1.5">
              <p className="text-sm text-violet-800">💜 {pick.reason}</p>
              <WellnessCard program={pick.program} />
            </li>
          ))}
        </ol>
      )}
    </section>
  );
}

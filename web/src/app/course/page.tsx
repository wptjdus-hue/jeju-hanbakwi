"use client";

// 나만의 웰니스 코스: ① 컨디션 ② 취향 → 서버(POST /wellness/course)가 짠 코스를 타임라인으로 보여 줍니다.
import { Suspense, useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { AlertCircle, Info, Leaf, Loader2, RotateCcw, Sparkles } from "lucide-react";
import { CourseStepCard } from "@/components/CourseStepCard";
import { PartyChips } from "@/components/PartyChips";
import { PlaceCard } from "@/components/PlaceCard";
import { Loading } from "@/components/States";
import { btnOutline, btnPrimary, card, chip } from "@/components/ui";
import { errorMessage, getWellnessMeta, makeWellnessCourse } from "@/lib/api";
import {
  BUDGETS,
  CATEGORIES,
  CONDITIONS,
  DEFAULT_REQUEST,
  formatWon,
  LENGTHS,
  requestFromQuery,
  SEASONS,
  toggleCategory,
  type Course,
  type CourseRequest,
  type WellnessMeta,
} from "@/lib/wellness";

// useSearchParams 를 쓰는 화면은 Suspense 로 감싸야 빌드가 통과합니다.
export default function CoursePage() {
  return (
    <Suspense fallback={<Loading />}>
      <CourseBuilder />
    </Suspense>
  );
}

function CourseBuilder() {
  const searchParams = useSearchParams();
  // "나에게 필요한 쉼 찾기" 결과에서 넘어오면(?energy=&stress=&sleep=&prefer=) 그 값으로 시작합니다.
  const [form, setForm] = useState<CourseRequest>(() => requestFromQuery((key) => searchParams.get(key)));
  const fromNeeds = searchParams.has("energy");
  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [course, setCourse] = useState<Course | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const resultRef = useRef<HTMLElement>(null);

  // 주제 요약은 있으면 보여 주고, 서버가 꺼져 있으면 조용히 넘어갑니다(폼은 그대로 쓸 수 있음).
  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  function set<K extends keyof CourseRequest>(key: K, value: CourseRequest[K]) {
    setForm((prev) => ({ ...prev, [key]: value }));
  }

  async function submit() {
    setLoading(true);
    setError(null);
    try {
      const result = await makeWellnessCourse(form);
      setCourse(result);
      // 결과가 그려진 다음 그쪽으로 내려갑니다.
      requestAnimationFrame(() => resultRef.current?.scrollIntoView({ behavior: "smooth", block: "start" }));
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setLoading(false);
    }
  }

  function reset() {
    setForm(DEFAULT_REQUEST);
    setCourse(null);
    setError(null);
  }

  return (
    <div className="space-y-8">
      {/* 머리말 */}
      <section className="overflow-hidden rounded-card bg-linear-to-br from-emerald-700 via-teal-700 to-cyan-800 px-6 py-8 text-white">
        <p className="flex items-center gap-1.5 text-xs font-semibold tracking-widest text-emerald-100">
          <Leaf size={14} aria-hidden="true" />
          {meta?.topic.title ?? "제주 웰니스 체험 프로그램, 치유 관광"}
        </p>
        <h1 className="mt-2 text-2xl font-extrabold md:text-3xl">오늘 컨디션에 맞는 제주 웰니스 코스</h1>
        <p className="mt-2 max-w-xl text-sm text-emerald-50/90">
          지금 몸과 마음 상태, 좋아하는 쉼을 알려 주세요. 숲 · 바다 · 오름 · 차밭의 체험 프로그램으로 하루 코스를 짜 드려요.
        </p>
      </section>

      {fromNeeds ? (
        <p className="rounded-card border border-violet-200 bg-violet-50 p-4 text-sm text-violet-900">
          💜 &lsquo;나에게 필요한 쉼 찾기&rsquo; 결과로 컨디션과 좋아하는 분류를 미리 채워 두었어요. 바꿔도 돼요.
        </p>
      ) : (
        <Link href="/needs" className="block rounded-card border border-violet-200 bg-violet-50 p-4 text-sm text-violet-900 hover:bg-violet-100">
          🔍 무엇이 필요한지 모르겠다면 <b>나에게 필요한 쉼 찾기</b>부터 해 보세요 →
        </Link>
      )}

      {/* ① 컨디션 */}
      <section aria-labelledby="condition-title" className={`${card} space-y-6 p-5 md:p-6`}>
        <h2 id="condition-title" className="text-lg font-bold">
          <span className="text-primary">①</span> 오늘 컨디션
        </h2>
        <div className="grid gap-6 md:grid-cols-3">
          {CONDITIONS.map(({ key, label, words }) => (
            <label key={key} className="block space-y-2">
              <span className="flex items-baseline justify-between">
                <span className="text-sm font-semibold">{label}</span>
                <span className="text-sm font-bold text-primary">{words[form[key] - 1]}</span>
              </span>
              <input
                type="range"
                min={1}
                max={5}
                step={1}
                value={form[key]}
                onChange={(e) => set(key, Number(e.target.value))}
                aria-valuetext={words[form[key] - 1]}
                className="w-full accent-primary"
              />
              <span className="flex justify-between text-[11px] text-muted">
                <span>{words[0]}</span>
                <span>{words[4]}</span>
              </span>
            </label>
          ))}
        </div>
        <label className="flex items-center gap-3 text-sm">
          <input
            type="checkbox"
            checked={form.mobility === "easy"}
            onChange={(e) => set("mobility", e.target.checked ? "easy" : "normal")}
            className="size-4 accent-primary"
          />
          오래 걷기는 부담돼요 (쉬운 프로그램만)
        </label>
      </section>

      {/* ② 취향 */}
      <section aria-labelledby="pref-title" className={`${card} space-y-5 p-5 md:p-6`}>
        <h2 id="pref-title" className="text-lg font-bold">
          <span className="text-primary">②</span> 좋아하는 쉼
        </h2>

        <div className="space-y-2">
          <p className="text-sm font-semibold">누구와 가나요?</p>
          <PartyChips value={form.party} onChange={(p) => set("party", p)} allLabel="상관없음" />
        </div>

        <ChipRow label="좋아요">
          {CATEGORIES.map((c) => (
            <button
              key={c.id}
              type="button"
              aria-pressed={form.prefer.includes(c.id)}
              onClick={() => setForm((prev) => toggleCategory(prev, "prefer", c.id))}
              className={chip(form.prefer.includes(c.id))}
            >
              {c.label}
            </button>
          ))}
        </ChipRow>

        <ChipRow label="빼 주세요">
          {CATEGORIES.map((c) => {
            const on = form.avoid.includes(c.id);
            return (
              <button
                key={c.id}
                type="button"
                aria-pressed={on}
                onClick={() => setForm((prev) => toggleCategory(prev, "avoid", c.id))}
                className={`${chip(false)} ${on ? "border-ink! bg-ink! text-white! line-through" : ""}`}
              >
                {c.label}
              </button>
            );
          })}
        </ChipRow>

        <ChipRow label="여행 계절">
          <button type="button" aria-pressed={form.season === null} onClick={() => set("season", null)} className={chip(form.season === null)}>
            상관없음
          </button>
          {SEASONS.map((s) => (
            <button key={s} type="button" aria-pressed={form.season === s} onClick={() => set("season", s)} className={chip(form.season === s)}>
              {s}
            </button>
          ))}
        </ChipRow>

        <ChipRow label="코스 길이">
          {LENGTHS.map((l) => (
            <button key={l.id} type="button" aria-pressed={form.length === l.id} onClick={() => set("length", l.id)} className={chip(form.length === l.id)}>
              {l.label}
              <span className="ml-1 text-xs opacity-75">{l.hint}</span>
            </button>
          ))}
        </ChipRow>

        <ChipRow label="1인 예산">
          {BUDGETS.map((b) => (
            <button key={b.label} type="button" aria-pressed={form.budget === b.value} onClick={() => set("budget", b.value)} className={chip(form.budget === b.value)}>
              {b.label}
            </button>
          ))}
        </ChipRow>
      </section>

      <div className="flex flex-wrap items-center gap-3">
        <button type="button" onClick={submit} disabled={loading} className={`${btnPrimary} px-8 py-3 text-base`}>
          {loading ? <Loader2 size={18} className="animate-spin" aria-hidden="true" /> : <Sparkles size={18} aria-hidden="true" />}
          {loading ? "코스를 짜는 중..." : "나만의 코스 만들기"}
        </button>
        <button type="button" onClick={reset} className={btnOutline}>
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

      {/* 결과 */}
      {course && (
        <section ref={resultRef} aria-labelledby="result-title" className="scroll-mt-20 space-y-6">
          <h2 id="result-title" className="text-xl font-extrabold">
            추천 코스 <span className="text-primary">{course.steps.length}곳</span>
          </h2>

          <div className={`${card} space-y-1.5 bg-emerald-50/60 p-4`}>
            <p className="text-sm font-semibold text-emerald-800">이렇게 이해했어요</p>
            <ul className="space-y-1 text-sm text-ink">
              {course.understood.map((note) => (
                <li key={note}>· {note}</li>
              ))}
            </ul>
          </div>

          {course.steps.length === 0 ? (
            <p className="text-sm text-muted">조건에 맞는 프로그램이 없어요. 빼는 분류나 예산을 조금 풀어 보세요.</p>
          ) : (
            <ol className="space-y-6">
              {course.steps.map((step, i) => (
                <CourseStepCard key={step.program.id} step={step} isLast={i === course.steps.length - 1} />
              ))}
            </ol>
          )}

          {course.meals.length > 0 && (
            <div className="space-y-3">
              <h3 className="text-lg font-bold">코스 근처 웰니스 식당 · 카페</h3>
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                {course.meals.map((meal) => (
                  <div key={meal.place.id} className="space-y-2">
                    <p className="text-sm">
                      <span className="mr-2 rounded-pill bg-primary px-2.5 py-0.5 text-xs font-bold text-white">{meal.when}</span>
                      <span className="text-muted">
                        {meal.reason} · 코스에서 약 {meal.move_km}km
                      </span>
                    </p>
                    <PlaceCard place={meal.place} />
                  </div>
                ))}
              </div>
            </div>
          )}

          <dl className="grid grid-cols-2 gap-3">
            <div className={`${card} p-4`}>
              <dt className="text-xs text-muted">1인 합계</dt>
              <dd className="text-xl font-extrabold">{formatWon(course.total_price)}</dd>
            </div>
            <div className={`${card} p-4`}>
              <dt className="text-xs text-muted">이동 거리(직선)</dt>
              <dd className="text-xl font-extrabold">{course.total_move_km}km</dd>
            </div>
          </dl>

          <ul className="space-y-1.5 text-sm text-muted">
            {course.tips.map((tip) => (
              <li key={tip} className="flex items-start gap-1.5">
                <Info size={15} className="mt-0.5 shrink-0" aria-hidden="true" />
                {tip}
              </li>
            ))}
          </ul>
          <p className="rounded-xl bg-sand px-3 py-2 text-xs text-muted">
            {course.notice}
            {meta && (
              <>
                {" "}
                공식 웰니스 관광 정보:{" "}
                <a href={meta.topic.official} target="_blank" rel="noreferrer" className="text-secondary underline">
                  공공데이터포털
                </a>
              </>
            )}
          </p>
        </section>
      )}
    </div>
  );
}

function ChipRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="space-y-2">
      <p className="text-sm font-semibold">{label}</p>
      <div className="flex flex-wrap gap-2">{children}</div>
    </div>
  );
}

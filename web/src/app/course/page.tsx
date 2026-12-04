"use client";

// 나만의 웰니스 코스: ① 컨디션 ② 취향 → 서버(POST /wellness/course)가 짠 코스를 타임라인으로 보여 줍니다.
import { Suspense, useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { AlertCircle, Info, Leaf, Loader2, RotateCcw, Sparkles } from "lucide-react";
import { CourseStepCard } from "@/components/CourseStepCard";
import { useI18n } from "@/components/I18nProvider";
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
  const fromChat = searchParams.get("from") === "chat"; // 쉼 도우미 추천에서 왔으면 그 분류로 채워 둠
  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [course, setCourse] = useState<Course | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<unknown>(null);
  const resultRef = useRef<HTMLElement>(null);
  const { t, words, label, price, server } = useI18n();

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
      setError(e ?? new Error());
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
      <section className="overflow-hidden rounded-card bg-linear-to-br from-primary-dark via-primary to-secondary px-6 py-8 text-white">
        <p className="flex items-center gap-1.5 text-xs font-semibold tracking-widest text-white/75">
          <Leaf size={14} aria-hidden="true" />
          {t("topic.title")}
        </p>
        <h1 className="title-page mt-2">{t("course.h1")}</h1>
        <p className="mt-2 max-w-xl text-sm text-white/85">
          {t("course.lead")}
        </p>
      </section>

      {fromNeeds || fromChat ? (
        <p className="rounded-card border border-plum/25 bg-plum/10 p-4 text-sm text-plum">
          {t(fromChat ? "course.from_chat" : "course.from_needs")}
        </p>
      ) : (
        <Link href="/needs" className="block rounded-card border border-plum/25 bg-plum/10 p-4 text-sm text-plum hover:bg-plum/15">
          {t("course.to_needs")}
        </Link>
      )}

      {/* ① 컨디션 */}
      <section aria-labelledby="condition-title" className={`${card} space-y-6 p-5 md:p-6`}>
        <h2 id="condition-title" className="text-lg font-bold">
          <span className="text-primary">①</span> {t("course.step1")}
        </h2>
        <div className="grid gap-6 md:grid-cols-3">
          {CONDITIONS.map(({ key }) => {
            const w = words(`course.${key}_words`);
            return (
            <label key={key} className="block space-y-2">
              <span className="flex items-baseline justify-between">
                <span className="text-sm font-semibold">{t(`course.${key}`)}</span>
                <span className="text-sm font-bold text-primary">{w[form[key] - 1]}</span>
              </span>
              <input
                type="range"
                min={1}
                max={5}
                step={1}
                value={form[key]}
                onChange={(e) => set(key, Number(e.target.value))}
                aria-valuetext={w[form[key] - 1]}
                className="w-full accent-primary"
              />
              <span className="flex justify-between text-[11px] text-muted">
                <span>{w[0]}</span>
                <span>{w[4]}</span>
              </span>
            </label>
            );
          })}
        </div>
        <label className="flex items-center gap-3 text-sm">
          <input
            type="checkbox"
            checked={form.mobility === "easy"}
            onChange={(e) => set("mobility", e.target.checked ? "easy" : "normal")}
            className="size-4 accent-primary"
          />
          {t("course.easy_walk")}
        </label>
      </section>

      {/* ② 취향 */}
      <section aria-labelledby="pref-title" className={`${card} space-y-5 p-5 md:p-6`}>
        <h2 id="pref-title" className="text-lg font-bold">
          <span className="text-primary">②</span> {t("course.step2")}
        </h2>

        <div className="space-y-2">
          <p className="text-sm font-semibold">{t("course.who")}</p>
          <PartyChips value={form.party} onChange={(p) => set("party", p)} allLabel="common.any" />
        </div>

        <ChipRow label={t("course.like")}>
          {CATEGORIES.map((c) => (
            <button
              key={c.id}
              type="button"
              aria-pressed={form.prefer.includes(c.id)}
              onClick={() => setForm((prev) => toggleCategory(prev, "prefer", c.id))}
              className={chip(form.prefer.includes(c.id))}
            >
              {t(`category.${c.id}`)}
            </button>
          ))}
        </ChipRow>

        <ChipRow label={t("course.avoid")}>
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
                {t(`category.${c.id}`)}
              </button>
            );
          })}
        </ChipRow>

        <ChipRow label={t("course.season")}>
          <button type="button" aria-pressed={form.season === null} onClick={() => set("season", null)} className={chip(form.season === null)}>
            {t("common.any")}
          </button>
          {SEASONS.map((s) => (
            <button key={s} type="button" aria-pressed={form.season === s} onClick={() => set("season", s)} className={chip(form.season === s)}>
              {label("season", s)}
            </button>
          ))}
        </ChipRow>

        <ChipRow label={t("course.length")}>
          {LENGTHS.map((l) => (
            <button key={l.id} type="button" aria-pressed={form.length === l.id} onClick={() => set("length", l.id)} className={chip(form.length === l.id)}>
              {t(`course.len_${l.id}`)}
              <span className="ml-1 text-xs opacity-75">{t(`course.len_${l.id}_hint`)}</span>
            </button>
          ))}
        </ChipRow>

        <ChipRow label={t("course.budget")}>
          {BUDGETS.map((b) => (
            <button key={b.label} type="button" aria-pressed={form.budget === b.value} onClick={() => set("budget", b.value)} className={chip(form.budget === b.value)}>
              {b.value === null ? t("course.budget_none") : price(b.value)}
            </button>
          ))}
        </ChipRow>
      </section>

      <div className="flex flex-wrap items-center gap-3">
        <button type="button" onClick={submit} disabled={loading} className={`${btnPrimary} px-8 py-3 text-base`}>
          {loading ? <Loader2 size={18} className="animate-spin" aria-hidden="true" /> : <Sparkles size={18} aria-hidden="true" />}
          {loading ? t("course.making") : t("course.make")}
        </button>
        <button type="button" onClick={reset} className={btnOutline}>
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

      {/* 결과 */}
      {course && (
        <section ref={resultRef} aria-labelledby="result-title" className="scroll-mt-20 space-y-6">
          <h2 id="result-title" className="title-section">
            {t("course.result", { n: course.steps.length })}
          </h2>

          <div className={`${card} space-y-1.5 bg-primary/5 p-4`}>
            <p className="text-sm font-semibold text-primary">{t("course.understood")}</p>
            <ul className="space-y-1 text-sm text-ink">
              {course.understood.map((note, i) => (
                <li key={note}>· {server(course.understood_codes?.[i], note)}</li>
              ))}
            </ul>
          </div>

          {course.steps.length === 0 ? (
            <p className="text-sm text-muted">{t("course.empty")}</p>
          ) : (
            <ol className="space-y-6">
              {course.steps.map((step, i) => (
                <CourseStepCard key={step.program.id} step={step} isLast={i === course.steps.length - 1} />
              ))}
            </ol>
          )}

          {course.meals.length > 0 && (
            <div className="space-y-3">
              <h3 className="text-lg font-bold">{t("course.meals_title")}</h3>
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                {course.meals.map((meal) => (
                  <div key={meal.place.id} className="space-y-2">
                    <p className="text-sm">
                      <span className="mr-2 rounded-pill bg-primary px-2.5 py-0.5 text-xs font-bold text-white">{meal.when_code ? label("meal.when", meal.when_code.split(".")[1]) : meal.when}</span>
                      <span className="text-muted">
                        {server(meal.reason_code, meal.reason)} · {t("course.meal_distance", { km: meal.move_km })}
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
              <dt className="text-xs text-muted">{t("course.total_price")}</dt>
              <dd className="text-xl font-extrabold">{price(course.total_price)}</dd>
              {!!course.price_unknown && <dd className="mt-1 text-xs text-muted">{t("course.price_unknown", { n: course.price_unknown })}</dd>}
            </div>
            <div className={`${card} p-4`}>
              <dt className="text-xs text-muted">{t("course.total_move")}</dt>
              <dd className="text-xl font-extrabold">{course.total_move_km}km</dd>
            </div>
          </dl>

          <ul className="space-y-1.5 text-sm text-muted">
            {course.tips.map((tip, i) => (
              <li key={tip} className="flex items-start gap-1.5">
                <Info size={15} className="mt-0.5 shrink-0" aria-hidden="true" />
                {server(course.tip_codes?.[i], tip)}
              </li>
            ))}
          </ul>
          <p className="rounded-xl bg-sand px-3 py-2 text-xs text-muted">
            {t("course.notice")}
            {meta && (
              <>
                {" "}
                {t("course.official")}{" "}
                <a href={meta.topic.official} target="_blank" rel="noreferrer" className="text-secondary underline">
                  {t("course.official_link")}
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

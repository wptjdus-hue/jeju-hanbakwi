"use client";

// 웰니스 프로그램 둘러보기: 주제 머리 → 분류 · 계절 · 혼자/단체 칩 → 프로그램 카드.
// 고른 값은 주소의 쿼리(?category=&season=&party=)와 항상 맞춥니다 → 새로고침 · 공유해도 같은 화면.
import { Suspense, useEffect, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle, BedDouble, Sparkles } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { PartyChips } from "@/components/PartyChips";
import { Empty, Loading } from "@/components/States";
import { TopicHeader } from "@/components/TopicHeader";
import { btnOutline, btnPrimary, chip } from "@/components/ui";
import { WellnessCard } from "@/components/WellnessCard";
import { errorMessage, getWellnessMeta, listWellness } from "@/lib/api";
import { buildQuery } from "@/lib/format";
import { CATEGORIES, INTENSITIES, parseCategory, parseIntensity, parseParty, parseSeason, SEASONS, type WellnessList, type WellnessMeta } from "@/lib/wellness";

// useSearchParams 를 쓰는 화면은 Suspense 로 감싸야 빌드가 통과합니다.
export default function WellnessPage() {
  return (
    <Suspense fallback={<Loading />}>
      <WellnessBrowse />
    </Suspense>
  );
}

// 어떤 조건(key)으로 받은 결과인지 함께 기억합니다. 지금 조건과 다르면 "불러오는 중"입니다.
type Result = { key: string; list?: WellnessList; error?: unknown };

function WellnessBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const category = parseCategory(searchParams.get("category"));
  const season = parseSeason(searchParams.get("season"));
  const party = parseParty(searchParams.get("party"));
  const intensity = parseIntensity(searchParams.get("intensity"));
  const key = `${category ?? ""}|${season ?? ""}|${party ?? ""}|${intensity ?? ""}`;

  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  useEffect(() => {
    let alive = true; // 조건을 빨리 바꿨을 때 늦게 온 옛 결과를 버립니다.
    listWellness({ category, season, party, intensity })
      .then((list) => alive && setResult({ key, list }))
      .catch((e) => alive && setResult({ key, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [category, season, party, intensity, key]);

  function update(changes: { category?: string | null; season?: string | null; party?: string | null; intensity?: string | null }) {
    const next = { category, season, party, intensity, ...changes };
    router.replace(`${pathname}${buildQuery(next)}`, { scroll: false });
  }

  const loading = result?.key !== key;
  const { t, label } = useI18n();

  return (
    <div className="space-y-6">
      <TopicHeader topic={meta?.topic ?? null} notice={t("topic.notice_programs")} title={t("wellness.title")}>
        <div className="flex flex-wrap gap-2">
          <Link href={`/stays${buildQuery({ party })}`} className={btnOutline}>
            <BedDouble size={16} aria-hidden="true" />
            {t("wellness.to_stays")}
          </Link>
          <Link href="/course" className={btnPrimary}>
            <Sparkles size={16} aria-hidden="true" />
            {t("wellness.to_course")}
          </Link>
        </div>
      </TopicHeader>

      <div className="space-y-3">
        <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4" role="group" aria-label="category">
          <button type="button" aria-pressed={!category} onClick={() => update({ category: null })} className={chip(!category)}>
            {t("common.all")}
          </button>
          {CATEGORIES.map((c) => (
            <button key={c.id} type="button" aria-pressed={category === c.id} onClick={() => update({ category: c.id })} className={chip(category === c.id)}>
              {t(`category.${c.id}`)}
            </button>
          ))}
        </div>
        <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4" role="group" aria-label="season">
          <button type="button" aria-pressed={!season} onClick={() => update({ season: null })} className={chip(!season)}>
            {t("season.all")}
          </button>
          {SEASONS.map((s) => (
            <button key={s} type="button" aria-pressed={season === s} onClick={() => update({ season: s })} className={chip(season === s)}>
              {label("season", s)}
            </button>
          ))}
        </div>
        <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4" role="group" aria-label="intensity">
          <button type="button" aria-pressed={!intensity} onClick={() => update({ intensity: null })} className={chip(!intensity)}>
            {t("intensity.all")}
          </button>
          {INTENSITIES.map((i) => (
            <button key={i.id} type="button" aria-pressed={intensity === i.id} onClick={() => update({ intensity: i.id })} className={chip(intensity === i.id)}>
              {t(`intensity.${i.id}`)}
              <span className="ml-1 text-xs opacity-75">{t(`intensity.${i.id}_hint`)}</span>
            </button>
          ))}
        </div>
        <PartyChips value={party} onChange={(p) => update({ party: p })} />
      </div>

      {loading ? (
        <Loading text={t("wellness.loading")} />
      ) : result?.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {errorMessage(result.error, t)}
        </p>
      ) : !result?.list || result.list.items.length === 0 ? (
        <Empty title={t("wellness.empty")} hint={t("wellness.empty_hint")} />
      ) : (
        <>
          <p className="text-sm text-muted">
            {t("common.total_programs", { n: result.list.total })}
            {season && t("wellness.season_note", { season: label("season", season) })}
          </p>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {result.list.items.map((program) => (
              <WellnessCard key={program.id} program={program} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}

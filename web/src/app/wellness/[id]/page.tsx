"use client";

// 웰니스 프로그램 상세: 큰 사진 → 분류 · 평점 → 제목 · 프로그램 → 한눈 정보 → 소개 → 주소 · 지도 → 코스 만들기
import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { ArrowLeft, CalendarDays, Clock, Footprints, MapPin, Phone, Sparkles, Star, Wallet } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { SpotImage } from "@/components/SpotImage";
import { Empty, Loading } from "@/components/States";
import { LearningNotice } from "@/components/TopicHeader";
import { btnOutline, btnPrimary, card } from "@/components/ui";
import { FALLBACK_TAGS, ProgramTypeBadge, useProgramText } from "@/components/WellnessCard";
import { ApiError, errorMessage, getWellness } from "@/lib/api";
import { mapsLink, type WellnessProgram } from "@/lib/wellness";

type Result = { id: string; program?: WellnessProgram; error?: unknown; missing?: boolean };

export default function WellnessDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { t } = useI18n();
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    let alive = true;
    getWellness(id)
      .then((program) => alive && setResult({ id, program }))
      .catch((e) => alive && setResult({ id, error: e ?? new Error(), missing: e instanceof ApiError && (e.status === 404 || e.status === 422) }));
    return () => {
      alive = false;
    };
  }, [id]);

  if (result?.id !== id) return <Loading />;
  if (result.missing) return <Empty title={t("wellness.not_found")} hint={t("wellness.not_found_hint")} />;
  if (!result.program) return <Empty title={t("wellness.load_failed")} hint={errorMessage(result.error, t)} />;
  return <ProgramDetail p={result.program} />;
}

function ProgramDetail({ p }: { p: WellnessProgram }) {
  const { t, label, price, duration } = useI18n();
  const text = useProgramText(p);
  const map = mapsLink(p);
  const facts = [
    { Icon: Clock, label: t("wellness.fact_duration"), value: duration(p.duration) },
    { Icon: Footprints, label: t("wellness.fact_level"), value: label("level", p.level) },
    { Icon: Wallet, label: t("wellness.fact_price"), value: price(p.price) },
    { Icon: CalendarDays, label: t("wellness.fact_seasons"), value: p.seasons.map((s) => label("season", s)).join(" · ") },
  ];

  return (
    <article className="mx-auto max-w-3xl space-y-5">
      <Link href="/wellness" className="inline-flex items-center gap-1 text-sm font-semibold text-secondary hover:underline">
        <ArrowLeft size={16} aria-hidden="true" />
        {t("wellness.back")}
      </Link>

      <SpotImage imageUrl={p.image_url} title={text.title} tags={FALLBACK_TAGS[p.category] ?? []} className="aspect-16/9 w-full rounded-card" />
      {p.image_credit && <p className="-mt-3 text-right text-[11px] text-muted">{t("common.photo", { credit: p.image_credit })}</p>}

      <div className="flex flex-wrap items-center gap-2 text-sm">
        <Link href={`/wellness?category=${p.category}`} className="rounded-pill bg-teal-50 px-3 py-1 font-semibold text-secondary hover:underline">
          #{t(`category.${p.category}`)}
        </Link>
        <ProgramTypeBadge program={p} />
        {p.rating !== null && (
          <span className="inline-flex items-center gap-1 text-muted">
            <Star size={15} className="fill-amber-400 text-amber-400" aria-hidden="true" />
            {p.rating}
          </span>
        )}
      </div>

      <div className="space-y-1">
        <h1 className="text-3xl font-extrabold">{text.title}</h1>
        <p className="text-lg text-muted">{text.sub}</p>
      </div>

      <dl className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {facts.map(({ Icon, label: name, value }) => (
          <div key={name} className={`${card} p-3`}>
            <dt className="flex items-center gap-1 text-xs text-muted">
              <Icon size={13} aria-hidden="true" />
              {name}
            </dt>
            <dd className="mt-1 font-bold">{value}</dd>
          </div>
        ))}
      </dl>

      <p className="leading-relaxed">{text.overview}</p>

      <div className="space-y-2 text-sm text-muted">
        <p className="flex items-start gap-2">
          <MapPin size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {p.address}
        </p>
        {p.tel && (
          <p className="flex items-center gap-2">
            <Phone size={16} className="shrink-0" aria-hidden="true" />
            {p.tel} <span className="text-xs">{t("common.sample_tel")}</span>
          </p>
        )}
      </div>

      <div className="flex flex-wrap gap-3">
        <Link href="/course" className={btnPrimary}>
          <Sparkles size={16} aria-hidden="true" />
          {t("wellness.make_course")}
        </Link>
        {map && (
          <a href={map} target="_blank" rel="noreferrer" className={btnOutline}>
            <MapPin size={16} aria-hidden="true" />
            {t("common.google_map")}
          </a>
        )}
      </div>

      <LearningNotice text={t("wellness.detail_notice")} />
    </article>
  );
}

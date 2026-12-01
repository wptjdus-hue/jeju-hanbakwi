"use client";

// 웰니스 숙소 상세: 사진 → 종류 · 평점 → 이름 → 1박 가격 · 편의시설 → 소개 → 주소 · 지도 → 함께 운영하는 프로그램
import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { ArrowLeft, BedDouble, Check, MapPin, Phone, Sparkles, Star } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { PartyBadge } from "@/components/PartyBadge";
import { SpotImage } from "@/components/SpotImage";
import { useStayText } from "@/components/StayCard";
import { Empty, Loading } from "@/components/States";
import { LearningNotice } from "@/components/TopicHeader";
import { btnOutline, btnPrimary } from "@/components/ui";
import { FALLBACK_TAGS, WellnessCard } from "@/components/WellnessCard";
import { ApiError, errorMessage, getStay } from "@/lib/api";
import { mapsLink, type WellnessStayDetail } from "@/lib/wellness";

type Result = { id: string; stay?: WellnessStayDetail; error?: unknown; missing?: boolean };

export default function StayDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { t } = useI18n();
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    let alive = true;
    getStay(id)
      .then((stay) => alive && setResult({ id, stay }))
      .catch((e) => alive && setResult({ id, error: e ?? new Error(), missing: e instanceof ApiError && (e.status === 404 || e.status === 422) }));
    return () => {
      alive = false;
    };
  }, [id]);

  if (result?.id !== id) return <Loading />;
  if (result.missing) return <Empty title={t("stays.not_found")} hint={t("stays.not_found_hint")} />;
  if (!result.stay) return <Empty title={t("stays.load_failed")} hint={errorMessage(result.error, t)} />;
  return <StayDetail s={result.stay} />;
}

function StayDetail({ s }: { s: WellnessStayDetail }) {
  const { t, price } = useI18n();
  const text = useStayText(s);
  const map = mapsLink(s);

  return (
    <article className="mx-auto max-w-4xl space-y-6">
      <Link href="/stays" className="inline-flex items-center gap-1 text-sm font-semibold text-secondary hover:underline">
        <ArrowLeft size={16} aria-hidden="true" />
        {t("stays.back")}
      </Link>

      <div>
        <SpotImage imageUrl={s.image_url} title={text.title} tags={FALLBACK_TAGS[s.category] ?? []} className="aspect-16/9 w-full rounded-card" />
        {s.image_credit && <p className="mt-1 text-right text-[11px] text-muted">{t("common.photo", { credit: s.image_credit })}</p>}
      </div>

      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <div className="flex flex-wrap items-center gap-2 text-sm">
            <span className="inline-flex items-center gap-1 rounded-pill bg-amber-50 px-3 py-1 font-semibold text-amber-800">
              <BedDouble size={14} aria-hidden="true" />
              {text.type}
            </span>
            <span className="rounded-pill bg-teal-50 px-3 py-1 font-semibold text-secondary">#{t(`category.${s.category}`)}</span>
            <PartyBadge party={s.party} />
            {s.rating !== null && (
              <span className="inline-flex items-center gap-1 text-muted">
                <Star size={15} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {s.rating}
              </span>
            )}
          </div>
          <h1 className="text-3xl font-extrabold">{text.title}</h1>
        </div>
        <p className="text-right">
          <span className="text-2xl font-extrabold">{price(s.price_per_night)}</span>
          <span className="text-sm text-muted"> {t("common.per_night")}</span>
        </p>
      </div>

      <p className="leading-relaxed">{text.overview}</p>

      {text.amenities.length > 0 && (
        <ul className="flex flex-wrap gap-2" aria-label="amenities">
          {text.amenities.map((a) => (
            <li key={a} className="inline-flex items-center gap-1 rounded-pill border border-line bg-surface px-3 py-1 text-sm">
              <Check size={14} className="text-secondary" aria-hidden="true" />
              {a}
            </li>
          ))}
        </ul>
      )}

      <div className="space-y-2 text-sm text-muted">
        <p className="flex items-start gap-2">
          <MapPin size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {s.address}
        </p>
        {s.tel && (
          <p className="flex items-center gap-2">
            <Phone size={16} className="shrink-0" aria-hidden="true" />
            {s.tel} <span className="text-xs">{t("common.sample_tel")}</span>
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

      <section aria-label={t("stays.programs_title")} className="space-y-3">
        <h2 className="text-xl font-bold">{t("stays.programs_title")}</h2>
        {s.programs.length === 0 ? (
          <p className="text-sm text-muted">{t("stays.no_programs")}</p>
        ) : (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {s.programs.map((p) => (
              <WellnessCard key={p.id} program={p} />
            ))}
          </div>
        )}
      </section>

      <LearningNotice text={t("stays.detail_notice")} />
    </article>
  );
}

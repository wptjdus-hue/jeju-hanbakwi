"use client";

// 웰니스 숙소 상세: 사진 → 종류 · 평점 → 이름 → 1박 가격 · 편의시설 → 소개 → 주소 · 지도 → 함께 운영하는 프로그램
import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { ArrowLeft, BedDouble, Check, MapPin, Phone, Sparkles, Star } from "lucide-react";
import { SpotImage } from "@/components/SpotImage";
import { Empty, Loading } from "@/components/States";
import { LearningNotice } from "@/components/TopicHeader";
import { btnOutline, btnPrimary } from "@/components/ui";
import { FALLBACK_TAGS, WellnessCard } from "@/components/WellnessCard";
import { ApiError, errorMessage, getStay } from "@/lib/api";
import { formatWon, mapsLink, type WellnessStayDetail } from "@/lib/wellness";

type Result = { id: string; stay?: WellnessStayDetail; error?: string; missing?: boolean };

export default function StayDetailPage() {
  const { id } = useParams<{ id: string }>();
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    let alive = true;
    getStay(id)
      .then((stay) => alive && setResult({ id, stay }))
      .catch((e) => alive && setResult({ id, error: errorMessage(e), missing: e instanceof ApiError && (e.status === 404 || e.status === 422) }));
    return () => {
      alive = false;
    };
  }, [id]);

  if (result?.id !== id) return <Loading />;
  if (result.missing) return <Empty title="이 숙소를 찾을 수 없어요" hint="주소가 틀렸거나 사라진 숙소일 수 있어요." />;
  if (!result.stay) return <Empty title="숙소를 불러오지 못했어요" hint={result.error} />;

  const s = result.stay;
  const map = mapsLink(s);

  return (
    <article className="mx-auto max-w-4xl space-y-6">
      <Link href="/stays" className="inline-flex items-center gap-1 text-sm font-semibold text-secondary hover:underline">
        <ArrowLeft size={16} aria-hidden="true" />
        웰니스 숙소
      </Link>

      <div>
        <SpotImage imageUrl={s.image_url} title={s.title} tags={FALLBACK_TAGS[s.category] ?? []} className="aspect-16/9 w-full rounded-card" />
        {s.image_credit && <p className="mt-1 text-right text-[11px] text-muted">사진: {s.image_credit}</p>}
      </div>

      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <div className="flex items-center gap-2 text-sm">
            <span className="inline-flex items-center gap-1 rounded-pill bg-amber-50 px-3 py-1 font-semibold text-amber-800">
              <BedDouble size={14} aria-hidden="true" />
              {s.stay_type}
            </span>
            <span className="rounded-pill bg-teal-50 px-3 py-1 font-semibold text-secondary">#{s.category_label}</span>
            {s.rating !== null && (
              <span className="inline-flex items-center gap-1 text-muted">
                <Star size={15} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {s.rating}
              </span>
            )}
          </div>
          <h1 className="text-3xl font-extrabold">{s.title}</h1>
        </div>
        <p className="text-right">
          <span className="text-2xl font-extrabold">{formatWon(s.price_per_night)}</span>
          <span className="text-sm text-muted"> / 1박</span>
        </p>
      </div>

      <p className="leading-relaxed">{s.overview}</p>

      {s.amenities.length > 0 && (
        <ul className="flex flex-wrap gap-2" aria-label="편의시설">
          {s.amenities.map((a) => (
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
            {s.tel} <span className="text-xs">(샘플 번호)</span>
          </p>
        )}
      </div>

      <div className="flex flex-wrap gap-3">
        <Link href="/course" className={btnPrimary}>
          <Sparkles size={16} aria-hidden="true" />
          내 컨디션으로 코스 만들기
        </Link>
        {map && (
          <a href={map} target="_blank" rel="noreferrer" className={btnOutline}>
            <MapPin size={16} aria-hidden="true" />
            구글 지도에서 보기
          </a>
        )}
      </div>

      <section aria-label="이 숙소의 웰니스 프로그램" className="space-y-3">
        <h2 className="text-xl font-bold">이 숙소에서 함께 하는 웰니스 프로그램</h2>
        {s.programs.length === 0 ? (
          <p className="text-sm text-muted">연결된 프로그램이 아직 없어요.</p>
        ) : (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {s.programs.map((p) => (
              <WellnessCard key={p.id} program={p} />
            ))}
          </div>
        )}
      </section>

      <LearningNotice text="학습용 결과물입니다(공식 안내 아님). 숙소 이름 · 가격 · 평점 · 전화번호는 지어낸 샘플입니다." />
    </article>
  );
}

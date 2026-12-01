"use client";

// 웰니스 프로그램 상세: 큰 사진 → 분류 · 평점 → 제목 · 프로그램 → 한눈 정보 → 소개 → 주소 · 지도 → 코스 만들기
import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { ArrowLeft, CalendarDays, Clock, Footprints, MapPin, Phone, Sparkles, Star, Wallet } from "lucide-react";
import { Empty, Loading } from "@/components/States";
import { LearningNotice } from "@/components/TopicHeader";
import { btnOutline, btnPrimary, card } from "@/components/ui";
import { FALLBACK_TAGS } from "@/components/WellnessCard";
import { SpotImage } from "@/components/SpotImage";
import { ApiError, errorMessage, getWellness } from "@/lib/api";
import { formatWon, mapsLink, type WellnessProgram } from "@/lib/wellness";

type Result = { id: string; program?: WellnessProgram; error?: string; missing?: boolean };

export default function WellnessDetailPage() {
  const { id } = useParams<{ id: string }>();
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    let alive = true;
    getWellness(id)
      .then((program) => alive && setResult({ id, program }))
      .catch((e) => alive && setResult({ id, error: errorMessage(e), missing: e instanceof ApiError && (e.status === 404 || e.status === 422) }));
    return () => {
      alive = false;
    };
  }, [id]);

  if (result?.id !== id) return <Loading />;
  if (result.missing) return <Empty title="이 프로그램을 찾을 수 없어요" hint="주소가 틀렸거나 사라진 프로그램일 수 있어요." />;
  if (!result.program) return <Empty title="프로그램을 불러오지 못했어요" hint={result.error} />;

  const p = result.program;
  const map = mapsLink(p);
  const facts = [
    { Icon: Clock, label: "소요 시간", value: p.duration },
    { Icon: Footprints, label: "난이도", value: p.level },
    { Icon: Wallet, label: "1인 가격", value: formatWon(p.price) },
    { Icon: CalendarDays, label: "좋은 계절", value: p.seasons.join(" · ") },
  ];

  return (
    <article className="mx-auto max-w-3xl space-y-5">
      <Link href="/wellness" className="inline-flex items-center gap-1 text-sm font-semibold text-secondary hover:underline">
        <ArrowLeft size={16} aria-hidden="true" />
        웰니스 프로그램
      </Link>

      <SpotImage imageUrl={p.image_url} title={p.title} tags={FALLBACK_TAGS[p.category] ?? []} className="aspect-16/9 w-full rounded-card" />
      {p.image_credit && <p className="-mt-3 text-right text-[11px] text-muted">사진: {p.image_credit}</p>}

      <div className="flex items-center gap-2 text-sm">
        <Link
          href={`/wellness?category=${p.category}`}
          className="rounded-pill bg-teal-50 px-3 py-1 font-semibold text-secondary hover:underline"
        >
          #{p.category_label}
        </Link>
        {p.rating !== null && (
          <span className="inline-flex items-center gap-1 text-muted">
            <Star size={15} className="fill-amber-400 text-amber-400" aria-hidden="true" />
            {p.rating}
          </span>
        )}
      </div>

      <div className="space-y-1">
        <h1 className="text-3xl font-extrabold">{p.title}</h1>
        <p className="text-lg text-muted">{p.program}</p>
      </div>

      <dl className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {facts.map(({ Icon, label, value }) => (
          <div key={label} className={`${card} p-3`}>
            <dt className="flex items-center gap-1 text-xs text-muted">
              <Icon size={13} aria-hidden="true" />
              {label}
            </dt>
            <dd className="mt-1 font-bold">{value}</dd>
          </div>
        ))}
      </dl>

      <p className="leading-relaxed">{p.overview}</p>

      <div className="space-y-2 text-sm text-muted">
        <p className="flex items-start gap-2">
          <MapPin size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {p.address}
        </p>
        {p.tel && (
          <p className="flex items-center gap-2">
            <Phone size={16} className="shrink-0" aria-hidden="true" />
            {p.tel} <span className="text-xs">(샘플 번호)</span>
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

      <LearningNotice text="학습용 결과물입니다(공식 안내 아님). 운영 시간 · 요금은 가기 전에 공식 안내를 확인하세요." />
    </article>
  );
}

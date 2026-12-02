"use client";

// 상세: 큰 사진 → 분류·지역 → 제목 → 한 줄 소개 → 태그 → 실내/실외 → 소개 글 → 주소
import Link from "next/link";
import { useParams } from "next/navigation";
import { MapPin } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { SpotImage } from "@/components/SpotImage";
import { IndoorBadge, useSpotText } from "@/components/SpotCard";
import { Empty } from "@/components/States";
import { buildQuery } from "@/lib/format";
import { getSpot } from "@/lib/spots";
import type { Spot } from "@/lib/types";

export default function SpotDetailPage() {
  const params = useParams<{ id: string }>();
  const { t } = useI18n();
  // 임시 데이터에서 찾습니다. (3일차에 서버에 물어보는 것으로 바뀝니다)
  const spot = getSpot(params.id);

  if (!spot) {
    return <Empty title={t("spot.not_found")} hint={t("spot.not_found_hint")} />;
  }
  return <SpotDetail spot={spot} />;
}

function SpotDetail({ spot }: { spot: Spot }) {
  const { label, t } = useI18n();
  const text = useSpotText(spot);

  return (
    <article className="mx-auto max-w-3xl space-y-5">
      <div>
        <SpotImage imageUrl={spot.image_url} title={text.title} tags={spot.theme_tags} className="aspect-16/9 w-full rounded-card" />
        {/* 공개 라이선스(CC BY 등) 사진은 저작자 · 라이선스를 보여 줘야 쓸 수 있습니다. 원본 쪽으로 가는 링크도 함께 */}
        {spot.image_credit && (
          <p className="mt-1 text-right text-[11px] text-muted">
            {spot.image_source_url ? (
              <a href={spot.image_source_url} target="_blank" rel="noopener noreferrer" className="hover:underline">
                {t("common.photo", { credit: spot.image_credit })}
              </a>
            ) : (
              t("common.photo", { credit: spot.image_credit })
            )}
          </p>
        )}
      </div>

      <div className="flex items-center gap-2 text-sm text-muted">
        <span>{label("spot.category", spot.category)}</span>
        <span aria-hidden="true">·</span>
        <span>{label("spot.area", spot.area)}</span>
        <IndoorBadge indoor={spot.indoor} />
      </div>

      <div className="space-y-2">
        <h1 className="text-3xl font-extrabold">{text.title}</h1>
        <p className="text-lg text-muted">{text.oneLiner}</p>
      </div>

      {spot.theme_tags.length > 0 && (
        <ul className="flex flex-wrap gap-2" aria-label="tags">
          {spot.theme_tags.map((tag) => (
            <li key={tag}>
              <Link
                href={`/explore${buildQuery({ theme: tag })}`}
                className="rounded-pill bg-teal-50 px-3 py-1 text-sm font-medium text-secondary hover:underline"
              >
                #{label("theme", tag)}
              </Link>
            </li>
          ))}
        </ul>
      )}

      <p className="whitespace-pre-line leading-relaxed">{text.overview}</p>

      <p className="flex items-start gap-2 text-sm text-muted">
        <MapPin size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
        {spot.address}
      </p>
    </article>
  );
}

"use client";

// 웰니스 프로그램 카드 한 장. 관광지 카드(SpotCard)와 같은 모양에 가격 · 시간 · 평점 · 성격을 더했습니다.
// 글자는 지금 언어로: 이름 · 소개는 데이터 번역(content), 분류 · 난이도 · 시간 · 가격은 사전으로.
import Link from "next/link";
import { Activity, Clock, Star } from "lucide-react";
import { shortAddress } from "@/lib/i18n";
import type { WellnessProgram } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { PartyBadge } from "./PartyBadge";
import { SpotImage } from "./SpotImage";

// 사진이 없을 때 대체 그림 색을 분류에 맞추는 태그
export const FALLBACK_TAGS: Record<string, string[]> = { sea: ["바다"], forest: ["숲"], oreum: ["오름"], tea: [] };

const INTENSITY_TONE: Record<string, string> = {
  static: "bg-sky-50 text-sky-800",
  light: "bg-emerald-50 text-emerald-800",
  active: "bg-orange-50 text-orange-800",
};

/** 프로그램 이름 · 부제 · 소개를 지금 언어로 (번역이 없으면 한국어) */
export function useProgramText(program: Pick<WellnessProgram, "source_id" | "title" | "program" | "overview">) {
  const { content } = useI18n();
  const c = content("programs", program.source_id);
  return { title: c?.title ?? program.title, sub: c?.sub ?? program.program, overview: c?.overview ?? program.overview };
}

/** "정적 · 혼자 하는"처럼 몸을 얼마나 쓰는지와 사람과 어울리는지를 한 번에 */
export function ProgramTypeBadge({ program }: { program: Pick<WellnessProgram, "intensity" | "social"> }) {
  const { t } = useI18n();
  return (
    <span className={`inline-flex items-center gap-1 whitespace-nowrap rounded-pill px-2 py-0.5 text-xs font-semibold ${INTENSITY_TONE[program.intensity] ?? ""}`}>
      <Activity size={12} aria-hidden="true" />
      {t(`intensity.${program.intensity}`)} · {t(`social.${program.social}`)}
    </span>
  );
}

export function WellnessCard({ program, className = "" }: { program: WellnessProgram; className?: string }) {
  const { t, label, price, duration } = useI18n();
  const text = useProgramText(program);
  return (
    <article className={`overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md ${className}`}>
      <Link href={`/wellness/${program.id}`} className="block">
        <SpotImage imageUrl={program.image_url} title={text.title} tags={FALLBACK_TAGS[program.category] ?? []} className="aspect-4/3 w-full" />
        <div className="space-y-1.5 p-4">
          <div className="flex items-center gap-2 text-xs text-muted">
            <span className="shrink-0 rounded-pill bg-teal-50 px-2.5 py-0.5 font-semibold text-secondary">{t(`category.${program.category}`)}</span>
            <span className="truncate">{shortAddress(program.address)}</span>
            {program.rating !== null && (
              <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
                <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {program.rating}
              </span>
            )}
          </div>
          <h3 className="font-bold">{text.title}</h3>
          <p className="line-clamp-2 text-sm text-muted">{text.overview}</p>
          <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
            <ProgramTypeBadge program={program} />
            <PartyBadge party={program.party} />
          </div>
          <div className="flex items-center justify-between gap-2 pt-1 text-sm">
            <span className="inline-flex items-center gap-1 text-muted">
              <Clock size={13} aria-hidden="true" />
              {duration(program.duration)} · {label("level", program.level)}
            </span>
            <span className="whitespace-nowrap font-bold">{price(program.price)}</span>
          </div>
        </div>
      </Link>
    </article>
  );
}

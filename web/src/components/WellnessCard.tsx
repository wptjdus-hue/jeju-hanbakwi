// 웰니스 프로그램 카드 한 장. 관광지 카드(SpotCard)와 같은 모양에 가격 · 시간 · 평점을 더했습니다.
import Link from "next/link";
import { Activity, Clock, Star } from "lucide-react";
import { formatWon, intensityLabel, SOCIAL_LABEL, type WellnessProgram } from "@/lib/wellness";
import { PartyBadge } from "./PartyBadge";
import { SpotImage } from "./SpotImage";

// 사진이 없을 때 대체 그림 색을 분류에 맞추는 태그
export const FALLBACK_TAGS: Record<string, string[]> = { sea: ["바다"], forest: ["숲"], oreum: ["오름"], tea: [] };

const INTENSITY_TONE: Record<string, string> = {
  static: "bg-sky-50 text-sky-800",
  light: "bg-emerald-50 text-emerald-800",
  active: "bg-orange-50 text-orange-800",
};

/** "정적 · 혼자 하는"처럼 몸을 얼마나 쓰는지와 사람과 어울리는지를 한 번에 */
export function ProgramTypeBadge({ program }: { program: Pick<WellnessProgram, "intensity" | "social"> }) {
  return (
    <span className={`inline-flex items-center gap-1 whitespace-nowrap rounded-pill px-2 py-0.5 text-xs font-semibold ${INTENSITY_TONE[program.intensity] ?? ""}`}>
      <Activity size={12} aria-hidden="true" />
      {intensityLabel(program.intensity)} · {SOCIAL_LABEL[program.social]}
    </span>
  );
}

export function WellnessCard({ program, className = "" }: { program: WellnessProgram; className?: string }) {
  return (
    <article className={`overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md ${className}`}>
      <Link href={`/wellness/${program.id}`} className="block">
        <SpotImage
          imageUrl={program.image_url}
          title={program.title}
          tags={FALLBACK_TAGS[program.category] ?? []}
          className="aspect-4/3 w-full"
        />
        <div className="space-y-1.5 p-4">
          <div className="flex items-center gap-2 text-xs text-muted">
            <span className="rounded-pill bg-teal-50 px-2.5 py-0.5 font-semibold text-secondary">{program.category_label}</span>
            <span className="truncate">{program.address.replace("제주특별자치도 ", "")}</span>
            {program.rating !== null && (
              <span className="ml-auto inline-flex shrink-0 items-center gap-0.5">
                <Star size={12} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {program.rating}
              </span>
            )}
          </div>
          <h3 className="font-bold">{program.title}</h3>
          <p className="line-clamp-2 text-sm text-muted">{program.overview}</p>
          <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
            <ProgramTypeBadge program={program} />
            <PartyBadge party={program.party} />
          </div>
          <div className="flex items-center justify-between pt-1 text-sm">
            <span className="inline-flex items-center gap-1 text-muted">
              <Clock size={13} aria-hidden="true" />
              {program.duration} · {program.level}
            </span>
            <span className="font-bold">{formatWon(program.price)}</span>
          </div>
        </div>
      </Link>
    </article>
  );
}

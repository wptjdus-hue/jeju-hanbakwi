// 맞춤 코스의 한 단계. 시간대 · 사진 · 고른 이유 · 가격 · 이동 거리를 한 장에 보여 줍니다.
import { Clock, Footprints, MapPin, Moon, Star, Sun, Sunrise, type LucideIcon } from "lucide-react";
import { formatWon, mapsLink, type CourseStep, type TimeSlot } from "@/lib/wellness";
import Link from "next/link";
import { SpotImage } from "./SpotImage";
import { FALLBACK_TAGS } from "./WellnessCard";

const SLOT: Record<TimeSlot, { Icon: LucideIcon; tone: string }> = {
  아침: { Icon: Sunrise, tone: "bg-amber-100 text-amber-800" },
  낮: { Icon: Sun, tone: "bg-teal-50 text-secondary" },
  저녁: { Icon: Moon, tone: "bg-indigo-50 text-indigo-700" },
};


export function CourseStepCard({ step, isLast }: { step: CourseStep; isLast: boolean }) {
  const { program } = step;
  const { Icon, tone } = SLOT[step.slot];
  const map = mapsLink(program);

  return (
    <li className="relative pl-12">
      {/* 왼쪽 타임라인: 번호 동그라미 + 다음 단계로 이어지는 선 */}
      <span className="absolute top-0 left-0 flex size-9 items-center justify-center rounded-full bg-primary text-sm font-bold text-white">
        {step.order}
      </span>
      {!isLast && <span aria-hidden="true" className="absolute top-10 bottom-[-1.5rem] left-[1.06rem] w-0.5 bg-line" />}

      {step.order > 1 && (
        <p className="mb-2 flex items-center gap-1 text-xs text-muted">
          <Footprints size={14} aria-hidden="true" />앞 장소에서 약 {step.move_km}km
        </p>
      )}

      <article className="overflow-hidden rounded-card border border-line bg-surface sm:flex">
        <SpotImage
          imageUrl={program.image_url}
          title={program.title}
          tags={FALLBACK_TAGS[program.category] ?? []}
          className="aspect-16/9 w-full sm:aspect-auto sm:w-56 sm:shrink-0"
        />
        <div className="flex-1 space-y-2 p-4">
          <div className="flex flex-wrap items-center gap-2 text-xs">
            <span className={`inline-flex items-center gap-1 rounded-pill px-2.5 py-0.5 font-semibold ${tone}`}>
              <Icon size={13} aria-hidden="true" />
              {step.slot}
            </span>
            <span className="rounded-pill bg-sand px-2.5 py-0.5 font-medium text-ink">{program.category_label}</span>
            {program.rating !== null && (
              <span className="ml-auto inline-flex items-center gap-0.5 text-muted">
                <Star size={13} className="fill-amber-400 text-amber-400" aria-hidden="true" />
                {program.rating}
              </span>
            )}
          </div>

          <h3 className="text-lg font-bold">
            <Link href={`/wellness/${program.id}`} className="hover:text-primary hover:underline">
              {program.title}
            </Link>
          </h3>
          <p className="text-sm text-muted">{program.program}</p>

          <p className="rounded-xl bg-teal-50 px-3 py-2 text-sm text-secondary">💚 {step.reason}</p>

          <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-muted">
            <span className="inline-flex items-center gap-1">
              <Clock size={14} aria-hidden="true" />
              {program.duration} · {program.level}
            </span>
            <span className="font-semibold text-ink">{formatWon(program.price)}</span>
            {map && (
              <a
                href={map}
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-1 text-secondary underline-offset-2 hover:underline"
              >
                <MapPin size={14} aria-hidden="true" />
                지도에서 보기
              </a>
            )}
          </div>
          {program.image_credit && <p className="text-[11px] text-muted">사진: {program.image_credit}</p>}
        </div>
      </article>
    </li>
  );
}

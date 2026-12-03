"use client";

// 홈 표지: "숨 고르러, 제주"
//   배경  한눈에 제주인 자연 풍경 — 아래 칩으로 분위기를 바꾸면 사진이 부드럽게 바뀝니다
//   가운데 숨 쉬는 원 — 4초 들이쉬고 6초 내쉬는 박자로 커졌다 작아집니다 (globals.css 의 .breathe)
//   버튼  쉼 찾기 · 맞춤 코스 · 지도
// 처음 분위기는 지금 계절로 고르고, 그다음에는 바다 → 숲 → 새벽 세 장면이 8초마다 천천히 겹쳐 바뀝니다(lib/heroScenes.ts).
// 분위기 칩을 누르면 그 장면에 머뭅니다. 움직임 줄이기 설정이면 저절로 바뀌지 않습니다.
// 사진은 위키미디어 공용의 공개 라이선스(CC BY-SA) 사진이라, 지금 보이는 사진의 저작자 · 라이선스를 원본 링크와 함께 보여 줍니다.
import { useEffect, useState } from "react";
import Link from "next/link";
import { ArrowRight, Map, Search, Sparkles } from "lucide-react";
import { BRAND } from "@/lib/brand";
import { FADE_MS, nextScene, SCENE_MS } from "@/lib/heroScenes";
import type { WellnessCategoryId } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";

const COMMONS = (path: string) => `https://thumb.wikimedia.org/wikipedia/commons/thumb/${path}`;

type Mood = { id: WellnessCategoryId; photo: string; credit: string; source: string };

const MOODS: Mood[] = [
  {
    id: "forest", // 한라산 어리목 탐방로, 해 질 녘 숲
    photo: COMMONS("5/56/Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg/1920px-Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg"),
    credit: "Basile Morin · CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg",
  },
  {
    id: "sea", // 협재해수욕장과 비양도
    photo: COMMONS("2/2e/Hyeopjae_Beach_Scenery.jpg/1920px-Hyeopjae_Beach_Scenery.jpg"),
    credit: "Lcarrion88 · CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Hyeopjae_Beach_Scenery.jpg",
  },
  {
    id: "oreum", // 하늘에서 본 성산일출봉
    photo: COMMONS("6/61/Seongsan_Ilchulbong_from_the_air.jpg/1920px-Seongsan_Ilchulbong_from_the_air.jpg"),
    credit: "Korea.net / Korean Culture and Information Service · CC BY-SA 2.0",
    source: "https://commons.wikimedia.org/wiki/File:Seongsan_Ilchulbong_from_the_air.jpg",
  },
  {
    id: "tea", // 새벽빛 성산일출봉 — 따뜻한 차 한 잔 같은 고요한 겨울 아침
    photo: COMMONS("f/f4/Sunrise_with_Seongsan_Ilchulbong.jpg/1920px-Sunrise_with_Seongsan_Ilchulbong.jpg"),
    credit: "Sukkim1996 · CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Sunrise_with_Seongsan_Ilchulbong.jpg",
  },
];

/** 지금 달로 처음 보여 줄 분위기 (3~5월 숲 · 6~8월 바다 · 9~11월 오름 · 12~2월 차 · 온천) */
export function moodForMonth(month: number): WellnessCategoryId {
  if (month >= 3 && month <= 5) return "forest";
  if (month >= 6 && month <= 8) return "sea";
  if (month >= 9 && month <= 11) return "oreum";
  return "tea";
}

export function HomeHero() {
  const { t } = useI18n();
  // 서버(Vercel)와 브라우저가 같은 달을 보도록 한국 시간(UTC+9)으로 셉니다 → 첫 화면이 서로 어긋나지 않습니다.
  const [mood, setMood] = useState<WellnessCategoryId>(() => moodForMonth(new Date(Date.now() + 9 * 3600_000).getUTCMonth() + 1));
  const current = MOODS.find((m) => m.id === mood) ?? MOODS[0];
  // 저절로 장면 바꾸기: 칩을 누르면 멈춥니다(auto = false)
  const [auto, setAuto] = useState(true);

  useEffect(() => {
    if (!auto || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const id = window.setInterval(() => setMood((m) => nextScene(m)), SCENE_MS);
    return () => window.clearInterval(id);
  }, [auto]);

  return (
    <section aria-label={t("brand.greeting")} className="relative -mx-4 overflow-hidden text-white sm:mx-0 sm:rounded-card">
      {/* 배경 사진: 네 장을 겹쳐 두고 고른 것만 보이게 → 바꿀 때 부드럽게 겹쳐 바뀝니다 */}
      <div aria-hidden="true" className="absolute inset-0">
        {MOODS.map((m) => (
          <img
            key={m.id}
            src={m.photo}
            alt=""
            loading={m.id === mood ? "eager" : "lazy"}
            style={{ transitionDuration: `${FADE_MS}ms` }}
            className={`hero-drift absolute inset-0 h-full w-full object-cover transition-opacity ease-in-out ${m.id === mood ? "opacity-100" : "opacity-0"}`}
          />
        ))}
        {/* 은은하게: 아래쪽만 깊게 어둡게 하고, 가장자리는 살짝 눌러 사진에 시선이 머물게 */}
        <div className="absolute inset-0 bg-linear-to-t from-black/70 via-black/20 to-black/10" />
        <div className="absolute inset-0 shadow-[inset_0_0_120px_rgba(0,0,0,0.35)]" />
      </div>

      <div className="relative grid min-h-[32rem] gap-8 px-6 py-12 md:min-h-[38rem] md:grid-cols-[1fr_auto] md:items-center md:px-14">
        {/* 글 · 버튼 */}
        <div className="space-y-6 self-end md:self-center">
          <div className="space-y-3">
            <p className="text-[11px] font-medium tracking-[0.35em] text-white/70 uppercase">Jeju · Wellness</p>
            <h1 className="font-serif text-4xl font-semibold tracking-tight drop-shadow-sm md:text-6xl">{t("brand.greeting")}</h1>
            <p className="max-w-lg text-[15px] leading-relaxed text-white/85 md:text-base">{t("brand.sub")}</p>
          </div>

          <div className="flex flex-wrap gap-2.5">
            <Link
              href="/needs"
              className="breathe-halo inline-flex items-center gap-2 rounded-pill bg-white/95 px-5 py-3 text-sm font-semibold text-ink shadow-sm transition-colors hover:bg-white"
            >
              <Search size={16} aria-hidden="true" />
              {t("hero.cta_needs")}
              <ArrowRight size={15} aria-hidden="true" />
            </Link>
            <Link
              href="/course"
              className="inline-flex items-center gap-2 rounded-pill border border-white/40 px-5 py-3 text-sm font-medium text-white/95 backdrop-blur-sm transition-colors hover:bg-white/10"
            >
              <Sparkles size={15} aria-hidden="true" />
              {t("hero.cta_course")}
            </Link>
            <Link
              href="/map"
              className="inline-flex items-center gap-2 rounded-pill border border-white/40 px-5 py-3 text-sm font-medium text-white/95 backdrop-blur-sm transition-colors hover:bg-white/10"
            >
              <Map size={15} aria-hidden="true" />
              {t("hero.cta_map")}
            </Link>
          </div>

          {/* 분위기 바꾸기 */}
          <div className="space-y-2">
            <p className="text-[11px] tracking-[0.2em] text-white/60">{t("hero.mood")}</p>
            <div className="flex flex-wrap gap-1.5" role="group" aria-label={t("hero.mood")}>
              {MOODS.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  aria-pressed={mood === m.id}
                  onClick={() => {
                    setMood(m.id);
                    setAuto(false); // 고른 장면에 머물기
                  }}
                  className={`rounded-pill px-3.5 py-1 text-xs transition-colors ${
                    mood === m.id ? "bg-white/90 font-semibold text-ink" : "border border-white/30 text-white/85 hover:bg-white/10"
                  }`}
                >
                  {t(`category.${m.id}`)}
                </button>
              ))}
            </div>
          </div>
          <p className="text-[11px] text-white/55">
            {t("brand.author", { name: BRAND.author })} ·{" "}
            <a href={current.source} target="_blank" rel="noopener noreferrer" className="underline-offset-2 hover:underline">
              {t("common.photo", { credit: current.credit })}
            </a>
          </p>
        </div>

        {/* 숨 쉬는 원 (꾸밈이라 화면 읽기에서는 설명 한 줄만) */}
        <div className="pointer-events-none order-first flex justify-center md:order-last" role="img" aria-label={t("hero.breath_label")}>
          <div className="relative flex size-40 items-center justify-center md:size-64">
            <div className="breathe absolute inset-0 rounded-full bg-white/10 ring-1 ring-white/40 backdrop-blur-[2px]" />
            <div className="breathe absolute inset-6 rounded-full ring-1 ring-white/25 md:inset-10" style={{ animationDelay: "0.15s" }} />
            <span aria-hidden="true" className="breathe-in-text absolute font-serif text-sm tracking-[0.3em] drop-shadow md:text-lg">
              {t("hero.inhale")}
            </span>
            <span aria-hidden="true" className="breathe-out-text absolute font-serif text-sm tracking-[0.3em] drop-shadow md:text-lg">
              {t("hero.exhale")}
            </span>
          </div>
        </div>
      </div>
    </section>
  );
}

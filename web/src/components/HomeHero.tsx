"use client";

// 홈 표지: "숨 고르러, 제주"
//   배경  제주 자연 사진(숲 · 바다 · 오름 · 차밭) — 아래 칩으로 분위기를 바꾸면 사진이 부드럽게 바뀝니다
//   가운데 숨 쉬는 원 — 4초 들이쉬고 6초 내쉬는 박자로 커졌다 작아집니다 (globals.css 의 .breathe)
//   버튼  쉼 찾기 · 맞춤 코스 · 지도
// 처음 분위기는 지금 계절로 고릅니다(봄 · 여름 = 바다/숲, 가을 = 오름, 겨울 = 차·온천). 사진은 Unsplash 무료 라이선스.
import { useState } from "react";
import Link from "next/link";
import { ArrowRight, Map, Search, Sparkles } from "lucide-react";
import { BRAND } from "@/lib/brand";
import type { WellnessCategoryId } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";

const PHOTO = (id: string) => `https://images.unsplash.com/photo-${id}?w=1800&q=75&auto=format&fit=crop`;

const MOODS: { id: WellnessCategoryId; photo: string }[] = [
  { id: "forest", photo: PHOTO("1673963853464-516106d51635") }, // 안개 낀 숲길
  { id: "sea", photo: PHOTO("1613186448181-7ba25cc0ff2a") }, // 해 질 녘 바다와 섬
  { id: "oreum", photo: PHOTO("1724078715426-4655c0087e8e") }, // 초록 오름 능선
  { id: "tea", photo: PHOTO("1593335663758-4da70281a917") }, // 녹차밭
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

  return (
    <section
      aria-label={t("brand.greeting")}
      className="relative -mx-4 overflow-hidden text-white sm:mx-0 sm:rounded-card"
    >
      {/* 배경 사진: 네 장을 겹쳐 두고 고른 것만 보이게 → 바꿀 때 부드럽게 겹쳐 바뀝니다 */}
      <div aria-hidden="true" className="absolute inset-0">
        {MOODS.map((m) => (
          <img
            key={m.id}
            src={m.photo}
            alt=""
            loading={m.id === mood ? "eager" : "lazy"}
            className={`absolute inset-0 h-full w-full object-cover transition-opacity duration-1000 ${m.id === mood ? "opacity-100" : "opacity-0"}`}
          />
        ))}
        {/* 글씨가 잘 읽히도록 아래쪽과 왼쪽을 어둡게 */}
        <div className="absolute inset-0 bg-linear-to-t from-black/75 via-black/35 to-black/20" />
        <div className="absolute inset-0 bg-linear-to-r from-black/40 to-transparent" />
      </div>

      <div className="relative grid min-h-[30rem] gap-8 px-6 py-10 md:min-h-[34rem] md:grid-cols-[1fr_auto] md:items-center md:px-10">
        {/* 글 · 버튼 */}
        <div className="space-y-5 self-end md:self-center">
          <div className="space-y-2">
            <h1 className="text-4xl font-extrabold tracking-tight drop-shadow md:text-6xl">{t("brand.greeting")}</h1>
            <p className="max-w-xl text-base text-white/90 md:text-lg">{t("brand.sub")}</p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/needs"
              className="breathe-halo inline-flex items-center gap-2 rounded-pill bg-white px-5 py-3 text-sm font-bold text-ink shadow-lg transition-transform hover:-translate-y-0.5"
            >
              <Search size={17} aria-hidden="true" />
              {t("hero.cta_needs")}
              <ArrowRight size={16} aria-hidden="true" />
            </Link>
            <Link
              href="/course"
              className="inline-flex items-center gap-2 rounded-pill border border-white/60 bg-white/15 px-5 py-3 text-sm font-semibold backdrop-blur hover:bg-white/25"
            >
              <Sparkles size={16} aria-hidden="true" />
              {t("hero.cta_course")}
            </Link>
            <Link
              href="/map"
              className="inline-flex items-center gap-2 rounded-pill border border-white/60 bg-white/15 px-5 py-3 text-sm font-semibold backdrop-blur hover:bg-white/25"
            >
              <Map size={16} aria-hidden="true" />
              {t("hero.cta_map")}
            </Link>
          </div>

          {/* 분위기 바꾸기 */}
          <div className="space-y-1.5">
            <p className="text-xs font-semibold text-white/75">{t("hero.mood")}</p>
            <div className="flex flex-wrap gap-1.5" role="group" aria-label={t("hero.mood")}>
              {MOODS.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  aria-pressed={mood === m.id}
                  onClick={() => setMood(m.id)}
                  className={`rounded-pill px-3 py-1 text-xs font-semibold backdrop-blur transition-colors ${
                    mood === m.id ? "bg-white text-ink" : "bg-black/25 text-white hover:bg-black/40"
                  }`}
                >
                  {t(`category.${m.id}`)}
                </button>
              ))}
            </div>
          </div>
          <p className="text-[11px] text-white/60">
            {t("brand.author", { name: BRAND.author })} · {t("hero.photo")}
          </p>
        </div>

        {/* 숨 쉬는 원 (꾸밈이라 화면 읽기에서는 설명 한 줄만) */}
        <div className="pointer-events-none order-first flex justify-center md:order-last" role="img" aria-label={t("hero.breath_label")}>
          <div className="relative flex size-40 items-center justify-center md:size-64">
            <div className="breathe absolute inset-0 rounded-full bg-white/20 ring-1 ring-white/50 backdrop-blur-sm" />
            <div className="breathe absolute inset-6 rounded-full bg-white/15 md:inset-10" style={{ animationDelay: "0.15s" }} />
            <span aria-hidden="true" className="breathe-in-text absolute text-sm font-semibold tracking-widest drop-shadow md:text-lg">
              {t("hero.inhale")}
            </span>
            <span aria-hidden="true" className="breathe-out-text absolute text-sm font-semibold tracking-widest drop-shadow md:text-lg">
              {t("hero.exhale")}
            </span>
          </div>
        </div>
      </div>
    </section>
  );
}

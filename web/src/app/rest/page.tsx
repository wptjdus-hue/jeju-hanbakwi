"use client";

// 귤멍 모드: 귤 까기 · 숨 고르기 타이머 · 제주 소리. 서버 없이 화면에서만 돌아가 서버가 꺼져 있어도 쓸 수 있습니다.
// 맨 아래에는 마음이 많이 힘들 때 갈 수 있는 '마음 돌봄' 으로 가는 길을 조용히 둡니다.
import Link from "next/link";
import { Citrus, HeartHandshake, Timer, Waves } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { Reveal } from "@/components/Reveal";
import { BreathTimer } from "@/components/rest/BreathTimer";
import { SoundScape } from "@/components/rest/SoundScape";
import { TangerinePeel } from "@/components/rest/TangerinePeel";

const box = "space-y-4 rounded-card border border-line bg-surface p-5 md:p-6";

export default function RestPage() {
  const { t } = useI18n();
  return (
    <div className="mx-auto max-w-3xl space-y-8">
      <header className="space-y-2 text-center">
        <p className="inline-flex items-center gap-1.5 rounded-pill bg-orange-50 px-3 py-1 text-sm font-semibold text-orange-700">
          <Citrus size={16} aria-hidden="true" />
          {t("rest.title")}
        </p>
        <h1 className="title-page">{t("rest.sub")}</h1>
      </header>

      <section aria-labelledby="peel-title" className={box}>
        <h2 id="peel-title" className="title-section flex items-center gap-2">
          <Citrus size={20} className="text-accent" aria-hidden="true" />
          {t("rest.peel.title")}
        </h2>
        <p className="text-sm text-muted">{t("rest.peel.hint")}</p>
        <TangerinePeel />
      </section>

      <Reveal>
        <section aria-labelledby="breath-title" className={box}>
          <h2 id="breath-title" className="title-section flex items-center gap-2">
            <Timer size={20} className="text-primary" aria-hidden="true" />
            {t("rest.breath.title")}
          </h2>
          <BreathTimer />
        </section>
      </Reveal>

      <Reveal>
        <section aria-labelledby="sound-title" className={box}>
          <h2 id="sound-title" className="title-section flex items-center gap-2">
            <Waves size={20} className="text-secondary" aria-hidden="true" />
            {t("rest.sound.title")}
          </h2>
          <SoundScape />
        </section>
      </Reveal>

      <p className="text-center text-sm text-muted">
        <Link href="/care" className="inline-flex items-center gap-1.5 hover:text-secondary hover:underline">
          <HeartHandshake size={16} aria-hidden="true" />
          {t("footer.care")} →
        </Link>
      </p>
    </div>
  );
}

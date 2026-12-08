"use client";

// 숨 고르기 타이머: 1 · 3 · 5분 중에 고르면, 그동안 큰 원과 함께 숨을 쉽니다(4초 들이쉬고 6초 내쉬기).
// 들이쉴 때 올라가고 내쉴 때 내려가는 부드러운 소리가 같은 박자로 납니다 (hooks/useEffectSound, 끄기는 EffectToggle).
// 원의 움직임은 표지와 같은 globals.css 의 .breathe, 글자(들이쉬고/내쉬고)는 같은 박자로 lib/rest.ts 가 정합니다.
import { useEffect, useState } from "react";
import { Play, Square } from "lucide-react";
import { BREATH_MINUTES, breathPhase, formatTime } from "@/lib/rest";
import { startBreath, stopBreath, unlockEffects } from "@/hooks/useEffectSound";
import { useI18n } from "../I18nProvider";
import { EffectToggle } from "./EffectToggle";

type Run = { minutes: number; startedAt: number };

export function BreathTimer() {
  const { t } = useI18n();
  const [minutes, setMinutes] = useState<number>(3);
  const [run, setRun] = useState<Run | null>(null);
  const [now, setNow] = useState(0);
  const [finished, setFinished] = useState<number | null>(null); // 끝낸 분

  // 숨소리: 시작하면 틀고, 그만하기 · 끝 · 화면을 떠나면 끔
  useEffect(() => {
    if (!run) return;
    startBreath(run.startedAt);
    return () => stopBreath();
  }, [run]);

  useEffect(() => {
    if (!run) return;
    const id = window.setInterval(() => {
      const current = Date.now();
      if ((current - run.startedAt) / 1000 >= run.minutes * 60) {
        setFinished(run.minutes);
        setRun(null);
      } else {
        setNow(current);
      }
    }, 250);
    return () => window.clearInterval(id);
  }, [run]);

  function start() {
    unlockEffects();
    const startedAt = Date.now();
    setFinished(null);
    setNow(startedAt);
    setRun({ minutes, startedAt });
  }

  const elapsed = run ? Math.max(0, (now - run.startedAt) / 1000) : 0;
  const remaining = run ? run.minutes * 60 - elapsed : minutes * 60;

  return (
    <div className="flex flex-col items-center gap-4">
      {/* 고르기 */}
      <div className="flex gap-2" role="group" aria-label={t("rest.breath.title")}>
        {BREATH_MINUTES.map((m) => (
          <button
            key={m}
            type="button"
            disabled={!!run}
            aria-pressed={minutes === m}
            onClick={() => setMinutes(m)}
            className={`rounded-pill px-4 py-1.5 text-sm font-semibold transition-colors disabled:opacity-50 ${
              minutes === m ? "bg-primary text-white" : "border border-line bg-surface text-ink hover:bg-sand"
            }`}
          >
            {t("rest.breath.minutes", { n: m })}
          </button>
        ))}
      </div>

      {/* 숨 쉬는 원: 시작할 때 새로 그려져(key) 박자가 처음부터 맞습니다 */}
      <div className="relative flex size-56 items-center justify-center sm:size-64" aria-hidden={!run}>
        {run ? (
          <div key={run.startedAt} className="absolute inset-0">
            <div className="breathe absolute inset-0 rounded-full bg-primary/15 ring-1 ring-primary/40" />
            <div className="breathe absolute inset-8 rounded-full bg-primary/20" style={{ animationDelay: "0.15s" }} />
          </div>
        ) : (
          <div className="absolute inset-6 rounded-full bg-primary/10 ring-1 ring-primary/30" />
        )}
        <span className="relative text-lg font-bold tracking-widest text-primary" aria-live="polite">
          {run ? (breathPhase(elapsed) === "in" ? t("hero.inhale") : t("hero.exhale")) : formatTime(remaining)}
        </span>
      </div>

      {run && <p className="text-sm text-muted">{t("rest.breath.remaining", { time: formatTime(remaining) })}</p>}
      {finished !== null && !run && (
        <p className="rest-message text-base font-semibold text-primary" aria-live="polite">
          {t("rest.breath.done", { n: finished })}
        </p>
      )}

      {run ? (
        <button type="button" onClick={() => setRun(null)} className="inline-flex items-center gap-1.5 rounded-pill border border-line px-5 py-2.5 text-sm font-semibold text-ink hover:bg-sand">
          <Square size={15} aria-hidden="true" />
          {t("rest.breath.stop")}
        </button>
      ) : (
        <button type="button" onClick={start} className="inline-flex items-center gap-1.5 rounded-pill bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary-dark">
          <Play size={15} aria-hidden="true" />
          {t("rest.breath.start")}
        </button>
      )}
      <p className="text-xs text-muted">{t("rest.breath.hint")}</p>
      <EffectToggle />
    </div>
  );
}

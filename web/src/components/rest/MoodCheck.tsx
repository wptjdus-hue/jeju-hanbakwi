"use client";

// 쉼 전후 기분: 귤멍 모드 맨 위(쉬기 전) · 맨 아래(쉬고 난 뒤 + 나의 쉼 기록).
// 두 카드는 useMoodLog 로 같은 값을 봅니다. 기록은 이 기기에만 남습니다.
import Link from "next/link";
import { useState } from "react";
import { HeartHandshake } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { btnOutline } from "@/components/ui";
import { useMoodLog } from "@/hooks/useMoodLog";
import { MOOD_LEVELS, faceOf, liftKey, recent, shortDate, summary, type MoodLevel, type MoodRecord } from "@/lib/mood";

function FacePicker({ selected, onPick, label }: { selected: MoodLevel | null; onPick: (l: MoodLevel) => void; label: string }) {
  const { t } = useI18n();
  return (
    <div role="radiogroup" aria-label={label} className="grid grid-cols-5 gap-2">
      {MOOD_LEVELS.map((level) => {
        const on = selected === level;
        return (
          <button
            key={level}
            type="button"
            role="radio"
            aria-checked={on}
            onClick={() => onPick(level)}
            className={`flex flex-col items-center gap-1 rounded-card border px-1 py-3 text-xs font-medium transition-colors ${
              on ? "border-primary bg-primary/10 text-primary" : "border-line bg-surface text-muted hover:border-primary"
            }`}
          >
            <span className={`text-3xl transition-transform ${on ? "scale-110" : ""}`} aria-hidden="true">
              {faceOf(level)}
            </span>
            {t(`mood.level.${level}`)}
          </button>
        );
      })}
    </div>
  );
}

/** 맨 위: 쉬기 전 기분 */
export function MoodBefore() {
  const { t } = useI18n();
  const { before, setBefore } = useMoodLog();
  return (
    <div className="space-y-3">
      {before === null ? (
        <>
          <p className="text-sm text-muted">{t("mood.before_q")}</p>
          <FacePicker selected={null} onPick={setBefore} label={t("mood.before_title")} />
        </>
      ) : (
        <div className="flex flex-wrap items-center justify-between gap-3">
          <p className="text-sm text-ink" aria-live="polite">
            {t("mood.before_picked", { face: faceOf(before), label: t(`mood.level.${before}`) })}
          </p>
          <button type="button" onClick={() => setBefore(null)} className="text-sm font-semibold text-secondary hover:underline">
            {t("mood.change")}
          </button>
        </div>
      )}
    </div>
  );
}

/** 맨 아래: 쉬고 난 뒤 기분 → 결과 한 줄 */
export function MoodAfter() {
  const { t } = useI18n();
  const { before, finish } = useMoodLog();
  const [done, setDone] = useState<MoodRecord | null>(null);

  if (done) {
    const key = liftKey(done.before, done.after);
    const params = { before: faceOf(done.before), after: faceOf(done.after), lift: done.after - done.before };
    return (
      <div className="space-y-3" aria-live="polite">
        <p className={`rounded-card p-4 text-sm ${key === "mood.result.down" ? "bg-plum/10 text-ink" : "bg-primary/10 text-ink"}`}>
          {t(key, params)}
        </p>
        <div className="flex flex-wrap gap-2">
          {key === "mood.result.down" && (
            <Link href="/care" className={btnOutline}>
              <HeartHandshake size={16} aria-hidden="true" />
              {t("mood.care_link")}
            </Link>
          )}
          <button type="button" className={btnOutline} onClick={() => setDone(null)}>
            {t("mood.again")}
          </button>
        </div>
      </div>
    );
  }

  if (before === null) return <p className="text-sm text-muted">{t("mood.after_wait")}</p>;
  return (
    <div className="space-y-3">
      <p className="text-sm text-muted">{t("mood.after_q")}</p>
      <FacePicker selected={null} onPick={(after) => setDone(finish(after))} label={t("mood.after_title")} />
    </div>
  );
}

/** 나의 쉼 기록: 최근 7번의 전 · 후 막대 + 평균 */
export function MoodHistory() {
  const { t } = useI18n();
  const { log, clear } = useMoodLog();
  const rows = recent(log);
  const { count, avgLift } = summary(log);

  if (count === 0) return <p className="text-sm text-muted">{t("mood.history_empty")}</p>;
  return (
    <div className="space-y-4">
      {/* 평균이 0 이하이면 '0만큼 가벼워졌어요' 대신 쉰 것 자체를 알아 줍니다 */}
      <p className="font-semibold">{avgLift > 0 ? t("mood.summary", { count, lift: `+${avgLift}` }) : t("mood.summary_flat", { count })}</p>
      <ul className="flex h-32 items-end gap-3 border-b border-line pb-1" aria-label={t("mood.history_title")}>
        {rows.map((r, i) => (
          <li
            key={`${r.at}-${i}`}
            className="flex h-full flex-1 flex-col justify-end"
            aria-label={t("mood.bar_label", { date: shortDate(r.at), before: t(`mood.level.${r.before}`), after: t(`mood.level.${r.after}`) })}
          >
            <div className="flex h-full items-end justify-center gap-1" aria-hidden="true">
              <span className="w-3 rounded-t bg-line" style={{ height: `${r.before * 20}%` }} />
              <span className="gauge-fill w-3 rounded-t bg-primary" style={{ height: `${r.after * 20}%` }} />
            </div>
          </li>
        ))}
      </ul>
      <div className="flex gap-3 text-[11px] text-muted" aria-hidden="true">
        {rows.map((r, i) => (
          <span key={`${r.at}-d-${i}`} className="flex-1 text-center">
            {shortDate(r.at)}
            <br />
            {faceOf(r.after)}
          </span>
        ))}
      </div>
      <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-muted">
        <span className="flex items-center gap-3">
          <span className="inline-flex items-center gap-1">
            <span className="size-2.5 rounded-sm bg-line" aria-hidden="true" />
            {t("mood.legend_before")}
          </span>
          <span className="inline-flex items-center gap-1">
            <span className="size-2.5 rounded-sm bg-primary" aria-hidden="true" />
            {t("mood.legend_after")}
          </span>
        </span>
        <span>{t("mood.local_note")}</span>
        <button type="button" onClick={clear} className="font-semibold text-secondary hover:underline">
          {t("mood.clear")}
        </button>
      </div>
    </div>
  );
}
